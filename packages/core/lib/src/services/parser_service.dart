import 'dart:convert';
import 'dart:io';
import 'package:path/path.dart' as p;
import '../models/ai_memo.dart';
import '../models/ai_source.dart';
import '../models/message.dart';

/// Service to parse AI conversation files into AIMemo objects
class ParserService {
  /// Parse a Copilot Chat session file
  Future<AIMemo?> parseCopilotChat(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) return null;

      final content = await file.readAsString();
      final json = jsonDecode(content) as Map<String, dynamic>;

      final sessionId = json['sessionId'] as String?;
      if (sessionId == null) return null;

      final title = json['customTitle'] as String? ?? 'Untitled';
      final creationDate = json['creationDate'] as int?;
      final lastMessageDate = json['lastMessageDate'] as int?;
      final model = json['selectedModel'] as String?;

      // Get workspace info
      final workspaceName = await _getWorkspaceName(filePath);

      final requests = json['requests'] as List<dynamic>? ?? [];
      final messages = <Message>[];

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
          final timestamp = req['timestamp'] as int?;
          messages.add(Message(
            role: MessageRole.user,
            content: userText,
            timestamp: timestamp != null
                ? DateTime.fromMillisecondsSinceEpoch(timestamp)
                : null,
          ));
        }

        // Assistant response - handle both object and list formats
        final responseField = req['response'];
        if (responseField is Map<String, dynamic>) {
          // Single response object format: {"value": "..."}
          final value = responseField['value'] as String?;
          if (value != null && value.isNotEmpty) {
            messages.add(Message(
              role: MessageRole.assistant,
              content: value,
              model: model,
            ));
          }
        } else if (responseField is List<dynamic>) {
          // List of responses format
          for (final resp in responseField) {
            final respData = resp as Map<String, dynamic>;
            final value = respData['value'] as String?;
            if (value != null && value.isNotEmpty) {
              messages.add(Message(
                role: MessageRole.assistant,
                content: value,
                model: model,
              ));
            }
          }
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
        createdAt: now,
        updatedAt: updatedAt,
        capturedAt: capturedAt,
      );
    } catch (e) {
      // Log error in production
      return null;
    }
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
