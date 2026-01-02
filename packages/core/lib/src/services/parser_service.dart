import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'package:path/path.dart' as p;
import 'package:synapse_core/src/models/ai_memo.dart';
import 'package:synapse_core/src/models/ai_source.dart';
import 'package:synapse_core/src/models/message.dart';
import 'package:synapse_core/src/utils/logger/logging.dart';

/// Response kinds to skip when extracting AI text responses
const _skipKinds = <String>{
  'mcpServersStarting',
  'prepareToolInvocation',
  'toolInvocationSerialized',
  'textEditGroup',
  'progressTaskSerialized',
  'codeblockUri',
  'confirmation',
  'inlineReference',
  'undoStop',
};

/// Service to parse AI conversation files into AIMemo objects
class ParserService {
  final Logger _logger = Logger.parser('ParserService');

  /// Parse a Copilot Chat session file (runs heavy JSON parsing in isolate)
  Future<AIMemo?> parseCopilotChat(String filePath) async {
    return _logger.measureAsync('parseCopilotChat', () async {
      try {
        final file = File(filePath);
        if (!await file.exists()) {
          _logger.trace('File not found: $filePath');
          return null;
        }

        final content = await file.readAsString();

        // Run heavy JSON parsing in isolate to avoid UI freeze
        final result = await Isolate.run(
          () => _parseInIsolate(content, filePath),
        );

        if (result == null) {
          _logger.trace('Parse returned null: $filePath');
          return null;
        }

        _logger.debug(
          'Parsed session',
          data: {
            'sessionId': result.source.sessionId,
            'messages': result.messages.length,
          },
        );

        return result;
      } catch (e, stackTrace) {
        _logger.error(
          'Failed to parse: $filePath',
          error: e,
          stackTrace: stackTrace,
        );
        return null;
      }
    });
  }

  /// Extract a title from messages if not provided (public for external use)
  String extractTitle(List<Message> messages, {int maxLength = 50}) {
    return _extractTitleFromMessages(messages, maxLength: maxLength);
  }
}

/// Isolate-safe parsing function (no Logger, no async File I/O)
AIMemo? _parseInIsolate(String content, String filePath) {
  try {
    final json = jsonDecode(content) as Map<String, dynamic>;

    final sessionId = json['sessionId'] as String?;
    if (sessionId == null) return null;

    final title = json['customTitle'] as String? ?? 'Untitled';
    final creationDate = json['creationDate'] as int?;
    final lastMessageDate = json['lastMessageDate'] as int?;

    // Handle selectedModel as string or object
    final selectedModelField = json['selectedModel'];
    String? model;
    if (selectedModelField is String) {
      model = selectedModelField;
    } else if (selectedModelField is Map<String, dynamic>) {
      model =
          selectedModelField['identifier'] as String? ??
          (selectedModelField['metadata'] as Map<String, dynamic>?)?['name']
              as String?;
    }

    // Get workspace name from file path (sync)
    final workspaceName = _extractWorkspaceName(filePath);

    final requests = json['requests'] as List<dynamic>? ?? [];
    final messages = <Message>[];

    for (final request in requests) {
      final req = request as Map<String, dynamic>;

      // User message
      final messageField = req['message'];
      String? userText;
      if (messageField is String) {
        userText = messageField;
      } else if (messageField is Map<String, dynamic>) {
        userText = messageField['text'] as String?;
      }

      if (userText != null && userText.isNotEmpty) {
        final timestamp = req['timestamp'] as int?;
        messages.add(
          Message(
            role: MessageRole.user,
            content: userText,
            timestamp: timestamp != null
                ? DateTime.fromMillisecondsSinceEpoch(timestamp)
                : null,
          ),
        );
      }

      // Assistant response
      final responseField = req['response'];
      final assistantTexts = <String>[];

      if (responseField is Map<String, dynamic>) {
        final value = responseField['value'] as String?;
        if (value != null && value.isNotEmpty) {
          assistantTexts.add(value);
        }
      } else if (responseField is List<dynamic>) {
        for (final resp in responseField) {
          if (resp is! Map<String, dynamic>) continue;

          final kind = resp['kind'] as String?;
          if (kind != null &&
              (_skipKinds.contains(kind) || kind == 'thinking')) {
            continue;
          }

          final valueField = resp['value'];
          String? value;
          if (valueField is String) {
            value = valueField;
          } else if (valueField is List) {
            continue;
          }

          if (value != null && value.isNotEmpty) {
            assistantTexts.add(value);
          }
        }
      }

      if (assistantTexts.isNotEmpty) {
        final combinedContent = assistantTexts.join('\n\n');
        messages.add(
          Message(
            role: MessageRole.assistant,
            content: combinedContent,
            model: model,
          ),
        );
      }
    }

    if (messages.isEmpty) return null;

    final now = DateTime.now();
    final capturedAt = creationDate != null
        ? DateTime.fromMillisecondsSinceEpoch(creationDate)
        : now;
    final updatedAt = lastMessageDate != null
        ? DateTime.fromMillisecondsSinceEpoch(lastMessageDate)
        : capturedAt;

    // Generate title from first user message if untitled
    final finalTitle = (title == 'Untitled' || title.isEmpty)
        ? _extractTitleFromMessages(messages)
        : title;

    return AIMemo(
      id: _generateId(),
      title: finalTitle,
      source: AISource(
        platform: AIPlatform.copilot,
        client: AIClient.vscode,
        sessionId: sessionId,
        model: model,
        workspacePath: workspaceName,
      ),
      messages: messages,
      createdAt: capturedAt,
      updatedAt: updatedAt,
      capturedAt: capturedAt,
    );
  } catch (e) {
    return null;
  }
}

/// Extract workspace name from file path (sync, for isolate)
String? _extractWorkspaceName(String chatFilePath) {
  try {
    // Path: .../workspaceStorage/<hash>/chatSessions/<session>.json
    final chatDir = p.dirname(chatFilePath);
    final workspaceHashDir = p.dirname(chatDir);
    final workspaceJsonPath = p.join(workspaceHashDir, 'workspace.json');

    final wsFile = File(workspaceJsonPath);
    if (!wsFile.existsSync()) return null;

    final content = wsFile.readAsStringSync();
    final json = jsonDecode(content) as Map<String, dynamic>;
    final folderUri = json['folder'] as String?;

    if (folderUri == null) return null;

    final decoded = Uri.decodeComponent(folderUri);
    return decoded.split('/').last;
  } catch (e) {
    return null;
  }
}

/// Generate unique ID (sync, for isolate)
String _generateId() {
  final now = DateTime.now();
  final timestamp = now.millisecondsSinceEpoch.toRadixString(36);
  final random = (now.microsecond * 1000 + now.millisecond)
      .toRadixString(36)
      .padLeft(4, '0');
  return '$timestamp$random';
}

/// Extract title from messages (sync, for isolate)
String _extractTitleFromMessages(List<Message> messages, {int maxLength = 50}) {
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
