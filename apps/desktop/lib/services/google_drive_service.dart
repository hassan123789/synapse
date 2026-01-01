import 'dart:async';
import 'dart:convert';

import 'package:googleapis/drive/v3.dart' as drive;
import 'package:synapse_core/synapse_core.dart';

import 'google_auth_service.dart';

/// 同期状態
enum DriveSyncState {
  idle,
  syncing,
  uploading,
  downloading,
  error,
}

/// 同期結果
class SyncResult {
  final bool success;
  final int uploadedCount;
  final int downloadedCount;
  final String? error;
  final DateTime timestamp;

  const SyncResult({
    required this.success,
    this.uploadedCount = 0,
    this.downloadedCount = 0,
    this.error,
    required this.timestamp,
  });

  factory SyncResult.success({
    int uploadedCount = 0,
    int downloadedCount = 0,
  }) =>
      SyncResult(
        success: true,
        uploadedCount: uploadedCount,
        downloadedCount: downloadedCount,
        timestamp: DateTime.now(),
      );

  factory SyncResult.failure(String error) => SyncResult(
        success: false,
        error: error,
        timestamp: DateTime.now(),
      );
}

/// Google Drive 同期サービス
///
/// メモデータを Google Drive の appDataFolder に保存し、
/// 複数デバイス間で同期します。
class GoogleDriveService {
  static final GoogleDriveService instance = GoogleDriveService._internal();
  GoogleDriveService._internal();

  final _logger = Logger('GoogleDriveService');
  final GoogleAuthService _authService = GoogleAuthService.instance;

  static const String _memosFileName = 'synapse_memos.json';
  static const String _metadataFileName = 'synapse_metadata.json';

  DriveSyncState _state = DriveSyncState.idle;
  SyncResult? _lastResult;
  final _stateController = StreamController<DriveSyncState>.broadcast();

  /// 現在の同期状態
  DriveSyncState get state => _state;

  /// 同期状態のストリーム
  Stream<DriveSyncState> get stateStream => _stateController.stream;

  /// 最後の同期結果
  SyncResult? get lastResult => _lastResult;

  /// Drive API が使用可能かどうか
  bool get isAvailable => _authService.isSignedIn;

  void _setState(DriveSyncState newState) {
    _state = newState;
    _stateController.add(newState);
  }

  /// メモを Google Drive にアップロード
  ///
  /// appDataFolder に JSON 形式で保存。
  /// 既存ファイルがあれば上書き。
  Future<SyncResult> uploadMemos(List<AIMemo> memos) async {
    if (!isAvailable) {
      return SyncResult.failure('Google アカウントにサインインしていません');
    }

    try {
      _setState(DriveSyncState.uploading);
      _logger.info('Uploading ${memos.length} memos to Drive...');

      final client = await _authService.authenticatedClient;
      if (client == null) {
        throw Exception('認証済みクライアントを取得できません');
      }

      final driveApi = drive.DriveApi(client);

      // メモを JSON に変換
      final memosJson = jsonEncode(memos.map((m) => m.toJson()).toList());
      final bytes = utf8.encode(memosJson);

      // 既存ファイルを検索
      final existingFileId = await _findFile(driveApi, _memosFileName);

      if (existingFileId != null) {
        // 既存ファイルを更新
        await driveApi.files.update(
          drive.File()..modifiedTime = DateTime.now(),
          existingFileId,
          uploadMedia: drive.Media(
            Stream.value(bytes),
            bytes.length,
          ),
        );
        _logger.debug('Updated existing file: $existingFileId');
      } else {
        // 新規ファイルを作成
        await driveApi.files.create(
          drive.File()
            ..name = _memosFileName
            ..parents = ['appDataFolder'],
          uploadMedia: drive.Media(
            Stream.value(bytes),
            bytes.length,
          ),
        );
        _logger.debug('Created new file in appDataFolder');
      }

      // メタデータも保存
      await _saveMetadata(driveApi, memos.length);

      _setState(DriveSyncState.idle);
      _lastResult = SyncResult.success(uploadedCount: memos.length);
      _logger.info('Upload completed: ${memos.length} memos');

      return _lastResult!;
    } catch (e, stack) {
      _logger.error('Upload failed', error: e, stackTrace: stack);
      _setState(DriveSyncState.error);
      _lastResult = SyncResult.failure(e.toString());
      return _lastResult!;
    }
  }

  /// Google Drive からメモをダウンロード
  Future<List<AIMemo>?> downloadMemos() async {
    if (!isAvailable) {
      _logger.warning('Download skipped: not signed in');
      return null;
    }

    try {
      _setState(DriveSyncState.downloading);
      _logger.info('Downloading memos from Drive...');

      final client = await _authService.authenticatedClient;
      if (client == null) {
        throw Exception('認証済みクライアントを取得できません');
      }

      final driveApi = drive.DriveApi(client);

      // ファイルを検索
      final fileId = await _findFile(driveApi, _memosFileName);
      if (fileId == null) {
        _logger.info('No memos file found in Drive');
        _setState(DriveSyncState.idle);
        return [];
      }

      // ファイルをダウンロード
      final media = await driveApi.files.get(
        fileId,
        downloadOptions: drive.DownloadOptions.fullMedia,
      ) as drive.Media;

      final bytes = <int>[];
      await for (final chunk in media.stream) {
        bytes.addAll(chunk);
      }

      final jsonStr = utf8.decode(bytes);
      final List<dynamic> jsonList = jsonDecode(jsonStr);

      final memos = jsonList
          .map((json) => AIMemo.fromJson(json as Map<String, dynamic>))
          .toList();

      _setState(DriveSyncState.idle);
      _lastResult = SyncResult.success(downloadedCount: memos.length);
      _logger.info('Download completed: ${memos.length} memos');

      return memos;
    } catch (e, stack) {
      _logger.error('Download failed', error: e, stackTrace: stack);
      _setState(DriveSyncState.error);
      _lastResult = SyncResult.failure(e.toString());
      return null;
    }
  }

  /// ローカルと Drive のメモをマージして同期
  ///
  /// 戦略:
  /// 1. Drive からダウンロード
  /// 2. ローカルとマージ (updatedAt が新しい方を採用)
  /// 3. マージ結果を Drive と ローカル両方に保存
  Future<List<AIMemo>?> syncMemos(List<AIMemo> localMemos) async {
    if (!isAvailable) {
      _logger.warning('Sync skipped: not signed in');
      return null;
    }

    try {
      _setState(DriveSyncState.syncing);
      _logger.info('Starting sync with ${localMemos.length} local memos...');

      // Drive からダウンロード
      final remoteMemos = await downloadMemos() ?? [];
      _logger.debug('Downloaded ${remoteMemos.length} remote memos');

      // マージ
      final merged = _mergeMemos(localMemos, remoteMemos);
      _logger.debug('Merged result: ${merged.length} memos');

      // Drive にアップロード
      await uploadMemos(merged);

      _setState(DriveSyncState.idle);
      _lastResult = SyncResult.success(
        uploadedCount: merged.length,
        downloadedCount: remoteMemos.length,
      );
      _logger.info('Sync completed');

      return merged;
    } catch (e, stack) {
      _logger.error('Sync failed', error: e, stackTrace: stack);
      _setState(DriveSyncState.error);
      _lastResult = SyncResult.failure(e.toString());
      return null;
    }
  }

  /// メモをマージ (sessionId で識別、updatedAt が新しい方を採用)
  ///
  /// ベストプラクティス: Merge + Last Write Wins (LWW)
  /// - sessionId が同じ = 同じ会話 → updatedAt で比較
  /// - sessionId が異なる = 異なる会話 → 両方保持
  /// - sessionId がない = id で代用
  List<AIMemo> _mergeMemos(List<AIMemo> local, List<AIMemo> remote) {
    final Map<String, AIMemo> merged = {};

    /// メモの一意キーを取得 (sessionId優先、なければid)
    String getKey(AIMemo memo) => memo.source.sessionId ?? memo.id;

    // まずリモートを追加
    for (final memo in remote) {
      merged[getKey(memo)] = memo;
    }

    // ローカルで上書き (新しい場合のみ = LWW)
    for (final memo in local) {
      final key = getKey(memo);
      final existing = merged[key];
      if (existing == null) {
        // 新しいメモ → 追加
        merged[key] = memo.copyWith(syncStatus: SyncStatus.synced);
      } else if (memo.updatedAt.isAfter(existing.updatedAt)) {
        // 既存より新しい → 上書き (LWW)
        merged[key] = memo.copyWith(syncStatus: SyncStatus.synced);
      } else {
        // 既存の方が新しい → リモート版を保持（syncedにマーク）
        merged[key] = existing.copyWith(syncStatus: SyncStatus.synced);
      }
    }

    _logger.debug('Merge: local=${local.length}, remote=${remote.length}, merged=${merged.length}');

    return merged.values.toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  /// appDataFolder 内のファイルを検索
  Future<String?> _findFile(drive.DriveApi api, String fileName) async {
    try {
      final result = await api.files.list(
        spaces: 'appDataFolder',
        q: "name = '$fileName'",
        pageSize: 1,
      );

      if (result.files != null && result.files!.isNotEmpty) {
        return result.files!.first.id;
      }
    } catch (e) {
      _logger.warning('File search failed', error: e);
    }
    return null;
  }

  /// メタデータを保存 (最終同期日時など)
  Future<void> _saveMetadata(drive.DriveApi api, int memoCount) async {
    try {
      final metadata = {
        'lastSync': DateTime.now().toIso8601String(),
        'memoCount': memoCount,
        'version': '1.0.0',
        'device': 'windows_desktop',
      };

      final jsonStr = jsonEncode(metadata);
      final bytes = utf8.encode(jsonStr);

      final existingId = await _findFile(api, _metadataFileName);

      if (existingId != null) {
        await api.files.update(
          drive.File()..modifiedTime = DateTime.now(),
          existingId,
          uploadMedia: drive.Media(Stream.value(bytes), bytes.length),
        );
      } else {
        await api.files.create(
          drive.File()
            ..name = _metadataFileName
            ..parents = ['appDataFolder'],
          uploadMedia: drive.Media(Stream.value(bytes), bytes.length),
        );
      }
    } catch (e) {
      _logger.warning('Failed to save metadata', error: e);
    }
  }

  /// Drive 上のメタデータを取得
  Future<Map<String, dynamic>?> getRemoteMetadata() async {
    if (!isAvailable) return null;

    try {
      final client = await _authService.authenticatedClient;
      if (client == null) return null;

      final driveApi = drive.DriveApi(client);
      final fileId = await _findFile(driveApi, _metadataFileName);
      if (fileId == null) return null;

      final media = await driveApi.files.get(
        fileId,
        downloadOptions: drive.DownloadOptions.fullMedia,
      ) as drive.Media;

      final bytes = <int>[];
      await for (final chunk in media.stream) {
        bytes.addAll(chunk);
      }

      return jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
    } catch (e) {
      _logger.warning('Failed to get metadata', error: e);
      return null;
    }
  }

  /// リソースを解放
  void dispose() {
    _stateController.close();
  }
}
