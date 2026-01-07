import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:extension_google_sign_in_as_googleapis_auth/extension_google_sign_in_as_googleapis_auth.dart';
import 'package:synapse_core/synapse_core.dart';

import 'memo_providers.dart';

final _logger = Logger('GoogleDrive', category: LogCategory.general);

/// Scopes required for Google Drive access
/// Note: Use driveAppdataScope to share data with desktop version
const List<String> _driveScopes = [drive.DriveApi.driveAppdataScope];

/// Google Sign-In initialization state
final googleSignInInitializedProvider = FutureProvider<bool>((ref) async {
  try {
    // GoogleSignIn.instance is a singleton in 7.x
    await GoogleSignIn.instance.initialize();
    _logger.info('GoogleSignIn initialized');
    return true;
  } catch (e) {
    // Common error: ClientID not set in index.html
    final errorStr = e.toString();
    if (errorStr.contains('ClientID not set')) {
      _logger.error(
        'GoogleSignIn initialization failed: Client ID not configured',
        data: {
          'hint':
              'Add <meta name="google-signin-client_id" content="YOUR_CLIENT_ID"> to index.html',
        },
      );
    } else {
      _logger.error(
        'GoogleSignIn initialization failed',
        data: {'error': errorStr},
      );
    }
    return false;
  }
});

/// Google user model
class GoogleUser {
  final String id;
  final String email;
  final String? displayName;
  final String? photoUrl;
  final GoogleSignInAccount _account;

  GoogleUser({
    required this.id,
    required this.email,
    this.displayName,
    this.photoUrl,
    required GoogleSignInAccount account,
  }) : _account = account;

  factory GoogleUser.fromGoogleSignInAccount(GoogleSignInAccount account) {
    return GoogleUser(
      id: account.id,
      email: account.email,
      displayName: account.displayName,
      photoUrl: account.photoUrl,
      account: account,
    );
  }

  /// Get the underlying GoogleSignInAccount for API access
  GoogleSignInAccount get account => _account;
}

/// Google auth state provider
class GoogleAuthStateNotifier extends AsyncNotifier<GoogleUser?> {
  StreamSubscription<GoogleSignInAuthenticationEvent>? _authSubscription;

  @override
  Future<GoogleUser?> build() async {
    // Ensure GoogleSignIn is initialized
    final initialized = await ref.watch(googleSignInInitializedProvider.future);

    // If initialization failed (e.g., no client ID), return null without trying auth
    if (!initialized) {
      _logger.warning('GoogleSignIn not initialized, skipping auth');
      return null;
    }

    final signIn = GoogleSignIn.instance;

    // Listen to auth events
    _authSubscription?.cancel();
    _authSubscription = signIn.authenticationEvents.listen(
      _handleAuthEvent,
      onError: (e) {
        _logger.error('Auth event error', data: {'error': e.toString()});
      },
    );

    // Cleanup on dispose
    ref.onDispose(() {
      _authSubscription?.cancel();
    });

    // Try lightweight authentication
    try {
      final account = await signIn.attemptLightweightAuthentication();
      if (account != null) {
        _logger.info(
          'Lightweight auth successful',
          data: {'email': account.email},
        );
        return GoogleUser.fromGoogleSignInAccount(account);
      }
    } catch (e) {
      _logger.warning('Lightweight auth failed', data: {'error': e.toString()});
    }

    return null;
  }

  void _handleAuthEvent(GoogleSignInAuthenticationEvent event) {
    switch (event) {
      case GoogleSignInAuthenticationEventSignIn():
        _logger.info('User signed in', data: {'email': event.user.email});
        state = AsyncData(GoogleUser.fromGoogleSignInAccount(event.user));
      case GoogleSignInAuthenticationEventSignOut():
        _logger.info('User signed out');
        state = const AsyncData(null);
    }
  }

  Future<void> signIn() async {
    _logger.info('Starting Google Sign-In');

    // Check if GoogleSignIn is initialized
    final initialized =
        ref.read(googleSignInInitializedProvider).value ?? false;
    if (!initialized) {
      _logger.error(
        'Cannot sign in: GoogleSignIn not initialized (missing client ID?)',
      );
      state = AsyncError(
        Exception('Google Sign-Inが設定されていません。Client IDを確認してください。'),
        StackTrace.current,
      );
      return;
    }

    state = const AsyncLoading();

    try {
      final signIn = GoogleSignIn.instance;

      // Check if platform supports authenticate()
      if (signIn.supportsAuthenticate()) {
        await signIn.authenticate();
        // State will be updated via auth event listener
      } else {
        // For web, we need to use a different approach
        // The user must click the Google Sign-In button rendered by the SDK
        _logger.warning(
          'Platform does not support authenticate(), use renderButton on web',
        );
        state = AsyncError(
          Exception('このプラットフォームではGoogle Sign-Inボタンをクリックしてください'),
          StackTrace.current,
        );
      }
    } on GoogleSignInException catch (e) {
      _logger.error(
        'Sign-in failed',
        data: {'code': e.code.toString(), 'description': e.description},
      );
      if (e.code == GoogleSignInExceptionCode.canceled) {
        state = const AsyncData(null);
      } else {
        state = AsyncError(e, StackTrace.current);
      }
    } catch (e, stack) {
      _logger.error('Sign-in failed', data: {'error': e.toString()});
      state = AsyncError(e, stack);
    }
  }

  Future<void> signOut() async {
    _logger.info('Signing out');
    try {
      await GoogleSignIn.instance.disconnect();
      state = const AsyncData(null);
    } catch (e, stack) {
      _logger.error('Sign-out failed', data: {'error': e.toString()});
      state = AsyncError(e, stack);
    }
  }
}

final googleAuthStateProvider =
    AsyncNotifierProvider<GoogleAuthStateNotifier, GoogleUser?>(
      GoogleAuthStateNotifier.new,
    );

/// Google Drive API client provider
/// Uses the new extension_google_sign_in_as_googleapis_auth 3.0.0 API
final driveApiProvider = FutureProvider<drive.DriveApi?>((ref) async {
  final user = await ref.watch(googleAuthStateProvider.future);
  if (user == null) return null;

  try {
    // Get authorization for Drive scopes using the stored account
    final account = user.account;

    // Request authorization for scopes
    final authorization = await account.authorizationClient
        .authorizationForScopes(_driveScopes);
    if (authorization == null) {
      // Need to request authorization
      _logger.info('Requesting Drive scope authorization');
      try {
        final newAuth = await account.authorizationClient.authorizeScopes(
          _driveScopes,
        );
        // Use the new 3.0.0 API: authClient is on GoogleSignInClientAuthorization
        final httpClient = newAuth.authClient(scopes: _driveScopes);
        return drive.DriveApi(httpClient);
      } on GoogleSignInException catch (e) {
        _logger.error(
          'Authorization failed',
          data: {'code': e.code.toString()},
        );
        return null;
      }
    }

    // Already authorized, create client
    final httpClient = authorization.authClient(scopes: _driveScopes);
    return drive.DriveApi(httpClient);
  } catch (e) {
    _logger.error(
      'Failed to create Drive API client',
      data: {'error': e.toString()},
    );
    return null;
  }
});

/// 進捗コールバックの型定義
/// step: 'download' | 'merge' | 'upload' | 'finish'
typedef SyncProgressCallback =
    void Function(String step, int processed, int total);

/// Google Drive sync service
/// Desktop版と同じappDataFolderとファイル形式を使用してデータを共有
class GoogleDriveSyncService {
  final drive.DriveApi? _driveApi;
  final Ref _ref;

  GoogleDriveSyncService(this._driveApi, this._ref);

  /// Desktop版と同じファイル名を使用
  static const _memosFileName = 'synapse_memos.json';
  static const _metadataFileName = 'synapse_metadata.json';

  /// 双方向同期：Driveからダウンロードしてマージ、その後アップロード
  Future<void> syncAll() async {
    await syncAllWithProgress(null);
  }

  /// 進捗コールバック付き双方向同期
  Future<void> syncAllWithProgress(
    void Function(String step, int processed, int total)? onProgress,
  ) async {
    if (_driveApi == null) {
      _logger.warning('Drive API not available');
      return;
    }

    _logger.info('Starting sync');
    final stopwatch = Stopwatch()..start();

    try {
      // 1. まずDriveからダウンロード
      onProgress?.call('download', 0, 0);
      final remoteMemos = await _downloadFromDrive();
      _logger.info(
        'Downloaded from Drive',
        data: {'count': remoteMemos.length},
      );
      onProgress?.call('download', remoteMemos.length, remoteMemos.length);

      // 2. ローカルメモを取得
      onProgress?.call('merge', 0, 0);
      final repo = _ref.read(memoRepositoryProvider);
      final localMemos = await repo.getAll();
      _logger.info('Local memos', data: {'count': localMemos.length});

      // 3. マージ（リモートのメモをローカルに追加/更新）
      final mergedMemos = _mergeMemos(localMemos, remoteMemos);
      _logger.info('Merged memos', data: {'count': mergedMemos.length});
      onProgress?.call('merge', mergedMemos.length, mergedMemos.length);

      // 4. リモートにあってローカルにないメモを一括保存（バッチ処理でリビルドを1回に）
      final newMemos = remoteMemos.where((memo) {
        return !localMemos.any((m) => m.id == memo.id);
      }).toList();

      if (newMemos.isNotEmpty) {
        await repo.saveAll(newMemos);
        _logger.info(
          'Saved new remote memos to local',
          data: {'count': newMemos.length},
        );
      }

      // 5. マージ結果をDriveにアップロード
      onProgress?.call('upload', 0, mergedMemos.length);
      await _uploadToDrive(mergedMemos);
      onProgress?.call('upload', mergedMemos.length, mergedMemos.length);

      onProgress?.call('finish', 1, 1);

      stopwatch.stop();
      _logger.info(
        'Sync completed',
        data: {
          'localCount': localMemos.length,
          'remoteCount': remoteMemos.length,
          'mergedCount': mergedMemos.length,
          'durationMs': stopwatch.elapsedMilliseconds,
        },
      );
    } catch (e) {
      _logger.error('Sync failed', data: {'error': e.toString()});
      rethrow;
    }
  }

  /// appDataFolder内のファイルを検索
  Future<String?> _findFile(String fileName) async {
    if (_driveApi == null) return null;

    try {
      final result = await _driveApi.files.list(
        spaces: 'appDataFolder',
        q: "name = '$fileName'",
        pageSize: 1,
      );

      if (result.files != null && result.files!.isNotEmpty) {
        return result.files!.first.id;
      }
    } catch (e) {
      _logger.warning('File search failed', data: {'error': e.toString()});
    }
    return null;
  }

  /// Driveからメモをダウンロード（Desktop版と同じ形式）
  Future<List<AIMemo>> _downloadFromDrive() async {
    if (_driveApi == null) return [];

    try {
      final fileId = await _findFile(_memosFileName);
      if (fileId == null) {
        _logger.info('No memos file found on Drive');
        return [];
      }

      final media =
          await _driveApi.files.get(
                fileId,
                downloadOptions: drive.DownloadOptions.fullMedia,
              )
              as drive.Media;

      final bytes = <int>[];
      await for (final chunk in media.stream) {
        bytes.addAll(chunk);
      }

      final jsonStr = utf8.decode(bytes);
      final jsonList = jsonDecode(jsonStr) as List<dynamic>;

      final memos = <AIMemo>[];
      for (final json in jsonList) {
        try {
          memos.add(AIMemo.fromJson(json as Map<String, dynamic>));
        } catch (e) {
          _logger.warning(
            'Failed to parse memo',
            data: {'error': e.toString()},
          );
        }
      }

      return memos;
    } catch (e) {
      _logger.error(
        'Download from Drive failed',
        data: {'error': e.toString()},
      );
      return [];
    }
  }

  /// DriveにメモをアップロードDesktop版と同じ形式）
  Future<void> _uploadToDrive(List<AIMemo> memos) async {
    if (_driveApi == null) return;

    try {
      // メモをJSON配列に変換（Desktop版と同じ形式）
      final memosJson = jsonEncode(memos.map((m) => m.toJson()).toList());
      final bytes = utf8.encode(memosJson);

      final existingFileId = await _findFile(_memosFileName);

      if (existingFileId != null) {
        // 既存ファイルを更新
        await _driveApi.files.update(
          drive.File()..modifiedTime = DateTime.now(),
          existingFileId,
          uploadMedia: drive.Media(Stream.value(bytes), bytes.length),
        );
        _logger.debug('Updated memos file on Drive');
      } else {
        // 新規ファイルを作成（appDataFolderに）
        await _driveApi.files.create(
          drive.File()
            ..name = _memosFileName
            ..parents = ['appDataFolder'],
          uploadMedia: drive.Media(Stream.value(bytes), bytes.length),
        );
        _logger.debug('Created memos file in appDataFolder');
      }

      // メタデータも保存
      await _saveMetadata(memos.length);
    } catch (e) {
      _logger.error('Upload to Drive failed', data: {'error': e.toString()});
      rethrow;
    }
  }

  /// メタデータを保存
  Future<void> _saveMetadata(int memoCount) async {
    if (_driveApi == null) return;

    try {
      final metadata = {
        'lastSync': DateTime.now().toIso8601String(),
        'memoCount': memoCount,
        'version': '1.0.0',
        'device': 'web',
      };

      final jsonStr = jsonEncode(metadata);
      final bytes = utf8.encode(jsonStr);

      final existingId = await _findFile(_metadataFileName);

      if (existingId != null) {
        await _driveApi.files.update(
          drive.File()..modifiedTime = DateTime.now(),
          existingId,
          uploadMedia: drive.Media(Stream.value(bytes), bytes.length),
        );
      } else {
        await _driveApi.files.create(
          drive.File()
            ..name = _metadataFileName
            ..parents = ['appDataFolder'],
          uploadMedia: drive.Media(Stream.value(bytes), bytes.length),
        );
      }
    } catch (e) {
      _logger.warning('Failed to save metadata', data: {'error': e.toString()});
    }
  }

  /// ローカルとリモートのメモをマージ
  /// 同じIDのメモは更新日時が新しい方を採用
  List<AIMemo> _mergeMemos(List<AIMemo> local, List<AIMemo> remote) {
    final merged = <String, AIMemo>{};

    // ローカルメモを追加
    for (final memo in local) {
      merged[memo.id] = memo;
    }

    // リモートメモをマージ（新しい方を採用）
    for (final memo in remote) {
      final existing = merged[memo.id];
      if (existing == null) {
        // ローカルにない → 追加
        merged[memo.id] = memo;
      } else if (memo.updatedAt.isAfter(existing.updatedAt)) {
        // リモートの方が新しい → 上書き
        merged[memo.id] = memo;
      }
      // ローカルの方が新しい場合はそのまま
    }

    return merged.values.toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  /// 外部から呼び出せるダウンロードメソッド
  Future<List<AIMemo>> downloadAll() async {
    if (_driveApi == null) {
      _logger.warning('Drive API not available');
      return [];
    }

    _logger.info('Downloading memos from Drive');
    return await _downloadFromDrive();
  }
}

final googleDriveSyncServiceProvider = Provider<GoogleDriveSyncService>((ref) {
  final driveApiAsync = ref.watch(driveApiProvider);
  final driveApi = driveApiAsync.value;
  return GoogleDriveSyncService(driveApi, ref);
});

/// 同期状態を管理するProvider
/// UI側で同期中の表示やエラーハンドリングに使用
enum SyncStatus { idle, syncing, success, error }

/// 同期ステップ（プログレス表示用）
enum SyncStep {
  preparing('準備中...'),
  downloading('ダウンロード中...'),
  merging('マージ中...'),
  uploading('アップロード中...'),
  finishing('完了処理中...');

  final String label;
  const SyncStep(this.label);
}

class SyncState {
  final SyncStatus status;
  final String? message;
  final DateTime? lastSyncTime;

  /// 進捗率 (0.0 - 1.0)
  final double progress;

  /// 現在のステップ
  final SyncStep? currentStep;

  /// 処理中のアイテム数
  final int? processedCount;
  final int? totalCount;

  const SyncState({
    this.status = SyncStatus.idle,
    this.message,
    this.lastSyncTime,
    this.progress = 0.0,
    this.currentStep,
    this.processedCount,
    this.totalCount,
  });

  SyncState copyWith({
    SyncStatus? status,
    String? message,
    DateTime? lastSyncTime,
    double? progress,
    SyncStep? currentStep,
    int? processedCount,
    int? totalCount,
  }) {
    return SyncState(
      status: status ?? this.status,
      message: message ?? this.message,
      lastSyncTime: lastSyncTime ?? this.lastSyncTime,
      progress: progress ?? this.progress,
      currentStep: currentStep ?? this.currentStep,
      processedCount: processedCount ?? this.processedCount,
      totalCount: totalCount ?? this.totalCount,
    );
  }

  /// 進捗ラベル（「3/10 ダウンロード中...」のような形式）
  String get progressLabel {
    if (currentStep == null) return message ?? '';
    if (processedCount != null && totalCount != null && totalCount! > 0) {
      return '$processedCount/$totalCount ${currentStep!.label}';
    }
    return currentStep!.label;
  }
}

/// 同期ステート管理Notifier
/// デバウンス機能付きで連続同期を防止
class SyncStateNotifier extends Notifier<SyncState> {
  Timer? _debounceTimer;
  bool _isSyncing = false;

  @override
  SyncState build() {
    ref.onDispose(() {
      _debounceTimer?.cancel();
    });
    return const SyncState();
  }

  /// デバウンス付き同期
  /// 連続クリックされても5秒間は再実行しない
  Future<void> syncWithDebounce() async {
    if (_isSyncing) {
      _logger.info('Sync already in progress, skipping');
      return;
    }

    // 前回の同期から5秒以内なら無視
    if (state.lastSyncTime != null) {
      final elapsed = DateTime.now().difference(state.lastSyncTime!);
      if (elapsed.inSeconds < 5) {
        _logger.info(
          'Sync debounced',
          data: {'elapsedSeconds': elapsed.inSeconds},
        );
        return;
      }
    }

    await _performSync();
  }

  /// 強制同期（デバウンス無視）
  Future<void> syncForced() async {
    if (_isSyncing) {
      _logger.info('Sync already in progress, skipping');
      return;
    }
    await _performSync();
  }

  /// 進捗を更新するヘルパー
  void _updateProgress(
    SyncStep step, {
    double progress = 0.0,
    int? processed,
    int? total,
  }) {
    state = state.copyWith(
      status: SyncStatus.syncing,
      currentStep: step,
      progress: progress,
      processedCount: processed,
      totalCount: total,
    );
  }

  Future<void> _performSync() async {
    _isSyncing = true;
    _updateProgress(SyncStep.preparing, progress: 0.0);

    try {
      // Drive APIの状態を確認
      var driveApi = ref.read(driveApiProvider).value;

      // Drive APIがnullの場合、providerを無効化して再取得を試みる
      // OAuth認可ポップアップ後にキャッシュをリフレッシュする
      if (driveApi == null) {
        _logger.info(
          'Drive API not available, invalidating provider and retrying',
        );
        ref.invalidate(driveApiProvider);

        // 再取得を待つ
        driveApi = await ref.read(driveApiProvider.future);

        if (driveApi == null) {
          // まだnullの場合、認可が必要
          _logger.warning(
            'Drive API still not available after refresh - authorization may be required',
          );
          state = state.copyWith(
            status: SyncStatus.error,
            message: 'Google Driveの認可が必要です。もう一度お試しください。',
            progress: 0.0,
          );
          return;
        }

        _logger.info('Drive API obtained after refresh');
      }

      _updateProgress(SyncStep.downloading, progress: 0.2);

      final syncService = ref.read(googleDriveSyncServiceProvider);
      await syncService.syncAllWithProgress((step, processed, total) {
        final stepProgress = switch (step) {
          'download' => 0.2,
          'merge' => 0.5,
          'upload' => 0.7,
          'finish' => 0.9,
          _ => state.progress,
        };
        final syncStep = switch (step) {
          'download' => SyncStep.downloading,
          'merge' => SyncStep.merging,
          'upload' => SyncStep.uploading,
          'finish' => SyncStep.finishing,
          _ => state.currentStep ?? SyncStep.preparing,
        };
        _updateProgress(
          syncStep,
          progress: stepProgress,
          processed: processed,
          total: total,
        );
      });

      // 同期完了後、UIを確実に更新するためにメモストリームを無効化
      ref.invalidate(memosStreamProvider);
      _logger.info('Invalidated memosStreamProvider after sync');

      state = SyncState(
        status: SyncStatus.success,
        message: '同期完了',
        lastSyncTime: DateTime.now(),
        progress: 1.0,
      );
    } catch (e) {
      _logger.error('Sync failed in notifier', data: {'error': e.toString()});
      state = state.copyWith(
        status: SyncStatus.error,
        message: '同期エラー: ${e.toString()}',
        progress: 0.0,
      );
    } finally {
      _isSyncing = false;
    }
  }
}

final syncStateProvider = NotifierProvider<SyncStateNotifier, SyncState>(
  SyncStateNotifier.new,
);

/// Google Driveに接続されているかどうかを監視するProvider
final isDriveConnectedProvider = Provider<bool>((ref) {
  final authState = ref.watch(googleAuthStateProvider);
  return authState.value != null;
});

/// Google Drive Service Provider（削除機能付き）
/// Desktop版との互換性のためのラッパー
class GoogleDriveService {
  final drive.DriveApi? _driveApi;

  GoogleDriveService(this._driveApi);

  static const _memosFileName = 'synapse_memos.json';
  static const _metadataFileName = 'synapse_metadata.json';

  /// appDataFolder内のすべてのバックアップを削除
  Future<void> deleteAllBackups() async {
    if (_driveApi == null) {
      throw Exception('Google Driveに接続されていません');
    }

    try {
      // appDataFolder内のファイルをリスト
      final files = await _driveApi.files.list(
        spaces: 'appDataFolder',
        q: "name = '$_memosFileName' or name = '$_metadataFileName'",
      );

      if (files.files == null || files.files!.isEmpty) {
        _logger.info('No backup files found on Drive');
        return;
      }

      // 各ファイルを削除
      for (final file in files.files!) {
        if (file.id != null) {
          await _driveApi.files.delete(file.id!);
          _logger.info(
            'Deleted file from Drive',
            data: {'fileName': file.name},
          );
        }
      }

      _logger.info('All backup files deleted from Drive');
    } catch (e) {
      _logger.error('Failed to delete backups', data: {'error': e.toString()});
      rethrow;
    }
  }
}

final googleDriveServiceProvider = Provider<GoogleDriveService>((ref) {
  final driveApiAsync = ref.watch(driveApiProvider);
  return GoogleDriveService(driveApiAsync.value);
});
