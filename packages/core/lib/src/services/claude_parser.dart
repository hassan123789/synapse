import 'dart:convert';

import 'package:synapse_core/src/models/ai_memo.dart';
import 'package:synapse_core/src/models/ai_source.dart';
import 'package:synapse_core/src/models/message.dart';
import 'package:synapse_core/src/services/import_types.dart';
import 'package:synapse_core/src/utils/logger/logging.dart';

/// Parser for Claude Desktop/Web export format (conversations.json)
///
/// Platform-agnostic: takes String content, no dart:io dependencies.
/// Desktop/Web provide the file reading layer.
class ClaudeParser {
  final Logger _logger = Logger.parser('ClaudeParser');

  /// Parse Claude conversations.json content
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
      _logger.info('Starting Claude import parse');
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
            // Updated: existing but newer
            updatedMemos.add(memo);
          } else {
            skipped++;
            continue;
          }
        } else {
          // New memo
          newMemos.add(memo);
        }

        memos.add(memo);
      }

      stopwatch.stop();
      _logger.info(
        'Claude import completed',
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
        'Failed to parse Claude export',
        error: e,
        stackTrace: stackTrace,
      );
      return ImportResult.failure('Parse error: $e');
    }
  }

  /// Parse a single conversation from Claude export
  AIMemo? _parseConversation(Map<String, dynamic> conv) {
    try {
      // Claude format fields
      final uuid = conv['uuid'] as String?;
      if (uuid == null) return null;

      final name = conv['name'] as String? ?? 'Untitled';
      final createdAt = conv['created_at'] as String?;
      final updatedAt = conv['updated_at'] as String?;
      final model = conv['model'] as String?;
      final projectUuid = conv['project_uuid'] as String?;

      // Parse chat_messages
      final chatMessages = conv['chat_messages'] as List<dynamic>?;
      if (chatMessages == null || chatMessages.isEmpty) return null;

      final messages = <Message>[];

      for (final msg in chatMessages) {
        if (msg is! Map<String, dynamic>) continue;

        final sender = msg['sender'] as String?;
        final text = msg['text'] as String?;
        final msgCreatedAt = msg['created_at'] as String?;

        if (sender == null || text == null || text.isEmpty) continue;

        // Skip system messages
        if (sender != 'human' && sender != 'assistant') continue;

        final role = sender == 'human'
            ? MessageRole.user
            : MessageRole.assistant;

        DateTime? timestamp;
        if (msgCreatedAt != null) {
          timestamp = DateTime.tryParse(msgCreatedAt);
        }

        messages.add(
          Message(
            role: role,
            content: text,
            timestamp: timestamp,
            model: sender == 'assistant' ? model : null,
          ),
        );
      }

      if (messages.isEmpty) return null;

      // Parse dates
      var parsedCreatedAt = DateTime.now();
      var parsedUpdatedAt = DateTime.now();

      if (createdAt != null) {
        parsedCreatedAt = DateTime.tryParse(createdAt) ?? DateTime.now();
      }
      if (updatedAt != null) {
        parsedUpdatedAt = DateTime.tryParse(updatedAt) ?? parsedCreatedAt;
      }

      // Generate title if needed
      final title = (name.isEmpty || name == 'Untitled')
          ? _extractTitle(messages)
          : name;

      return AIMemo(
        id: uuid, // Use Claude's UUID as our ID
        title: title,
        source: AISource(
          platform: AIPlatform.claude,
          client: AIClient.desktop,
          sessionId: uuid,
          model: model,
          workspacePath: projectUuid,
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

/// Parse Claude export in isolate (for Desktop with large files)
///
/// This is a top-level function that can be used with Isolate.run()
ImportResult<AIMemo> parseClaudeInIsolate(String content) {
  // Can't use Logger in isolate, so create parser without logging
  return _ClaudeIsolateParser().parse(content);
}

/// Lightweight parser for isolate use (no Logger)
class _ClaudeIsolateParser {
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
    final uuid = conv['uuid'] as String?;
    if (uuid == null) return null;

    final name = conv['name'] as String? ?? 'Untitled';
    final createdAt = conv['created_at'] as String?;
    final updatedAt = conv['updated_at'] as String?;
    final model = conv['model'] as String?;

    final chatMessages = conv['chat_messages'] as List<dynamic>?;
    if (chatMessages == null || chatMessages.isEmpty) return null;

    final messages = <Message>[];

    for (final msg in chatMessages) {
      if (msg is! Map<String, dynamic>) continue;

      final sender = msg['sender'] as String?;
      final text = msg['text'] as String?;
      final msgCreatedAt = msg['created_at'] as String?;

      if (sender == null || text == null || text.isEmpty) continue;
      if (sender != 'human' && sender != 'assistant') continue;

      final role = sender == 'human' ? MessageRole.user : MessageRole.assistant;

      DateTime? timestamp;
      if (msgCreatedAt != null) {
        timestamp = DateTime.tryParse(msgCreatedAt);
      }

      messages.add(
        Message(
          role: role,
          content: text,
          timestamp: timestamp,
          model: sender == 'assistant' ? model : null,
        ),
      );
    }

    if (messages.isEmpty) return null;

    var parsedCreatedAt = DateTime.now();
    var parsedUpdatedAt = DateTime.now();

    if (createdAt != null) {
      parsedCreatedAt = DateTime.tryParse(createdAt) ?? DateTime.now();
    }
    if (updatedAt != null) {
      parsedUpdatedAt = DateTime.tryParse(updatedAt) ?? parsedCreatedAt;
    }

    var title = name;
    if (name.isEmpty || name == 'Untitled') {
      final userMsg = messages.firstWhere(
        (m) => m.role == MessageRole.user,
        orElse: () => messages.first,
      );
      title = userMsg.content.replaceAll(RegExp(r'\s+'), ' ').trim();
      if (title.length > 50) {
        title = '${title.substring(0, 47)}...';
      }
    }

    return AIMemo(
      id: uuid,
      title: title,
      source: AISource(
        platform: AIPlatform.claude,
        client: AIClient.desktop,
        sessionId: uuid,
        model: model,
      ),
      messages: messages,
      createdAt: parsedCreatedAt,
      updatedAt: parsedUpdatedAt,
      capturedAt: parsedCreatedAt,
    );
  }
}
