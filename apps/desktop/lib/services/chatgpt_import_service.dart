import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:synapse_core/synapse_core.dart';

/// ChatGPT エクスポートデータのインポートサービス
///
/// conversations.json をパースして AIMemo に変換します。
/// ChatGPT は会話をツリー構造（mapping）で保持し、複数ブランチ（再生成・編集）に対応。
/// メインブランチ（current_node から辿る）のみをインポート。
class ChatGPTImportService {
  static final ChatGPTImportService instance =
      ChatGPTImportService._internal();
  ChatGPTImportService._internal();

  final _logger = Logger('ChatGPTImportService');
  final _progressController = StreamController<ChatGPTImportProgress>.broadcast();

  ChatGPTImportProgress _progress = const ChatGPTImportProgress();

  /// 現在の進捗状況
  ChatGPTImportProgress get progress => _progress;

  /// 進捗ストリーム
  Stream<ChatGPTImportProgress> get progressStream => _progressController.stream;

  void _updateProgress(ChatGPTImportProgress newProgress) {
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
  Future<ChatGPTImportResult> importFromFile(
    String filePath, {
    Map<String, DateTime>? existingMemoData,
  }) async {
    try {
      _updateProgress(ChatGPTImportProgress(
        state: ChatGPTImportState.reading,
        startedAt: DateTime.now(),
      ));

      _logger.info('Starting ChatGPT import from: $filePath');

      // ファイルを読み込む
      final file = File(filePath);
      if (!await file.exists()) {
        throw Exception('ファイルが見つかりません: $filePath');
      }

      final fileSize = await file.length();
      _logger.debug('File size: ${(fileSize / 1024 / 1024).toStringAsFixed(2)} MB');

      _updateProgress(_progress.copyWith(state: ChatGPTImportState.parsing));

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
        state: ChatGPTImportState.completed,
        totalConversations: totalImported + skippedCount,
        processedConversations: totalImported + skippedCount,
        importedMemos: totalImported,
        skippedMemos: skippedCount,
        completedAt: DateTime.now(),
      ));

      _logger.info(
        'Import completed: ${newMemos.length} new, ${updatedMemos.length} updated, $skippedCount skipped',
      );

      return ChatGPTImportResult.success(
        newMemos: newMemos,
        updatedMemos: updatedMemos,
        skippedCount: skippedCount,
      );
    } catch (e, stack) {
      _logger.error('Import failed', error: e, stackTrace: stack);
      _updateProgress(_progress.copyWith(
        state: ChatGPTImportState.error,
        error: e.toString(),
        completedAt: DateTime.now(),
      ));
      return ChatGPTImportResult.failure(e.toString());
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
  /// ChatGPT は会話をツリー構造で保持:
  /// - mapping: メッセージID → メッセージデータ のマップ
  /// - current_node: 現在のメインブランチの末端メッセージID
  /// - parent/children: 親子関係でツリーを構成
  ///
  /// `existingMemoData` は既存メモの `Map<ID, updated_at>`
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
      final id = convMap['id'] as String?;
      final mapping = convMap['mapping'] as Map<String, dynamic>?;
      final updateTime = convMap['update_time'];

      // mapping がない会話はスキップ
      if (mapping == null || mapping.isEmpty) {
        skipped++;
        continue;
      }

      // update_time を DateTime に変換（Unix timestamp 秒 + 小数）
      DateTime? newUpdatedAt;
      if (updateTime != null) {
        if (updateTime is num) {
          newUpdatedAt = DateTime.fromMillisecondsSinceEpoch(
            (updateTime * 1000).toInt(),
          );
        }
      }

      // スマートマージ判定（update_time で比較、秒単位で比較して精度問題を回避）
      if (id != null && existingMemoData != null && existingMemoData.containsKey(id)) {
        final existingUpdatedAt = existingMemoData[id]!;

        // 秒単位で比較（ミリ秒/マイクロ秒の精度差を無視）
        final existingSeconds = existingUpdatedAt.millisecondsSinceEpoch ~/ 1000;
        final newSeconds = newUpdatedAt != null
            ? newUpdatedAt.millisecondsSinceEpoch ~/ 1000
            : 0;

        if (newUpdatedAt != null && newSeconds > existingSeconds) {
          // update_time が新しい → 更新対象
          final memo = _convertToMemo(convMap);
          if (memo != null) {
            updatedMemos.add(memo);
          } else {
            skipped++;
          }
        } else {
          // update_time が同じか古い → スキップ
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
  ///
  /// ChatGPT の mapping 構造からメインブランチを抽出:
  /// 1. current_node から親を辿ってルートまで遡る
  /// 2. 逆順にしてメッセージリストを作成
  static AIMemo? _convertToMemo(Map<String, dynamic> conv) {
    try {
      final id = conv['id'] as String? ?? '';
      final title = conv['title'] as String? ?? '';
      final mapping = conv['mapping'] as Map<String, dynamic>?;
      final currentNode = conv['current_node'] as String?;
      final createTime = conv['create_time'];
      final updateTime = conv['update_time'];
      final modelSlug = conv['default_model_slug'] as String?;
      final gizmoId = conv['gizmo_id'] as String?;

      if (mapping == null || mapping.isEmpty) {
        return null;
      }

      // current_node から親を辿ってメッセージを収集
      final messages = _extractMainBranchMessages(mapping, currentNode);

      // メッセージが全て変換できなかった場合はスキップ
      if (messages.isEmpty) {
        return null;
      }

      // タイトルを決定: title > 最初のユーザーメッセージの冒頭
      String finalTitle = title;
      if (finalTitle.isEmpty) {
        final firstUserMsg = messages.firstWhere(
          (m) => m.role == MessageRole.user,
          orElse: () => messages.first,
        );
        finalTitle = _truncateTitle(firstUserMsg.content);
      }

      // 日時をパース（Unix timestamp 秒）
      final createdAt = createTime != null && createTime is num
          ? DateTime.fromMillisecondsSinceEpoch((createTime * 1000).toInt())
          : DateTime.now();
      final updatedAt = updateTime != null && updateTime is num
          ? DateTime.fromMillisecondsSinceEpoch((updateTime * 1000).toInt())
          : createdAt;

      // モデル情報を構築
      String? model = modelSlug;
      if (gizmoId != null) {
        // GPTs を使用した会話
        model = model != null ? '$model (GPTs)' : 'GPTs';
      }

      return AIMemo(
        id: id.isNotEmpty ? id : _generateId(),
        title: finalTitle,
        source: AISource(
          platform: AIPlatform.chatgptWeb,
          client: AIClient.browser,
          model: model,
        ),
        messages: messages,
        createdAt: createdAt,
        updatedAt: updatedAt,
        capturedAt: DateTime.now(),
      );
    } catch (e) {
      return null;
    }
  }

  /// ツリー構造からメインブランチのメッセージを抽出
  ///
  /// current_node から parent を辿ってルートまで遡り、逆順にする
  static List<Message> _extractMainBranchMessages(
    Map<String, dynamic> mapping,
    String? currentNode,
  ) {
    if (currentNode == null) {
      // current_node がない場合、全ノードから最後のものを探す
      currentNode = _findLastNode(mapping);
      if (currentNode == null) return [];
    }

    final messageChain = <Message>[];
    String? nodeId = currentNode;

    // parent を辿ってルートまで遡る
    while (nodeId != null) {
      final node = mapping[nodeId] as Map<String, dynamic>?;
      if (node == null) break;

      final messageData = node['message'] as Map<String, dynamic>?;
      if (messageData != null) {
        final message = _convertMessage(messageData);
        if (message != null) {
          messageChain.add(message);
        }
      }

      nodeId = node['parent'] as String?;
    }

    // ルート→リーフの順に並べ替え
    return messageChain.reversed.toList();
  }

  /// mapping から最後のノードを探す（current_node がない場合のフォールバック）
  static String? _findLastNode(Map<String, dynamic> mapping) {
    // children が空のノード（リーフノード）を探す
    for (final entry in mapping.entries) {
      final node = entry.value as Map<String, dynamic>?;
      if (node == null) continue;

      final children = node['children'] as List?;
      if (children == null || children.isEmpty) {
        // メッセージがあるリーフノードを返す
        final message = node['message'];
        if (message != null) {
          return entry.key;
        }
      }
    }
    return null;
  }

  /// メッセージを変換
  static Message? _convertMessage(Map<String, dynamic> msg) {
    try {
      final author = msg['author'] as Map<String, dynamic>?;
      final content = msg['content'] as Map<String, dynamic>?;
      final createTime = msg['create_time'];
      // status は現在未使用だが、将来の拡張用に残す可能性あり
      // final status = msg['status'] as String?;

      if (author == null || content == null) {
        return null;
      }

      // author.role を MessageRole に変換
      final roleStr = author['role'] as String?;
      final role = switch (roleStr) {
        'user' => MessageRole.user,
        'assistant' => MessageRole.assistant,
        'system' => null, // システムメッセージはスキップ
        'tool' => null,   // ツール呼び出しはスキップ
        _ => null,
      };

      if (role == null) {
        return null;
      }

      // content.parts からテキストを抽出
      final contentType = content['content_type'] as String?;
      String? text;

      if (contentType == 'text') {
        final parts = content['parts'] as List?;
        if (parts != null && parts.isNotEmpty) {
          // parts を結合
          text = parts
              .whereType<String>()
              .where((s) => s.isNotEmpty)
              .join('\n');
        }
      } else if (contentType == 'tether_quote') {
        // ファイル参照（添付ファイルの引用）- テキストとして扱う
        text = content['text'] as String? ?? '';
      }

      if (text == null || text.trim().isEmpty) {
        return null;
      }

      // タイムスタンプをパース
      DateTime? timestamp;
      if (createTime != null && createTime is num) {
        timestamp = DateTime.fromMillisecondsSinceEpoch(
          (createTime * 1000).toInt(),
        );
      }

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
    return 'chatgpt_${DateTime.now().millisecondsSinceEpoch}_${_randomString(8)}';
  }

  static String _randomString(int length) {
    const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
    final random = DateTime.now().millisecondsSinceEpoch;
    // シンプルな擬似乱数（Isolate内でも動作）
    return List.generate(
      length,
      (i) => chars[(random ~/ (i + 1) + i * 17) % chars.length],
    ).join();
  }

  /// リソースを解放
  void dispose() {
    _progressController.close();
  }
}

/// インポート状態
enum ChatGPTImportState {
  idle,
  reading,
  parsing,
  importing,
  completed,
  error,
}

/// インポート進捗
class ChatGPTImportProgress {
  final ChatGPTImportState state;
  final int totalConversations;
  final int processedConversations;
  final int importedMemos;
  final int skippedMemos;
  final String? error;
  final DateTime? startedAt;
  final DateTime? completedAt;

  const ChatGPTImportProgress({
    this.state = ChatGPTImportState.idle,
    this.totalConversations = 0,
    this.processedConversations = 0,
    this.importedMemos = 0,
    this.skippedMemos = 0,
    this.error,
    this.startedAt,
    this.completedAt,
  });

  ChatGPTImportProgress copyWith({
    ChatGPTImportState? state,
    int? totalConversations,
    int? processedConversations,
    int? importedMemos,
    int? skippedMemos,
    String? error,
    DateTime? startedAt,
    DateTime? completedAt,
  }) {
    return ChatGPTImportProgress(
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
      state == ChatGPTImportState.reading ||
      state == ChatGPTImportState.parsing ||
      state == ChatGPTImportState.importing;
}

/// インポート結果
class ChatGPTImportResult {
  final bool success;
  final List<AIMemo> newMemos;
  final List<AIMemo> updatedMemos;
  final int skippedCount;
  final String? error;

  const ChatGPTImportResult({
    required this.success,
    this.newMemos = const [],
    this.updatedMemos = const [],
    this.skippedCount = 0,
    this.error,
  });

  /// 全メモ（新規 + 更新）
  List<AIMemo> get memos => [...newMemos, ...updatedMemos];

  factory ChatGPTImportResult.success({
    List<AIMemo> newMemos = const [],
    List<AIMemo> updatedMemos = const [],
    int skippedCount = 0,
  }) =>
      ChatGPTImportResult(
        success: true,
        newMemos: newMemos,
        updatedMemos: updatedMemos,
        skippedCount: skippedCount,
      );

  factory ChatGPTImportResult.failure(String error) => ChatGPTImportResult(
        success: false,
        error: error,
      );
}
