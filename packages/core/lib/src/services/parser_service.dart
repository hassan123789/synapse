import 'dart:convert';
import 'dart:io';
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
      final model = json['selectedModel'] as String?;

      final requests = json['requests'] as List<dynamic>? ?? [];
      final messages = <Message>[];

      for (final request in requests) {
        final req = request as Map<String, dynamic>;

        // User message
        final messageData = req['message'] as Map<String, dynamic>?;
        final userText = messageData?['text'] as String?;
        if (userText != null && userText.isNotEmpty) {
          messages.add(Message(
            role: MessageRole.user,
            content: userText,
          ));
        }

        // Assistant response
        final responses = req['response'] as List<dynamic>? ?? [];
        for (final resp in responses) {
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

      if (messages.isEmpty) return null;

      final now = DateTime.now();
      final capturedAt = creationDate != null
          ? DateTime.fromMillisecondsSinceEpoch(creationDate)
          : now;

      return AIMemo(
        id: _generateId(),
        title: title,
        source: AISource(
          platform: AIPlatform.copilot,
          client: AIClient.vscode,
          sessionId: sessionId,
          model: model,
        ),
        messages: messages,
        createdAt: now,
        updatedAt: now,
        capturedAt: capturedAt,
      );
    } catch (e) {
      // Log error in production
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
