import 'dart:convert';

import 'package:synapse_core/synapse_core.dart';
import 'package:test/test.dart';

void main() {
  group('ClaudeParser', () {
    late ClaudeParser parser;

    setUp(() {
      parser = ClaudeParser();
    });

    group('parse', () {
      test('parses valid conversations.json', () {
        final content = jsonEncode([
          <String, Object?>{
            'uuid': 'conv-123',
            'name': 'Test Conversation',
            'created_at': '2024-01-01T10:00:00Z',
            'updated_at': '2024-01-01T11:00:00Z',
            'model': 'claude-3-opus',
            'chat_messages': <Map<String, Object?>>[
              <String, Object?>{
                'sender': 'human',
                'text': 'Hello Claude!',
                'created_at': '2024-01-01T10:00:00Z',
              },
              <String, Object?>{
                'sender': 'assistant',
                'text': 'Hello! How can I help?',
                'created_at': '2024-01-01T10:01:00Z',
              },
            ],
          },
        ]);

        final result = parser.parse(content);

        expect(result.success, isTrue);
        expect(result.memos, hasLength(1));
        expect(result.memos.first.id, 'conv-123');
        expect(result.memos.first.title, 'Test Conversation');
        expect(result.memos.first.source.platform, AIPlatform.claude);
        expect(result.memos.first.source.model, 'claude-3-opus');
        expect(result.memos.first.messages, hasLength(2));
      });

      test('extracts title from first user message when name is empty', () {
        final content = jsonEncode([
          <String, Object?>{
            'uuid': 'conv-456',
            'name': '',
            'chat_messages': <Map<String, Object?>>[
              <String, Object?>{'sender': 'human', 'text': 'What is Flutter?'},
              <String, Object?>{
                'sender': 'assistant',
                'text': 'Flutter is a UI toolkit...',
              },
            ],
          },
        ]);

        final result = parser.parse(content);

        expect(result.success, isTrue);
        expect(result.memos.first.title, 'What is Flutter?');
      });

      test('extracts title when name is Untitled', () {
        final content = jsonEncode([
          <String, Object?>{
            'uuid': 'conv-789',
            'name': 'Untitled',
            'chat_messages': <Map<String, Object?>>[
              <String, Object?>{'sender': 'human', 'text': 'Explain recursion'},
              <String, Object?>{
                'sender': 'assistant',
                'text': 'Recursion is...',
              },
            ],
          },
        ]);

        final result = parser.parse(content);

        expect(result.success, isTrue);
        expect(result.memos.first.title, 'Explain recursion');
      });

      test('truncates long titles with ellipsis', () {
        final longMessage = 'A' * 100;
        final content = jsonEncode([
          <String, Object?>{
            'uuid': 'conv-long',
            'name': '',
            'chat_messages': <Map<String, Object?>>[
              <String, Object?>{'sender': 'human', 'text': longMessage},
              <String, Object?>{'sender': 'assistant', 'text': 'Response'},
            ],
          },
        ]);

        final result = parser.parse(content);

        expect(result.success, isTrue);
        expect(result.memos.first.title.length, lessThanOrEqualTo(50));
        expect(result.memos.first.title, endsWith('...'));
      });

      test('parses multiple conversations', () {
        final content = jsonEncode([
          <String, Object?>{
            'uuid': 'conv-1',
            'name': 'First',
            'chat_messages': <Map<String, Object?>>[
              <String, Object?>{'sender': 'human', 'text': 'Hi'},
              <String, Object?>{'sender': 'assistant', 'text': 'Hello'},
            ],
          },
          <String, Object?>{
            'uuid': 'conv-2',
            'name': 'Second',
            'chat_messages': <Map<String, Object?>>[
              <String, Object?>{'sender': 'human', 'text': 'Bye'},
              <String, Object?>{'sender': 'assistant', 'text': 'Goodbye'},
            ],
          },
        ]);

        final result = parser.parse(content);

        expect(result.success, isTrue);
        expect(result.memos, hasLength(2));
        expect(result.newMemos, hasLength(2));
      });

      test('skips conversations without uuid', () {
        final content = jsonEncode([
          <String, Object?>{
            'name': 'No UUID',
            'chat_messages': <Map<String, Object?>>[
              <String, Object?>{'sender': 'human', 'text': 'Hi'},
              <String, Object?>{'sender': 'assistant', 'text': 'Hello'},
            ],
          },
        ]);

        final result = parser.parse(content);

        expect(result.success, isTrue);
        expect(result.memos, isEmpty);
      });

      test('skips conversations without messages', () {
        final content = jsonEncode([
          <String, Object?>{
            'uuid': 'conv-empty',
            'name': 'Empty',
            'chat_messages': <Map<String, Object?>>[],
          },
        ]);

        final result = parser.parse(content);

        expect(result.success, isTrue);
        expect(result.memos, isEmpty);
      });

      test('skips system messages', () {
        final content = jsonEncode([
          <String, Object?>{
            'uuid': 'conv-system',
            'name': 'With System',
            'chat_messages': <Map<String, Object?>>[
              <String, Object?>{'sender': 'system', 'text': 'System prompt'},
              <String, Object?>{'sender': 'human', 'text': 'User message'},
              <String, Object?>{'sender': 'assistant', 'text': 'Response'},
            ],
          },
        ]);

        final result = parser.parse(content);

        expect(result.success, isTrue);
        expect(result.memos.first.messages, hasLength(2));
      });

      test('returns failure for invalid JSON', () {
        const content = 'not valid json';

        final result = parser.parse(content);

        expect(result.success, isFalse);
        expect(result.error, contains('Parse error'));
      });

      test('returns failure for non-array JSON', () {
        final content = jsonEncode(<String, Object?>{'key': 'value'});

        final result = parser.parse(content);

        expect(result.success, isFalse);
        expect(result.error, contains('Invalid format'));
      });

      test('includes project_uuid as workspacePath', () {
        final content = jsonEncode([
          <String, Object?>{
            'uuid': 'conv-project',
            'name': 'Project Conv',
            'project_uuid': 'project-123',
            'chat_messages': <Map<String, Object?>>[
              <String, Object?>{'sender': 'human', 'text': 'Hi'},
              <String, Object?>{'sender': 'assistant', 'text': 'Hello'},
            ],
          },
        ]);

        final result = parser.parse(content);

        expect(result.success, isTrue);
        expect(result.memos.first.source.workspacePath, 'project-123');
      });

      test('includes model in assistant messages', () {
        final content = jsonEncode([
          <String, Object?>{
            'uuid': 'conv-model',
            'name': 'Model Test',
            'model': 'claude-3-sonnet',
            'chat_messages': <Map<String, Object?>>[
              <String, Object?>{'sender': 'human', 'text': 'Hi'},
              <String, Object?>{'sender': 'assistant', 'text': 'Hello'},
            ],
          },
        ]);

        final result = parser.parse(content);

        expect(result.success, isTrue);
        final assistantMsg = result.memos.first.messages.firstWhere(
          (m) => m.role == MessageRole.assistant,
        );
        expect(assistantMsg.model, 'claude-3-sonnet');
      });

      test('handles messages with empty text', () {
        final content = jsonEncode([
          <String, Object?>{
            'uuid': 'conv-empty-text',
            'name': 'Empty Text',
            'chat_messages': <Map<String, Object?>>[
              <String, Object?>{'sender': 'human', 'text': ''},
              <String, Object?>{'sender': 'human', 'text': 'Valid message'},
              <String, Object?>{'sender': 'assistant', 'text': 'Response'},
            ],
          },
        ]);

        final result = parser.parse(content);

        expect(result.success, isTrue);
        // Empty text messages should be skipped
        expect(result.memos.first.messages, hasLength(2));
      });

      test('handles null text in messages', () {
        final content = jsonEncode([
          <String, Object?>{
            'uuid': 'conv-null-text',
            'name': 'Null Text',
            'chat_messages': <Map<String, Object?>>[
              <String, Object?>{'sender': 'human', 'text': null},
              <String, Object?>{'sender': 'human', 'text': 'Valid'},
              <String, Object?>{'sender': 'assistant', 'text': 'Response'},
            ],
          },
        ]);

        final result = parser.parse(content);

        expect(result.success, isTrue);
        expect(result.memos.first.messages, hasLength(2));
      });
    });

    group('smart merge', () {
      test('skips existing unchanged memos', () {
        final content = jsonEncode([
          <String, Object?>{
            'uuid': 'existing-1',
            'name': 'Existing',
            'updated_at': '2024-01-01T10:00:00Z',
            'chat_messages': <Map<String, Object?>>[
              <String, Object?>{'sender': 'human', 'text': 'Hi'},
              <String, Object?>{'sender': 'assistant', 'text': 'Hello'},
            ],
          },
        ]);

        final result = parser.parse(
          content,
          existingIds: {'existing-1'},
          existingUpdatedAts: <String, DateTime>{
            'existing-1': DateTime.parse('2024-01-01T10:00:00Z'),
          },
        );

        expect(result.success, isTrue);
        expect(result.memos, isEmpty);
        expect(result.skippedCount, 1);
      });

      test('includes updated memos', () {
        final content = jsonEncode([
          <String, Object?>{
            'uuid': 'existing-2',
            'name': 'Updated',
            'updated_at': '2024-01-02T10:00:00Z',
            'chat_messages': <Map<String, Object?>>[
              <String, Object?>{'sender': 'human', 'text': 'Hi'},
              <String, Object?>{'sender': 'assistant', 'text': 'Hello'},
            ],
          },
        ]);

        final result = parser.parse(
          content,
          existingIds: {'existing-2'},
          existingUpdatedAts: <String, DateTime>{
            'existing-2': DateTime.parse('2024-01-01T10:00:00Z'),
          },
        );

        expect(result.success, isTrue);
        expect(result.memos, hasLength(1));
        expect(result.updatedMemos, hasLength(1));
        expect(result.newMemos, isEmpty);
      });

      test('includes new memos', () {
        final content = jsonEncode([
          <String, Object?>{
            'uuid': 'new-memo',
            'name': 'New',
            'chat_messages': <Map<String, Object?>>[
              <String, Object?>{'sender': 'human', 'text': 'Hi'},
              <String, Object?>{'sender': 'assistant', 'text': 'Hello'},
            ],
          },
        ]);

        final result = parser.parse(
          content,
          existingIds: {'other-id'},
        );

        expect(result.success, isTrue);
        expect(result.memos, hasLength(1));
        expect(result.newMemos, hasLength(1));
      });

      test('skips when existingIds provided but no updatedAts', () {
        final content = jsonEncode([
          <String, Object?>{
            'uuid': 'existing-no-dates',
            'name': 'Existing',
            'chat_messages': <Map<String, Object?>>[
              <String, Object?>{'sender': 'human', 'text': 'Hi'},
              <String, Object?>{'sender': 'assistant', 'text': 'Hello'},
            ],
          },
        ]);

        final result = parser.parse(
          content,
          existingIds: {'existing-no-dates'},
        );

        expect(result.success, isTrue);
        expect(result.memos, isEmpty);
        expect(result.skippedCount, 1);
      });
    });

    group('edge cases', () {
      test('handles invalid date strings gracefully', () {
        final content = jsonEncode([
          <String, Object?>{
            'uuid': 'conv-bad-date',
            'name': 'Bad Date',
            'created_at': 'not-a-date',
            'updated_at': 'also-not-a-date',
            'chat_messages': <Map<String, Object?>>[
              <String, Object?>{'sender': 'human', 'text': 'Hi'},
              <String, Object?>{'sender': 'assistant', 'text': 'Hello'},
            ],
          },
        ]);

        final result = parser.parse(content);

        expect(result.success, isTrue);
        expect(result.memos, hasLength(1));
      });

      test('returns duration in result', () {
        final content = jsonEncode([
          <String, Object?>{
            'uuid': 'conv-duration',
            'name': 'Duration Test',
            'chat_messages': <Map<String, Object?>>[
              <String, Object?>{'sender': 'human', 'text': 'Hi'},
              <String, Object?>{'sender': 'assistant', 'text': 'Hello'},
            ],
          },
        ]);

        final result = parser.parse(content);

        expect(result.success, isTrue);
        expect(result.duration, isNotNull);
      });

      test('handles message timestamps', () {
        final content = jsonEncode([
          <String, Object?>{
            'uuid': 'conv-msg-time',
            'name': 'Message Timestamps',
            'chat_messages': <Map<String, Object?>>[
              <String, Object?>{
                'sender': 'human',
                'text': 'Hi',
                'created_at': '2024-01-01T10:00:00Z',
              },
              <String, Object?>{
                'sender': 'assistant',
                'text': 'Hello',
                'created_at': '2024-01-01T10:01:00Z',
              },
            ],
          },
        ]);

        final result = parser.parse(content);

        expect(result.success, isTrue);
        final firstMessage = result.memos.first.messages.first;
        expect(firstMessage.timestamp, isNotNull);
        expect(
          firstMessage.timestamp,
          DateTime.parse('2024-01-01T10:00:00Z'),
        );
      });

      test('handles missing message timestamps', () {
        final content = jsonEncode([
          <String, Object?>{
            'uuid': 'conv-no-msg-time',
            'name': 'No Message Timestamps',
            'chat_messages': <Map<String, Object?>>[
              <String, Object?>{'sender': 'human', 'text': 'Hi'},
              <String, Object?>{'sender': 'assistant', 'text': 'Hello'},
            ],
          },
        ]);

        final result = parser.parse(content);

        expect(result.success, isTrue);
        expect(result.memos.first.messages.first.timestamp, isNull);
      });

      test('handles non-map chat_messages entries', () {
        final content = jsonEncode([
          <String, Object?>{
            'uuid': 'conv-bad-msgs',
            'name': 'Bad Messages',
            'chat_messages': <Object?>[
              'not a map',
              123,
              <String, Object?>{'sender': 'human', 'text': 'Valid'},
              <String, Object?>{'sender': 'assistant', 'text': 'Response'},
            ],
          },
        ]);

        final result = parser.parse(content);

        expect(result.success, isTrue);
        expect(result.memos.first.messages, hasLength(2));
      });
    });
  });

  group('parseClaudeInIsolate', () {
    test('parses valid content', () {
      final content = jsonEncode([
        <String, Object?>{
          'uuid': 'isolate-test',
          'name': 'Isolate Test',
          'chat_messages': <Map<String, Object?>>[
            <String, Object?>{'sender': 'human', 'text': 'Hi'},
            <String, Object?>{'sender': 'assistant', 'text': 'Hello'},
          ],
        },
      ]);

      final result = parseClaudeInIsolate(content);

      expect(result.success, isTrue);
      expect(result.memos, hasLength(1));
    });

    test('returns failure for invalid JSON', () {
      const content = 'invalid';

      final result = parseClaudeInIsolate(content);

      expect(result.success, isFalse);
    });

    test('returns failure for non-array', () {
      final content = jsonEncode(<String, Object?>{'key': 'value'});

      final result = parseClaudeInIsolate(content);

      expect(result.success, isFalse);
      expect(result.error, 'Invalid format');
    });

    test('extracts title for Untitled conversations', () {
      final content = jsonEncode([
        <String, Object?>{
          'uuid': 'isolate-untitled',
          'name': 'Untitled',
          'chat_messages': <Map<String, Object?>>[
            <String, Object?>{'sender': 'human', 'text': 'What is Dart?'},
            <String, Object?>{'sender': 'assistant', 'text': 'Dart is...'},
          ],
        },
      ]);

      final result = parseClaudeInIsolate(content);

      expect(result.success, isTrue);
      expect(result.memos.first.title, 'What is Dart?');
    });

    test('truncates long titles', () {
      final longText = 'A' * 100;
      final content = jsonEncode([
        <String, Object?>{
          'uuid': 'isolate-long',
          'name': '',
          'chat_messages': <Map<String, Object?>>[
            <String, Object?>{'sender': 'human', 'text': longText},
            <String, Object?>{'sender': 'assistant', 'text': 'Response'},
          ],
        },
      ]);

      final result = parseClaudeInIsolate(content);

      expect(result.success, isTrue);
      expect(result.memos.first.title.length, lessThanOrEqualTo(50));
    });
  });
}
