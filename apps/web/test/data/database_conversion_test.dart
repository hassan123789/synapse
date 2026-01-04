// Synapse Web database tests
//
// Note: Full database integration tests require WASM environment.
// These tests focus on data model conversion and serialization.
@TestOn('vm')
library;

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:synapse_core/synapse_core.dart';

void main() {
  group('Web Database Data Conversion', () {
    group('AIMemo serialization', () {
      test('should serialize memo to JSON for database', () {
        final memo = AIMemo(
          id: 'web-memo-1',
          title: 'Web Test Memo',
          source: AISource(
            platform: AIPlatform.chatgpt,
            client: AIClient.browser,
            sessionId: 'web-session-123',
          ),
          messages: [
            Message(role: MessageRole.user, content: 'Hello from web'),
            Message(
              role: MessageRole.assistant,
              content: 'Hello! Web response',
            ),
          ],
          createdAt: DateTime(2024, 1, 15),
          updatedAt: DateTime(2024, 1, 15),
          capturedAt: DateTime(2024, 1, 15),
          tags: ['web', 'test'],
        );

        // Simulate database serialization
        final messagesJson = jsonEncode(
          memo.messages.map((m) => m.toJson()).toList(),
        );
        final tagsJson = jsonEncode(memo.tags);

        expect(messagesJson, contains('Hello from web'));
        expect(messagesJson, contains('Web response'));
        expect(tagsJson, '["web","test"]');
      });

      test('should deserialize memo from database JSON', () {
        final messagesJson = jsonEncode([
          {'role': 'user', 'content': 'Web question'},
          {'role': 'assistant', 'content': 'Web answer'},
        ]);
        final tagsJson = '["imported", "web"]';

        final messages = (jsonDecode(messagesJson) as List)
            .map((m) => Message.fromJson(m as Map<String, dynamic>))
            .toList();
        final tags = (jsonDecode(tagsJson) as List).cast<String>();

        expect(messages, hasLength(2));
        expect(messages[0].role, MessageRole.user);
        expect(messages[1].content, 'Web answer');
        expect(tags, ['imported', 'web']);
      });
    });

    group('Platform and client enums', () {
      test('should handle web platform types', () {
        final webPlatforms = [
          AIPlatform.chatgpt,
          AIPlatform.claude,
          AIPlatform.gemini,
        ];

        for (final platform in webPlatforms) {
          final name = platform.name;
          final restored = AIPlatform.values.firstWhere((p) => p.name == name);
          expect(restored, platform);
        }
      });

      test('should default to browser client', () {
        const clientName = 'browser';
        final client = AIClient.values.firstWhere(
          (c) => c.name == clientName,
          orElse: () => AIClient.browser,
        );
        expect(client, AIClient.browser);
      });
    });

    group('Color and status enums', () {
      test('should serialize all color values', () {
        for (final color in MemoColor.values) {
          final name = color.name;
          final restored = MemoColor.values.firstWhere(
            (c) => c.name == name,
            orElse: () => MemoColor.none,
          );
          expect(restored, color);
        }
      });

      test('should serialize all sync status values', () {
        for (final status in SyncStatus.values) {
          final name = status.name;
          final restored = SyncStatus.values.firstWhere(
            (s) => s.name == name,
            orElse: () => SyncStatus.local,
          );
          expect(restored, status);
        }
      });
    });

    group('Edge cases', () {
      test('should handle empty tags', () {
        final tagsJson = '[]';
        final tags = (jsonDecode(tagsJson) as List).cast<String>();
        expect(tags, isEmpty);
      });

      test('should handle empty messages', () {
        final messagesJson = '[]';
        final messages = (jsonDecode(messagesJson) as List)
            .map((m) => Message.fromJson(m as Map<String, dynamic>))
            .toList();
        expect(messages, isEmpty);
      });

      test('should handle null optional fields', () {
        final source = AISource(
          platform: AIPlatform.chatgpt,
          client: AIClient.browser,
          sessionId: null,
          model: null,
          workspacePath: null,
        );

        expect(source.sessionId, isNull);
        expect(source.model, isNull);
        expect(source.workspacePath, isNull);
      });
    });
  });
}
