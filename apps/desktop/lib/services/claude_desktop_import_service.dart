import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:synapse_core/synapse_core.dart';

/// インポート状態
enum ImportState {
  idle,
  reading,
  parsing,
  importing,
  completed,
  error,
}

/// インポート進捗
class ImportProgress {
  final ImportState state;
  final int totalConversations;
  final int processedConversations;
  final int importedMemos;
  final int skippedMemos;
  final String? error;
  final DateTime? startedAt;
  final DateTime? completedAt;

  const ImportProgress({
    this.state = ImportState.idle,
    this.totalConversations = 0,
    this.processedConversations = 0,
    this.importedMemos = 0,
    this.skippedMemos = 0,
    this.error,
    this.startedAt,
    this.completedAt,
  });

  ImportProgress copyWith({
    ImportState? state,
    int? totalConversations,
    int? processedConversations,
    int? importedMemos,
    int? skippedMemos,
    String? error,
    DateTime? startedAt,
    DateTime? completedAt,
  }) {
    return ImportProgress(
      state: state ?? this.state,
      totalConversations: totalConversations ?? this.totalConversations,
      processedConversations:
          processedConversations ?? this.processedConversations,
      importedMemos: importedMemos ?? this.importedMemos,
      skippedMemos: skippedMemos ?? this.skippedMemos,
      error: error ?? this.error,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  double get progressPercent {
    if (totalConversations == 0) return 0;
    return processedConversations / totalConversations;
  }

  Duration? get duration {
    if (startedAt == null) return null;
    final end = completedAt ?? DateTime.now();
    return end.difference(startedAt!);
  }

  bool get isActive =>
      state == ImportState.reading ||
      state == ImportState.parsing ||
      state == ImportState.importing;
}

/// インポート結果
class ImportResult {
  final bool success;
  final List<AIMemo> newMemos;      // 新規追加
  final List<AIMemo> updatedMemos;  // 更新（メッセージ増加）
  final int skippedCount;           // スキップ（変更なし）
  final String? error;

  const ImportResult({
    required this.success,
    this.newMemos = const [],
    this.updatedMemos = const [],
    this.skippedCount = 0,
    this.error,
  });

  /// 全メモ（新規 + 更新）
  List<AIMemo> get memos => [...newMemos, ...updatedMemos];

  factory ImportResult.success({
    List<AIMemo> newMemos = const [],
    List<AIMemo> updatedMemos = const [],
    int skippedCount = 0,
  }) =>
      ImportResult(
        success: true,
        newMemos: newMemos,
        updatedMemos: updatedMemos,
        skippedCount: skippedCount,
      );

  factory ImportResult.failure(String error) => ImportResult(
        success: false,
        error: error,
      );
}

/// Claude Desktop エクスポートデータのインポートサービス
///
/// conversations.json をパースして AIMemo に変換します。
/// 大きなファイル（35MB+）を効率的に処理するため Isolate を使用。
class ClaudeDesktopImportService {
  static final ClaudeDesktopImportService instance =
      ClaudeDesktopImportService._internal();
  ClaudeDesktopImportService._internal();

  final _logger = Logger('ClaudeDesktopImportService');
  final _progressController = StreamController<ImportProgress>.broadcast();

  ImportProgress _progress = const ImportProgress();

  /// 現在の進捗状況
  ImportProgress get progress => _progress;

  /// 進捗ストリーム
  Stream<ImportProgress> get progressStream => _progressController.stream;

  void _updateProgress(ImportProgress newProgress) {
    _progress = newProgress;
    _progressController.add(newProgress);
  }

  /// ファイルを検証
  ///
  /// ファイルが存在し、正しいJSON形式かを確認
  Future<bool> validateFile(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        _logger.warning('File not found: $filePath');
        return false;
      }

      // 最初の数バイトを読んで配列かチェック
      final raf = await file.open();
      try {
        final bytes = await raf.read(100);
        final start = utf8.decode(bytes).trim();
        if (!start.startsWith('[')) {
          _logger.warning('File is not a JSON array');
          return false;
        }
        return true;
      } finally {
        await raf.close();
      }
    } catch (e) {
      _logger.error('File validation failed', error: e);
      return false;
    }
  }

  /// conversations.json をインポート
  ///
  /// 大きなファイルは Isolate で処理して UI をブロックしない
  /// `existingMemoData` は既存メモの `Map<ID, updated_at>`
  Future<ImportResult> importFromFile(
    String filePath, {
    Map<String, DateTime>? existingMemoData,
  }) async {
    try {
      _updateProgress(ImportProgress(
        state: ImportState.reading,
        startedAt: DateTime.now(),
      ));

      _logger.info('Starting import from: $filePath');

      // ファイルを読み込む
      final file = File(filePath);
      if (!await file.exists()) {
        throw Exception('ファイルが見つかりません: $filePath');
      }

      final fileSize = await file.length();
      _logger.debug('File size: ${(fileSize / 1024 / 1024).toStringAsFixed(2)} MB');

      _updateProgress(_progress.copyWith(state: ImportState.parsing));

      // 大きなファイルは Isolate で処理
      final List<AIMemo> newMemos;
      final List<AIMemo> updatedMemos;
      int skippedCount = 0;

      if (fileSize > 5 * 1024 * 1024) {
        // 5MB以上は Isolate で処理
        _logger.debug('Using Isolate for large file');
        final result = await _parseInIsolate(filePath, existingMemoData);
        newMemos = result.$1;
        updatedMemos = result.$2;
        skippedCount = result.$3;
      } else {
        // 小さいファイルはメインスレッドで処理
        final content = await file.readAsString();
        final result = _parseConversationsJson(content, existingMemoData);
        newMemos = result.$1;
        updatedMemos = result.$2;
        skippedCount = result.$3;
      }

      final totalImported = newMemos.length + updatedMemos.length;
      _updateProgress(_progress.copyWith(
        state: ImportState.completed,
        totalConversations: totalImported + skippedCount,
        processedConversations: totalImported + skippedCount,
        importedMemos: totalImported,
        skippedMemos: skippedCount,
        completedAt: DateTime.now(),
      ));

      _logger.info(
        'Import completed: ${newMemos.length} new, ${updatedMemos.length} updated, $skippedCount skipped',
      );

      return ImportResult.success(
        newMemos: newMemos,
        updatedMemos: updatedMemos,
        skippedCount: skippedCount,
      );
    } catch (e, stack) {
      _logger.error('Import failed', error: e, stackTrace: stack);
      _updateProgress(_progress.copyWith(
        state: ImportState.error,
        error: e.toString(),
        completedAt: DateTime.now(),
      ));
      return ImportResult.failure(e.toString());
    }
  }

  /// Isolate でパース処理を実行
  Future<(List<AIMemo>, List<AIMemo>, int)> _parseInIsolate(
    String filePath,
    Map<String, DateTime>? existingMemoData,
  ) async {
    final receivePort = ReceivePort();

    // DateTime を ISO 8601 文字列に変換（Isolate間転送用）
    final existingDataForIsolate = existingMemoData?.map(
      (key, value) => MapEntry(key, value.toIso8601String()),
    );

    await Isolate.spawn(
      _isolateParser,
      (
        filePath,
        existingDataForIsolate,
        receivePort.sendPort,
      ),
    );

    final result = await receivePort.first;

    if (result is String && result.startsWith('パース中にエラー')) {
      // エラーメッセージ
      throw Exception(result);
    }

    // JSON文字列として受信し、デコード
    final data = jsonDecode(result as String) as Map<String, dynamic>;
    final newMemosJson = data['newMemos'] as List;
    final updatedMemosJson = data['updatedMemos'] as List;
    final skipped = data['skipped'] as int;

    final newMemos = newMemosJson
        .map((json) => AIMemo.fromJson(json as Map<String, dynamic>))
        .toList();
    final updatedMemos = updatedMemosJson
        .map((json) => AIMemo.fromJson(json as Map<String, dynamic>))
        .toList();

    return (newMemos, updatedMemos, skipped);
  }

  /// Isolate 用のパーサー関数
  static void _isolateParser(
    (String, Map<String, String>?, SendPort) args,
  ) {
    final (filePath, existingDataStrings, sendPort) = args;

    try {
      final file = File(filePath);
      final content = file.readAsStringSync();

      // ISO 8601 文字列を DateTime に復元
      final existingMemoData = existingDataStrings?.map(
        (key, value) => MapEntry(key, DateTime.parse(value)),
      );

      final (newMemos, updatedMemos, skipped) =
          _parseConversationsJson(content, existingMemoData);

      // AIMemo を JSON 文字列に変換して送信（Isolate 間でオブジェクト共有不可）
      final jsonString = jsonEncode({
        'newMemos': newMemos.map((m) => m.toJson()).toList(),
        'updatedMemos': updatedMemos.map((m) => m.toJson()).toList(),
        'skipped': skipped,
      });
      sendPort.send(jsonString);
    } catch (e) {
      sendPort.send('パース中にエラー: $e');
    }
  }

  /// JSON をパースして AIMemo リストに変換（スマートマージ対応）
  ///
  /// `existingMemoData` は既存メモの `Map<ID, updated_at>`
  /// - 新規: IDが存在しない
  /// - 更新: IDが存在し、updated_at が新しい
  /// - スキップ: IDが存在し、updated_at が同じか古い
  static (List<AIMemo>, List<AIMemo>, int) _parseConversationsJson(
    String content,
    Map<String, DateTime>? existingMemoData,
  ) {
    final List<dynamic> conversations = jsonDecode(content);
    final newMemos = <AIMemo>[];
    final updatedMemos = <AIMemo>[];
    var skipped = 0;

    for (final conv in conversations) {
      final convMap = conv as Map<String, dynamic>;
      final uuid = convMap['uuid'] as String?;
      final chatMessages = convMap['chat_messages'] as List? ?? [];
      final updatedAtStr = convMap['updated_at'] as String?;

      // メッセージがない会話はスキップ
      if (chatMessages.isEmpty) {
        skipped++;
        continue;
      }

      // スマートマージ判定（updated_at で比較、秒単位で比較して精度問題を回避）
      if (uuid != null && existingMemoData != null && existingMemoData.containsKey(uuid)) {
        final existingUpdatedAt = existingMemoData[uuid]!;
        final newUpdatedAt = updatedAtStr != null
            ? DateTime.tryParse(updatedAtStr)
            : null;

        // 秒単位で比較（ミリ秒/マイクロ秒の精度差を無視）
        final existingSeconds = existingUpdatedAt.millisecondsSinceEpoch ~/ 1000;
        final newSeconds = newUpdatedAt != null
            ? newUpdatedAt.millisecondsSinceEpoch ~/ 1000
            : 0;

        if (newUpdatedAt != null && newSeconds > existingSeconds) {
          // updated_at が新しい → 更新対象
          final memo = _convertToMemo(convMap);
          if (memo != null) {
            updatedMemos.add(memo);
          } else {
            skipped++;
          }
        } else {
          // updated_at が同じか古い → スキップ
          skipped++;
        }
        continue;
      }

      // 新規メモ
      final memo = _convertToMemo(convMap);
      if (memo != null) {
        newMemos.add(memo);
      } else {
        skipped++;
      }
    }

    return (newMemos, updatedMemos, skipped);
  }

  /// 単一の会話を AIMemo に変換
  static AIMemo? _convertToMemo(Map<String, dynamic> conv) {
    try {
      final uuid = conv['uuid'] as String? ?? '';
      final name = conv['name'] as String? ?? '';
      final summary = conv['summary'] as String?;
      final createdAtStr = conv['created_at'] as String?;
      final updatedAtStr = conv['updated_at'] as String?;
      final chatMessages = conv['chat_messages'] as List? ?? [];

      // メッセージがない会話はスキップ
      if (chatMessages.isEmpty) {
        return null;
      }

      // メッセージを変換
      final messages = <Message>[];
      for (final msg in chatMessages) {
        final msgMap = msg as Map<String, dynamic>;
        final message = _convertMessage(msgMap);
        if (message != null) {
          messages.add(message);
        }
      }

      // メッセージが全て変換できなかった場合はスキップ
      if (messages.isEmpty) {
        return null;
      }

      // タイトルを決定: name > 最初のユーザーメッセージの冒頭
      String title = name;
      if (title.isEmpty) {
        final firstUserMsg = messages.firstWhere(
          (m) => m.role == MessageRole.user,
          orElse: () => messages.first,
        );
        title = _truncateTitle(firstUserMsg.content);
      }

      // 日時をパース
      final createdAt = createdAtStr != null
          ? DateTime.tryParse(createdAtStr) ?? DateTime.now()
          : DateTime.now();
      final updatedAt = updatedAtStr != null
          ? DateTime.tryParse(updatedAtStr) ?? createdAt
          : createdAt;

      return AIMemo(
        id: uuid.isNotEmpty ? uuid : _generateId(),
        title: title,
        source: const AISource(
          platform: AIPlatform.claudeDesktop,
          client: AIClient.desktop,
        ),
        messages: messages,
        summary: summary?.isNotEmpty == true ? summary : null,
        createdAt: createdAt,
        updatedAt: updatedAt,
        capturedAt: DateTime.now(),
      );
    } catch (e) {
      return null;
    }
  }

  /// メッセージを変換
  static Message? _convertMessage(Map<String, dynamic> msg) {
    try {
      final sender = msg['sender'] as String?;
      final text = msg['text'] as String?;
      final timestampStr = msg['created_at'] as String?;

      // sender を role に変換
      final role = switch (sender) {
        'human' => MessageRole.user,
        'assistant' => MessageRole.assistant,
        _ => null,
      };

      if (role == null || text == null || text.isEmpty) {
        return null;
      }

      final timestamp =
          timestampStr != null ? DateTime.tryParse(timestampStr) : null;

      return Message(
        role: role,
        content: text,
        timestamp: timestamp,
      );
    } catch (e) {
      return null;
    }
  }

  /// タイトルを50文字以内に切り詰める
  static String _truncateTitle(String content) {
    // 改行を除去
    final singleLine = content.replaceAll(RegExp(r'\s+'), ' ').trim();

    if (singleLine.length <= 50) {
      return singleLine;
    }
    return '${singleLine.substring(0, 47)}...';
  }

  /// 一意なIDを生成
  static String _generateId() {
    return 'claude_${DateTime.now().millisecondsSinceEpoch}_${_randomString(8)}';
  }

  static String _randomString(int length) {
    const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
    final random = DateTime.now().microsecondsSinceEpoch;
    return List.generate(
      length,
      (i) => chars[(random + i * 7) % chars.length],
    ).join();
  }

  /// リソースを解放
  void dispose() {
    _progressController.close();
  }
}
