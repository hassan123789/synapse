import 'dart:convert';
import 'dart:io';
import 'package:path/path.dart' as p;
import '../models/ai_memo.dart';
import '../models/ai_source.dart';
import '../models/message.dart';
import '../utils/logger/logging.dart';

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

  /// Parse a Copilot Chat session file
  Future<AIMemo?> parseCopilotChat(String filePath) async {
    return _logger.measureAsync('parseCopilotChat', () async {
      try {
        final file = File(filePath);
        if (!await file.exists()) {
          _logger.trace('File not found: $filePath');
          return null;
        }

        final content = await file.readAsString();
        final json = jsonDecode(content) as Map<String, dynamic>;

        final sessionId = json['sessionId'] as String?;
        if (sessionId == null) {
          _logger.trace('No sessionId in: $filePath');
          return null;
        }

        final title = json['customTitle'] as String? ?? 'Untitled';
        final creationDate = json['creationDate'] as int?;
        final lastMessageDate = json['lastMessageDate'] as int?;

        // Handle selectedModel as string or object
        final selectedModelField = json['selectedModel'];
        String? model;
        if (selectedModelField is String) {
          model = selectedModelField;
        } else if (selectedModelField is Map<String, dynamic>) {
          // New format: { identifier: "copilot/claude-opus-4.5", metadata: {...} }
          model = selectedModelField['identifier'] as String? ??
              (selectedModelField['metadata'] as Map<String, dynamic>?)?['name'] as String?;
        }

        // Get workspace info
        final workspaceName = await _getWorkspaceName(filePath);

        final requests = json['requests'] as List<dynamic>? ?? [];
        final messages = <Message>[];

        int userMsgCount = 0;
        int assistantMsgCount = 0;

        for (final request in requests) {
          final req = request as Map<String, dynamic>;

          // User message - handle both string and object formats
          final messageField = req['message'];
          String? userText;
          if (messageField is String) {
            userText = messageField;
          } else if (messageField is Map<String, dynamic>) {
            userText = messageField['text'] as String?;
          }

          if (userText != null && userText.isNotEmpty) {
            userMsgCount++;
            final timestamp = req['timestamp'] as int?;
            messages.add(Message(
              role: MessageRole.user,
              content: userText,
              timestamp: timestamp != null
                  ? DateTime.fromMillisecondsSinceEpoch(timestamp)
                  : null,
            ));
          }

          // Assistant response - handle complex response array
          final responseField = req['response'];
          final assistantTexts = <String>[];

          if (responseField is Map<String, dynamic>) {
            // Legacy: Single response object format: {"value": "..."}
            final value = responseField['value'] as String?;
            if (value != null && value.isNotEmpty) {
              assistantTexts.add(value);
            }
          } else if (responseField is List<dynamic>) {
            // Modern: Array of response objects with various kinds
            for (final resp in responseField) {
              if (resp is! Map<String, dynamic>) continue;

              final kind = resp['kind'] as String?;

              // Skip non-text response kinds (tools, thinking, etc.) FIRST
              if (kind != null && (_skipKinds.contains(kind) || kind == 'thinking')) {
                continue;
              }

              // Only try to get value as String for allowed kinds
              final valueField = resp['value'];
              String? value;
              if (valueField is String) {
                value = valueField;
              } else if (valueField is List) {
                // Some kinds have value as array - skip these
                continue;
              }

              // Pure text responses (no kind, just value) or allowed kinds
              if (value != null && value.isNotEmpty) {
                assistantTexts.add(value);
              }
            }
          }

          // Combine all text responses for this request
          if (assistantTexts.isNotEmpty) {
            assistantMsgCount++;
            final combinedContent = assistantTexts.join('\n\n');
            messages.add(Message(
              role: MessageRole.assistant,
              content: combinedContent,
              model: model,
            ));
          }
        }

        _logger.debug('Parsed session', data: {
          'sessionId': sessionId,
          'requests': requests.length,
          'userMsgs': userMsgCount,
          'assistantMsgs': assistantMsgCount,
          'totalMessages': messages.length,
        });

        if (messages.isEmpty) {
          _logger.trace('No messages extracted from: $filePath');
          return null;
        }

        final now = DateTime.now();
        final capturedAt = creationDate != null
            ? DateTime.fromMillisecondsSinceEpoch(creationDate)
            : now;
        final updatedAt = lastMessageDate != null
            ? DateTime.fromMillisecondsSinceEpoch(lastMessageDate)
            : capturedAt;

        // Generate title from first user message if untitled
        final finalTitle = (title == 'Untitled' || title.isEmpty)
            ? extractTitle(messages)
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
          createdAt: capturedAt,  // ファイルの作成日を使用
          updatedAt: updatedAt,
          capturedAt: capturedAt,
        );
      } catch (e, stackTrace) {
        _logger.error('Failed to parse: $filePath', error: e, stackTrace: stackTrace);
        return null;
      }
    });
  }

  /// Get workspace name from workspace.json in parent folder
  Future<String?> _getWorkspaceName(String chatFilePath) async {
    try {
      // chatSessions folder is inside workspace hash folder
      // Path: .../workspaceStorage/<hash>/chatSessions/<session>.json
      final chatDir = p.dirname(chatFilePath); // chatSessions
      final workspaceHashDir = p.dirname(chatDir); // <hash>
      final workspaceJsonPath = p.join(workspaceHashDir, 'workspace.json');

      final wsFile = File(workspaceJsonPath);
      if (!await wsFile.exists()) return null;

      final content = await wsFile.readAsString();
      final json = jsonDecode(content) as Map<String, dynamic>;
      final folderUri = json['folder'] as String?;

      if (folderUri == null) return null;

      // Parse folder URI: file:///c%3A/Users/...
      final decoded = Uri.decodeComponent(folderUri);
      // Extract just the folder name
      return decoded.split('/').last;
    } catch (e) {
      return null;
    }
  }

  /// Generate a unique ID
  String _generateId() {
    final now = DateTime.now();
    final timestamp = now.millisecondsSinceEpoch.toRadixString(36);
    final random = (now.microsecond * 1000 + now.millisecond)
        .toRadixString(36)
        .padLeft(4, '0');
    return '$timestamp$random';
  }

  /// Extract a title from messages if not provided
  String extractTitle(List<Message> messages, {int maxLength = 50}) {
    final userMessage = messages.firstWhere(
      (m) => m.role == MessageRole.user,
      orElse: () => messages.first,
    );

    var title = userMessage.content
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    if (title.length > maxLength) {
      title = '${title.substring(0, maxLength - 3)}...';
    }

    return title.isEmpty ? 'Untitled' : title;
  }
}
