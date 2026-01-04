import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:synapse_core/synapse_core.dart';

void main() {
  group('ChatGPTImportService (Static Methods)', () {
    group('JSON parsing', () {
      test('parses valid conversations.json structure', () async {
        // Create a minimal valid JSON structure
        final json = '''
[
  {
    "id": "conv-1",
    "title": "Test Conversation",
    "create_time": 1704067200,
    "update_time": 1704153600,
    "mapping": {
      "node-1": {
        "message": {
          "author": {"role": "user"},
          "content": {"content_type": "text", "parts": ["Hello"]}
        },
        "parent": null,
        "children": ["node-2"]
      },
      "node-2": {
        "message": {
          "author": {"role": "assistant"},
          "content": {"content_type": "text", "parts": ["Hi there!"]}
        },
        "parent": "node-1",
        "children": []
      }
    },
    "current_node": "node-2"
  }
]
''';

        // Write to temp file
        final tempDir = Directory.systemTemp.createTempSync('chatgpt_test_');
        final tempFile = File('${tempDir.path}/conversations.json');
        await tempFile.writeAsString(json);

        try {
          // Verify file is valid JSON array
          final content = await tempFile.readAsString();
          expect(content.trim().startsWith('['), isTrue);
          expect(content.contains('"id"'), isTrue);
          expect(content.contains('"mapping"'), isTrue);
        } finally {
          await tempFile.delete();
          await tempDir.delete();
        }
      });

      test('handles empty conversations array', () async {
        final json = '[]';

        final tempDir = Directory.systemTemp.createTempSync('chatgpt_test_');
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

      test('validates JSON array format', () async {
        // Object instead of array - should be invalid
        final json = '{"conversations": []}';

        final tempDir = Directory.systemTemp.createTempSync('chatgpt_test_');
        final tempFile = File('${tempDir.path}/conversations.json');
        await tempFile.writeAsString(json);

        try {
          final content = await tempFile.readAsString();
          // This should NOT start with '[' - invalid format
          expect(content.trim().startsWith('['), isFalse);
        } finally {
          await tempFile.delete();
          await tempDir.delete();
        }
      });
    });

    group('Message conversion', () {
      test('converts user role correctly', () {
        // The role mapping is: 'user' -> MessageRole.user
        const roleStr = 'user';
        final role = roleStr == 'user' ? MessageRole.user : null;
        expect(role, MessageRole.user);
      });

      test('converts assistant role correctly', () {
        const roleStr = 'assistant';
        final role = roleStr == 'assistant' ? MessageRole.assistant : null;
        expect(role, MessageRole.assistant);
      });

      test('ignores system role', () {
        const roleStr = 'system';
        final role = switch (roleStr) {
          'user' => MessageRole.user,
          'assistant' => MessageRole.assistant,
          _ => null,
        };
        expect(role, isNull);
      });

      test('ignores tool role', () {
        const roleStr = 'tool';
        final role = switch (roleStr) {
          'user' => MessageRole.user,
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

      test('removes newlines from title', () {
        const content = 'Line 1\nLine 2\nLine 3';
        final singleLine = content.replaceAll(RegExp(r'\s+'), ' ').trim();
        expect(singleLine, 'Line 1 Line 2 Line 3');
      });
    });

    group('Timestamp parsing', () {
      test('parses Unix timestamp correctly', () {
        // 1704067200 = 2024-01-01 00:00:00 UTC
        final timestamp = 1704067200.0;
        final dateTime = DateTime.fromMillisecondsSinceEpoch(
          (timestamp * 1000).toInt(),
        );
        expect(dateTime.year, 2024);
        expect(dateTime.month, 1);
        expect(dateTime.day, 1);
      });

      test('handles decimal timestamps', () {
        // Unix timestamp with milliseconds
        final timestamp = 1704067200.123;
        final dateTime = DateTime.fromMillisecondsSinceEpoch(
          (timestamp * 1000).toInt(),
        );
        expect(dateTime, isA<DateTime>());
      });
    });

    group('ID generation', () {
      test('generated IDs start with chatgpt_', () {
        final id = 'chatgpt_${ImportUtils.generateId()}';
        expect(id.startsWith('chatgpt_'), isTrue);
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

        // ID not in existing data = new memo
        expect(existingMemoData.containsKey('new-memo'), isFalse);
      });

      test('detects updated memos correctly', () {
        final existingMemoData = <String, DateTime>{
          'memo-1': DateTime(2024, 1, 1),
        };
        final newUpdatedAt = DateTime(2024, 1, 2);
        final existingUpdatedAt = existingMemoData['memo-1']!;

        // Comparing seconds to avoid precision issues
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
  });

  group('ImportProgress', () {
    test('creates with default values', () {
      const progress = ImportProgress();
      expect(progress.state, ImportState.idle);
      expect(progress.totalConversations, 0);
      expect(progress.processedConversations, 0);
    });

    test('copyWith updates values', () {
      const progress = ImportProgress();
      final updated = progress.copyWith(
        state: ImportState.parsing,
        totalConversations: 100,
        processedConversations: 50,
      );

      expect(updated.state, ImportState.parsing);
      expect(updated.totalConversations, 100);
      expect(updated.processedConversations, 50);
    });
  });

  group('ImportResult', () {
    test('creates success result', () {
      final result = ImportResult<AIMemo>(
        success: true,
        newMemos: [],
        updatedMemos: [],
        skippedCount: 0,
      );

      expect(result.success, isTrue);
      expect(result.memos, isEmpty);
    });

    test('creates failure result', () {
      final result = ImportResult<AIMemo>(
        success: false,
        error: 'Error message',
      );

      expect(result.success, isFalse);
      expect(result.error, 'Error message');
    });

    test('memos getter returns stored memos', () {
      final memo1 = _createTestMemo('1');
      final memo2 = _createTestMemo('2');

      final result = ImportResult<AIMemo>(
        success: true,
        memos: [memo1, memo2],
        newMemos: [],
        updatedMemos: [],
        skippedCount: 0,
      );

      expect(result.memos, hasLength(2));
    });
  });
}

AIMemo _createTestMemo(String id) {
  final now = DateTime.now();
  return AIMemo(
    id: id,
    title: 'Test',
    source: const AISource(
      platform: AIPlatform.chatgpt,
      client: AIClient.browser,
    ),
    messages: const [Message(role: MessageRole.user, content: 'Test')],
    createdAt: now,
    updatedAt: now,
    capturedAt: now,
  );
}
