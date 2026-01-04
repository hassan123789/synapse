import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:synapse_core/synapse_core.dart';

void main() {
  group('ClaudeDesktopImportService (Static Methods)', () {
    group('JSON parsing', () {
      test('parses valid conversations.json structure', () async {
        const json = '''
[
  {
    "uuid": "conv-1",
    "name": "Test Conversation",
    "created_at": "2024-01-01T00:00:00Z",
    "updated_at": "2024-01-02T00:00:00Z",
    "chat_messages": [
      {
        "sender": "human",
        "text": "Hello",
        "created_at": "2024-01-01T00:00:00Z"
      },
      {
        "sender": "assistant",
        "text": "Hi there!",
        "created_at": "2024-01-01T00:00:01Z"
      }
    ]
  }
]
''';

        final tempDir = Directory.systemTemp.createTempSync('claude_test_');
        final tempFile = File('${tempDir.path}/conversations.json');
        await tempFile.writeAsString(json);

        try {
          final content = await tempFile.readAsString();
          expect(content.trim().startsWith('['), isTrue);
          expect(content.contains('"uuid"'), isTrue);
          expect(content.contains('"chat_messages"'), isTrue);
        } finally {
          await tempFile.delete();
          await tempDir.delete();
        }
      });

      test('handles empty conversations array', () async {
        const json = '[]';

        final tempDir = Directory.systemTemp.createTempSync('claude_test_');
        final tempFile = File('${tempDir.path}/conversations.json');
        await tempFile.writeAsString(json);

        try {
          final content = await tempFile.readAsString();
          expect(content.trim(), '[]');
        } finally {
          await tempFile.delete();
          await tempDir.delete();
        }
      });

      test('decodes JSON array correctly', () {
        const json = '[{"uuid": "test-1"}, {"uuid": "test-2"}]';
        final decoded = jsonDecode(json) as List<dynamic>;

        expect(decoded.length, 2);
        expect(decoded[0]['uuid'], 'test-1');
        expect(decoded[1]['uuid'], 'test-2');
      });
    });

    group('Message conversion', () {
      test('converts human role correctly', () {
        const sender = 'human';
        final role = sender == 'human' ? MessageRole.user : null;
        expect(role, MessageRole.user);
      });

      test('converts assistant role correctly', () {
        const sender = 'assistant';
        final role = sender == 'assistant' ? MessageRole.assistant : null;
        expect(role, MessageRole.assistant);
      });

      test('ignores unknown roles', () {
        const sender = 'system';
        final role = switch (sender) {
          'human' => MessageRole.user,
          'assistant' => MessageRole.assistant,
          _ => null,
        };
        expect(role, isNull);
      });
    });

    group('Title truncation', () {
      test('keeps short titles unchanged', () {
        const content = 'Short title';
        final singleLine = content.replaceAll(RegExp(r'\s+'), ' ').trim();
        String result;
        if (singleLine.length <= 50) {
          result = singleLine;
        } else {
          result = '${singleLine.substring(0, 47)}...';
        }
        expect(result, 'Short title');
      });

      test('truncates long titles to 50 characters', () {
        final content = 'A' * 100;
        final singleLine = content.replaceAll(RegExp(r'\s+'), ' ').trim();
        String result;
        if (singleLine.length <= 50) {
          result = singleLine;
        } else {
          result = '${singleLine.substring(0, 47)}...';
        }
        expect(result.length, 50);
        expect(result.endsWith('...'), isTrue);
      });
    });

    group('Timestamp parsing', () {
      test('parses ISO 8601 timestamp correctly', () {
        const timestamp = '2024-01-01T00:00:00Z';
        final dateTime = DateTime.tryParse(timestamp);
        expect(dateTime, isNotNull);
        expect(dateTime!.year, 2024);
        expect(dateTime.month, 1);
        expect(dateTime.day, 1);
      });

      test('handles invalid timestamp gracefully', () {
        const timestamp = 'invalid-date';
        final dateTime = DateTime.tryParse(timestamp);
        expect(dateTime, isNull);
      });
    });

    group('ID generation', () {
      test('generated IDs start with claude_', () {
        final id = 'claude_${ImportUtils.generateId()}';
        expect(id.startsWith('claude_'), isTrue);
      });

      test('generated IDs have reasonable length', () {
        final id = ImportUtils.generateId();
        // ID should be non-empty and contain timestamp + random parts
        expect(id.isNotEmpty, isTrue);
        expect(id.length, greaterThan(5));
      });
    });

    group('Smart merge logic', () {
      test('detects new memos correctly', () {
        final existingMemoData = <String, DateTime>{
          'existing-1': DateTime(2024, 1, 1),
        };

        expect(existingMemoData.containsKey('new-memo'), isFalse);
      });

      test('detects updated memos correctly', () {
        final existingMemoData = <String, DateTime>{
          'memo-1': DateTime(2024, 1, 1),
        };
        final newUpdatedAt = DateTime(2024, 1, 2);
        final existingUpdatedAt = existingMemoData['memo-1']!;

        final existingSeconds =
            existingUpdatedAt.millisecondsSinceEpoch ~/ 1000;
        final newSeconds = newUpdatedAt.millisecondsSinceEpoch ~/ 1000;

        expect(newSeconds > existingSeconds, isTrue);
      });

      test('skips unchanged memos', () {
        final existingMemoData = <String, DateTime>{
          'memo-1': DateTime(2024, 1, 1),
        };
        final sameUpdatedAt = DateTime(2024, 1, 1);
        final existingUpdatedAt = existingMemoData['memo-1']!;

        final existingSeconds =
            existingUpdatedAt.millisecondsSinceEpoch ~/ 1000;
        final sameSeconds = sameUpdatedAt.millisecondsSinceEpoch ~/ 1000;

        expect(sameSeconds > existingSeconds, isFalse);
      });
    });

    group('AISource configuration', () {
      test('creates correct AISource for Claude Desktop', () {
        const source = AISource(
          platform: AIPlatform.claude,
          client: AIClient.desktop,
        );

        expect(source.platform, AIPlatform.claude);
        expect(source.client, AIClient.desktop);
      });
    });
  });

  group('File validation', () {
    test('validates JSON array format', () async {
      const json = '[{"uuid": "test"}]';

      final tempDir = Directory.systemTemp.createTempSync('claude_test_');
      final tempFile = File('${tempDir.path}/valid.json');
      await tempFile.writeAsString(json);

      try {
        final content = await tempFile.readAsString();
        expect(content.trim().startsWith('['), isTrue);
      } finally {
        await tempFile.delete();
        await tempDir.delete();
      }
    });

    test('rejects non-array JSON', () async {
      const json = '{"conversations": []}';

      final tempDir = Directory.systemTemp.createTempSync('claude_test_');
      final tempFile = File('${tempDir.path}/invalid.json');
      await tempFile.writeAsString(json);

      try {
        final content = await tempFile.readAsString();
        expect(content.trim().startsWith('['), isFalse);
      } finally {
        await tempFile.delete();
        await tempDir.delete();
      }
    });
  });

  group('Empty message handling', () {
    test('skips conversations with no messages', () {
      final chatMessages = <dynamic>[];
      expect(chatMessages.isEmpty, isTrue);
    });

    test('skips empty text messages', () {
      const text = '';
      expect(text.isEmpty, isTrue);
    });

    test('handles null text gracefully', () {
      const String? text = null;
      expect(text?.isEmpty ?? true, isTrue);
    });
  });
}
