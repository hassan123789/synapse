import 'dart:convert';

import 'package:synapse_core/src/models/ai_memo.dart';
import 'package:synapse_core/src/models/ai_source.dart';
import 'package:synapse_core/src/models/message.dart';
import 'package:synapse_core/src/services/import_types.dart';
import 'package:synapse_core/src/utils/logger/logging.dart';

/// Parser for ChatGPT export format (conversations.json)
///
/// Platform-agnostic: takes String content, no dart:io dependencies.
/// Desktop/Web provide the file reading layer.
///
/// ChatGPT export structure:
/// - Array of conversations
/// - Each conversation has 'mapping' with tree structure
/// - Uses 'current_node' to identify the main branch
class ChatGPTParser {
  final Logger _logger = Logger.parser('ChatGPTParser');

  /// Parse ChatGPT conversations.json content
  ///
  /// Returns a list of AIMemos extracted from the export file.
  /// [content] - Raw JSON string from conversations.json
  /// [existingIds] - Optional set of existing memo IDs for smart merge
  /// [existingUpdatedAts] - Optional map of id -> updatedAt for change detection
  ImportResult<AIMemo> parse(
    String content, {
    Set<String>? existingIds,
    Map<String, DateTime>? existingUpdatedAts,
  }) {
    final stopwatch = Stopwatch()..start();

    try {
      _logger.info('Starting ChatGPT import parse');
      final json = jsonDecode(content);

      if (json is! List) {
        return ImportResult.failure(
          'Invalid format: expected array of conversations',
        );
      }

      final conversations = json.cast<Map<String, dynamic>>();
      _logger.debug(
        'Found conversations',
        data: {'count': conversations.length},
      );

      final memos = <AIMemo>[];
      final newMemos = <AIMemo>[];
      final updatedMemos = <AIMemo>[];
      var skipped = 0;

      for (final conv in conversations) {
        final memo = _parseConversation(conv);
        if (memo == null) continue;

        // Smart merge: check if already exists and unchanged
        if (existingIds != null && existingIds.contains(memo.id)) {
          if (existingUpdatedAts != null) {
            final existingDate = existingUpdatedAts[memo.id];
            if (existingDate != null && !memo.updatedAt.isAfter(existingDate)) {
              skipped++;
              continue;
            }
            updatedMemos.add(memo);
          } else {
            skipped++;
            continue;
          }
        } else {
          newMemos.add(memo);
        }

        memos.add(memo);
      }

      stopwatch.stop();
      _logger.info(
        'ChatGPT import completed',
        data: {
          'total': memos.length,
          'new': newMemos.length,
          'updated': updatedMemos.length,
          'skipped': skipped,
          'duration': stopwatch.elapsedMilliseconds,
        },
      );

      return ImportResult(
        success: true,
        memos: memos,
        newMemos: newMemos,
        updatedMemos: updatedMemos,
        skippedCount: skipped,
        duration: stopwatch.elapsed,
      );
    } catch (e, stackTrace) {
      _logger.error(
        'Failed to parse ChatGPT export',
        error: e,
        stackTrace: stackTrace,
      );
      return ImportResult.failure('Parse error: $e');
    }
  }

  /// Parse a single conversation from ChatGPT export
  AIMemo? _parseConversation(Map<String, dynamic> conv) {
    try {
      final id = conv['id'] as String? ?? conv['conversation_id'] as String?;
      if (id == null) return null;

      final title = conv['title'] as String? ?? 'Untitled';
      final createTime = conv['create_time'] as num?;
      final updateTime = conv['update_time'] as num?;
      final currentNode = conv['current_node'] as String?;
      final mapping = conv['mapping'] as Map<String, dynamic>?;

      if (mapping == null || mapping.isEmpty) return null;

      // Detect GPTs/Custom GPT
      final gizmoId = conv['gizmo_id'] as String?;
      final conversationTemplateId =
          conv['conversation_template_id'] as String?;
      final isGPT = gizmoId != null || conversationTemplateId != null;

      // Extract messages by walking the tree from current_node backwards
      final messages = _extractMainBranch(mapping, currentNode);

      if (messages.isEmpty) return null;

      // Parse timestamps (ChatGPT uses Unix timestamps in seconds)
      var parsedCreatedAt = DateTime.now();
      var parsedUpdatedAt = DateTime.now();

      if (createTime != null) {
        parsedCreatedAt = DateTime.fromMillisecondsSinceEpoch(
          (createTime * 1000).toInt(),
        );
      }
      if (updateTime != null) {
        parsedUpdatedAt = DateTime.fromMillisecondsSinceEpoch(
          (updateTime * 1000).toInt(),
        );
      }

      // Generate title if untitled
      final finalTitle = (title.isEmpty || title == 'New chat')
          ? _extractTitle(messages)
          : title;

      // Determine client type
      final client = isGPT ? AIClient.browser : AIClient.browser;

      return AIMemo(
        id: id,
        title: finalTitle,
        source: AISource(
          platform: AIPlatform.chatgpt,
          client: client,
          sessionId: id,
          model: _extractModel(messages),
          workspacePath: gizmoId ?? conversationTemplateId,
        ),
        messages: messages,
        createdAt: parsedCreatedAt,
        updatedAt: parsedUpdatedAt,
        capturedAt: parsedCreatedAt,
      );
    } catch (e) {
      _logger.warning(
        'Failed to parse conversation',
        data: {'error': e.toString()},
      );
      return null;
    }
  }

  /// Extract messages from the main branch of the conversation tree
  ///
  /// ChatGPT uses a tree structure where:
  /// - Each node has 'parent' and 'children' fields
  /// - 'current_node' points to the last message in the active branch
  /// - We walk backwards from current_node to build the main conversation
  List<Message> _extractMainBranch(
    Map<String, dynamic> mapping,
    String? currentNode,
  ) {
    if (currentNode == null) {
      // Fallback: try to find any valid messages
      return _extractAllMessages(mapping);
    }

    final nodeIds = <String>[];
    String? nodeId = currentNode;

    // Walk backwards from current_node to root
    while (nodeId != null && mapping.containsKey(nodeId)) {
      nodeIds.add(nodeId);
      final node = mapping[nodeId] as Map<String, dynamic>?;
      nodeId = node?['parent'] as String?;
    }

    // Reverse to get chronological order
    nodeIds.reversed;
    final messages = <Message>[];

    for (final id in nodeIds.reversed) {
      final node = mapping[id] as Map<String, dynamic>?;
      if (node == null) continue;

      final message = _parseMessage(node);
      if (message != null) {
        messages.add(message);
      }
    }

    return messages;
  }

  /// Fallback: extract all messages from mapping (order may not be perfect)
  List<Message> _extractAllMessages(Map<String, dynamic> mapping) {
    final messages = <Message>[];

    for (final node in mapping.values) {
      if (node is! Map<String, dynamic>) continue;
      final message = _parseMessage(node);
      if (message != null) {
        messages.add(message);
      }
    }

    return messages;
  }

  /// Parse a single message node
  Message? _parseMessage(Map<String, dynamic> node) {
    final message = node['message'] as Map<String, dynamic>?;
    if (message == null) return null;

    final author = message['author'] as Map<String, dynamic>?;
    final role = author?['role'] as String?;
    if (role == null) return null;

    // Skip system and tool messages
    if (role != 'user' && role != 'assistant') return null;

    final content = message['content'] as Map<String, dynamic>?;
    if (content == null) return null;

    final contentType = content['content_type'] as String?;

    // Handle text content
    String? text;
    if (contentType == 'text') {
      final parts = content['parts'] as List<dynamic>?;
      if (parts != null) {
        text = parts.whereType<String>().where((s) => s.isNotEmpty).join('\n');
      }
    } else if (contentType == 'tether_quote') {
      // Web search quotes
      final quote = content['tether_id'] as String? ?? '';
      final domain = content['domain'] as String? ?? '';
      text = '> Source: $domain\n$quote';
    } else if (contentType == 'code') {
      final code = content['text'] as String?;
      text = code;
    }

    if (text == null || text.isEmpty) return null;

    // Parse timestamp
    final createTime = message['create_time'] as num?;
    DateTime? timestamp;
    if (createTime != null) {
      timestamp = DateTime.fromMillisecondsSinceEpoch(
        (createTime * 1000).toInt(),
      );
    }

    // Extract model info
    final metadata = message['metadata'] as Map<String, dynamic>?;
    final modelSlug = metadata?['model_slug'] as String?;

    return Message(
      role: role == 'user' ? MessageRole.user : MessageRole.assistant,
      content: text,
      timestamp: timestamp,
      model: modelSlug,
    );
  }

  /// Extract the model used from messages
  String? _extractModel(List<Message> messages) {
    for (final msg in messages) {
      if (msg.model != null) return msg.model;
    }
    return null;
  }

  /// Extract title from first user message
  String _extractTitle(List<Message> messages, {int maxLength = 50}) {
    final userMessage = messages.firstWhere(
      (m) => m.role == MessageRole.user,
      orElse: () => messages.first,
    );

    var title = userMessage.content.replaceAll(RegExp(r'\s+'), ' ').trim();

    if (title.length > maxLength) {
      title = '${title.substring(0, maxLength - 3)}...';
    }

    return title.isEmpty ? 'Untitled' : title;
  }
}

/// Parse ChatGPT export in isolate (for Desktop with large files)
///
/// This is a top-level function that can be used with Isolate.run()
ImportResult<AIMemo> parseChatGPTInIsolate(String content) {
  return _ChatGPTIsolateParser().parse(content);
}

/// Lightweight parser for isolate use (no Logger)
class _ChatGPTIsolateParser {
  ImportResult<AIMemo> parse(String content) {
    try {
      final json = jsonDecode(content);

      if (json is! List) {
        return ImportResult.failure('Invalid format');
      }

      final conversations = json.cast<Map<String, dynamic>>();
      final memos = <AIMemo>[];

      for (final conv in conversations) {
        final memo = _parseConversation(conv);
        if (memo != null) {
          memos.add(memo);
        }
      }

      return ImportResult(success: true, memos: memos, newMemos: memos);
    } catch (e) {
      return ImportResult.failure('Parse error: $e');
    }
  }

  AIMemo? _parseConversation(Map<String, dynamic> conv) {
    final id = conv['id'] as String? ?? conv['conversation_id'] as String?;
    if (id == null) return null;

    final title = conv['title'] as String? ?? 'Untitled';
    final createTime = conv['create_time'] as num?;
    final updateTime = conv['update_time'] as num?;
    final currentNode = conv['current_node'] as String?;
    final mapping = conv['mapping'] as Map<String, dynamic>?;

    if (mapping == null) return null;

    final gizmoId = conv['gizmo_id'] as String?;

    final messages = _extractMainBranch(mapping, currentNode);
    if (messages.isEmpty) return null;

    var parsedCreatedAt = DateTime.now();
    var parsedUpdatedAt = DateTime.now();

    if (createTime != null) {
      parsedCreatedAt = DateTime.fromMillisecondsSinceEpoch(
        (createTime * 1000).toInt(),
      );
    }
    if (updateTime != null) {
      parsedUpdatedAt = DateTime.fromMillisecondsSinceEpoch(
        (updateTime * 1000).toInt(),
      );
    }

    var finalTitle = title;
    if (title.isEmpty || title == 'New chat') {
      final userMsg = messages.firstWhere(
        (m) => m.role == MessageRole.user,
        orElse: () => messages.first,
      );
      finalTitle = userMsg.content.replaceAll(RegExp(r'\s+'), ' ').trim();
      if (finalTitle.length > 50) {
        finalTitle = '${finalTitle.substring(0, 47)}...';
      }
    }

    return AIMemo(
      id: id,
      title: finalTitle,
      source: AISource(
        platform: AIPlatform.chatgpt,
        client: AIClient.browser,
        sessionId: id,
        workspacePath: gizmoId,
      ),
      messages: messages,
      createdAt: parsedCreatedAt,
      updatedAt: parsedUpdatedAt,
      capturedAt: parsedCreatedAt,
    );
  }

  List<Message> _extractMainBranch(
    Map<String, dynamic> mapping,
    String? currentNode,
  ) {
    if (currentNode == null) return _extractAllMessages(mapping);

    final nodeIds = <String>[];
    String? nodeId = currentNode;

    while (nodeId != null && mapping.containsKey(nodeId)) {
      nodeIds.add(nodeId);
      final node = mapping[nodeId] as Map<String, dynamic>?;
      nodeId = node?['parent'] as String?;
    }

    final messages = <Message>[];
    for (final id in nodeIds.reversed) {
      final node = mapping[id] as Map<String, dynamic>?;
      if (node == null) continue;
      final message = _parseMessage(node);
      if (message != null) messages.add(message);
    }

    return messages;
  }

  List<Message> _extractAllMessages(Map<String, dynamic> mapping) {
    final messages = <Message>[];
    for (final node in mapping.values) {
      if (node is! Map<String, dynamic>) continue;
      final message = _parseMessage(node);
      if (message != null) messages.add(message);
    }
    return messages;
  }

  Message? _parseMessage(Map<String, dynamic> node) {
    final message = node['message'] as Map<String, dynamic>?;
    if (message == null) return null;

    final author = message['author'] as Map<String, dynamic>?;
    final role = author?['role'] as String?;
    if (role == null || (role != 'user' && role != 'assistant')) return null;

    final content = message['content'] as Map<String, dynamic>?;
    if (content == null) return null;

    String? text;
    final contentType = content['content_type'] as String?;
    if (contentType == 'text') {
      final parts = content['parts'] as List<dynamic>?;
      text = parts?.whereType<String>().where((s) => s.isNotEmpty).join('\n');
    }

    if (text == null || text.isEmpty) return null;

    final createTime = message['create_time'] as num?;
    DateTime? timestamp;
    if (createTime != null) {
      timestamp = DateTime.fromMillisecondsSinceEpoch(
        (createTime * 1000).toInt(),
      );
    }

    final metadata = message['metadata'] as Map<String, dynamic>?;
    final modelSlug = metadata?['model_slug'] as String?;

    return Message(
      role: role == 'user' ? MessageRole.user : MessageRole.assistant,
      content: text,
      timestamp: timestamp,
      model: modelSlug,
    );
  }
}
