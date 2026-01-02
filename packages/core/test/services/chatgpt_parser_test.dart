import 'dart:convert';
import 'package:test/test.dart';
import 'package:synapse_core/synapse_core.dart';

void main() {
  group('ChatGPTParser', () {
    late ChatGPTParser parser;

    setUp(() {
      parser = ChatGPTParser();
    });

    group('parse - basic functionality', () {
      test('returns failure for invalid JSON', () {
        final result = parser.parse('not valid json');

        expect(result.success, isFalse);
        expect(result.error, contains('Parse error'));
      });

      test('returns failure when content is not an array', () {
        final result = parser.parse('{"key": "value"}');

        expect(result.success, isFalse);
        expect(result.error, contains('expected array'));
      });

      test('returns empty result for empty array', () {
        final result = parser.parse('[]');

        expect(result.success, isTrue);
        expect(result.memos, isEmpty);
      });

      test('parses basic conversation successfully', () {
        final conversation = _createConversation(
          id: 'conv-1',
          title: 'Test Conversation',
          messages: [
            _createNode(
              id: 'node-1',
              role: 'user',
              content: 'Hello',
              parent: null,
            ),
            _createNode(
              id: 'node-2',
              role: 'assistant',
              content: 'Hi there!',
              parent: 'node-1',
            ),
          ],
        );

        final result = parser.parse(jsonEncode([conversation]));

        expect(result.success, isTrue);
        expect(result.memos.length, 1);
        expect(result.memos.first.id, 'conv-1');
        expect(result.memos.first.title, 'Test Conversation');
        expect(result.memos.first.messages.length, 2);
      });

      test('parses message roles correctly', () {
        final conversation = _createConversation(
          id: 'conv-1',
          messages: [
            _createNode(id: 'n1', role: 'user', content: 'Q', parent: null),
            _createNode(
              id: 'n2',
              role: 'assistant',
              content: 'A',
              parent: 'n1',
            ),
          ],
        );

        final result = parser.parse(jsonEncode([conversation]));

        expect(result.memos.first.messages[0].role, MessageRole.user);
        expect(result.memos.first.messages[1].role, MessageRole.assistant);
      });

      test('sets source platform to chatgpt', () {
        final conversation = _createConversation(
          id: 'conv-1',
          messages: [
            _createNode(id: 'n1', role: 'user', content: 'Q', parent: null),
          ],
        );

        final result = parser.parse(jsonEncode([conversation]));

        expect(result.memos.first.source.platform, AIPlatform.chatgpt);
        expect(result.memos.first.source.client, AIClient.browser);
      });
    });

    group('parse - timestamps', () {
      test('parses create_time correctly', () {
        final createTime =
            DateTime(2024, 1, 15, 10, 30).millisecondsSinceEpoch / 1000;
        final conversation = _createConversation(
          id: 'conv-1',
          createTime: createTime,
          messages: [
            _createNode(id: 'n1', role: 'user', content: 'Q', parent: null),
          ],
        );

        final result = parser.parse(jsonEncode([conversation]));

        expect(result.memos.first.createdAt.year, 2024);
        expect(result.memos.first.createdAt.month, 1);
        expect(result.memos.first.createdAt.day, 15);
      });

      test('parses update_time correctly', () {
        final updateTime =
            DateTime(2024, 2, 20, 15, 0).millisecondsSinceEpoch / 1000;
        final conversation = _createConversation(
          id: 'conv-1',
          updateTime: updateTime,
          messages: [
            _createNode(id: 'n1', role: 'user', content: 'Q', parent: null),
          ],
        );

        final result = parser.parse(jsonEncode([conversation]));

        expect(result.memos.first.updatedAt.year, 2024);
        expect(result.memos.first.updatedAt.month, 2);
        expect(result.memos.first.updatedAt.day, 20);
      });
    });

    group('parse - title extraction', () {
      test('uses conversation title when provided', () {
        final conversation = _createConversation(
          id: 'conv-1',
          title: 'My Custom Title',
          messages: [
            _createNode(
              id: 'n1',
              role: 'user',
              content: 'Some question',
              parent: null,
            ),
          ],
        );

        final result = parser.parse(jsonEncode([conversation]));

        expect(result.memos.first.title, 'My Custom Title');
      });

      test('extracts title from first user message when title is empty', () {
        final conversation = _createConversation(
          id: 'conv-1',
          title: '',
          messages: [
            _createNode(
              id: 'n1',
              role: 'user',
              content: 'What is Dart?',
              parent: null,
            ),
          ],
        );

        final result = parser.parse(jsonEncode([conversation]));

        expect(result.memos.first.title, 'What is Dart?');
      });

      test(
        'extracts title from first user message when title is "New chat"',
        () {
          final conversation = _createConversation(
            id: 'conv-1',
            title: 'New chat',
            messages: [
              _createNode(
                id: 'n1',
                role: 'user',
                content: 'Explain Flutter',
                parent: null,
              ),
            ],
          );

          final result = parser.parse(jsonEncode([conversation]));

          expect(result.memos.first.title, 'Explain Flutter');
        },
      );

      test('truncates long titles', () {
        final conversation = _createConversation(
          id: 'conv-1',
          title: '',
          messages: [
            _createNode(
              id: 'n1',
              role: 'user',
              content: 'A' * 100, // Very long content
              parent: null,
            ),
          ],
        );

        final result = parser.parse(jsonEncode([conversation]));

        expect(
          result.memos.first.title.length,
          lessThanOrEqualTo(53),
        ); // 50 + "..."
      });
    });

    group('parse - tree structure', () {
      test('follows current_node path correctly', () {
        // Create a conversation with branches
        final conversation = {
          'id': 'conv-1',
          'title': 'Test',
          'create_time': 1704067200.0,
          'update_time': 1704067200.0,
          'current_node': 'node-3',
          'mapping': {
            'root': {
              'id': 'root',
              'parent': null,
              'children': ['node-1'],
            },
            'node-1': {
              'id': 'node-1',
              'parent': 'root',
              'children': ['node-2', 'node-alt'],
              'message': {
                'author': {'role': 'user'},
                'content': {
                  'content_type': 'text',
                  'parts': ['Question'],
                },
                'create_time': 1704067200.0,
              },
            },
            'node-2': {
              'id': 'node-2',
              'parent': 'node-1',
              'children': ['node-3'],
              'message': {
                'author': {'role': 'assistant'},
                'content': {
                  'content_type': 'text',
                  'parts': ['Answer 1'],
                },
              },
            },
            'node-alt': {
              'id': 'node-alt',
              'parent': 'node-1',
              'children': [],
              'message': {
                'author': {'role': 'assistant'},
                'content': {
                  'content_type': 'text',
                  'parts': ['Alternative answer'],
                },
              },
            },
            'node-3': {
              'id': 'node-3',
              'parent': 'node-2',
              'children': [],
              'message': {
                'author': {'role': 'user'},
                'content': {
                  'content_type': 'text',
                  'parts': ['Follow up'],
                },
              },
            },
          },
        };

        final result = parser.parse(jsonEncode([conversation]));

        expect(result.memos.first.messages.length, 3);
        expect(result.memos.first.messages[0].content, 'Question');
        expect(result.memos.first.messages[1].content, 'Answer 1');
        expect(result.memos.first.messages[2].content, 'Follow up');
        // Alternative answer should NOT be included
        expect(
          result.memos.first.messages.any(
            (m) => m.content == 'Alternative answer',
          ),
          isFalse,
        );
      });

      test('falls back to extractAllMessages when no current_node', () {
        final conversation = {
          'id': 'conv-1',
          'title': 'Test',
          'create_time': 1704067200.0,
          'mapping': {
            'node-1': {
              'message': {
                'author': {'role': 'user'},
                'content': {
                  'content_type': 'text',
                  'parts': ['Hello'],
                },
              },
            },
          },
        };

        final result = parser.parse(jsonEncode([conversation]));

        expect(result.success, isTrue);
        expect(result.memos.first.messages.length, 1);
      });
    });

    group('parse - message filtering', () {
      test('skips system messages', () {
        final conversation = _createConversation(
          id: 'conv-1',
          messages: [
            _createNode(
              id: 'n1',
              role: 'system',
              content: 'System prompt',
              parent: null,
            ),
            _createNode(
              id: 'n2',
              role: 'user',
              content: 'Question',
              parent: 'n1',
            ),
          ],
        );

        final result = parser.parse(jsonEncode([conversation]));

        expect(result.memos.first.messages.length, 1);
        expect(result.memos.first.messages.first.content, 'Question');
      });

      test('skips tool messages', () {
        final conversation = _createConversation(
          id: 'conv-1',
          messages: [
            _createNode(
              id: 'n1',
              role: 'user',
              content: 'Question',
              parent: null,
            ),
            _createNode(
              id: 'n2',
              role: 'tool',
              content: 'Tool output',
              parent: 'n1',
            ),
            _createNode(
              id: 'n3',
              role: 'assistant',
              content: 'Answer',
              parent: 'n2',
            ),
          ],
        );

        final result = parser.parse(jsonEncode([conversation]));

        expect(result.memos.first.messages.length, 2);
        expect(
          result.memos.first.messages.any((m) => m.content == 'Tool output'),
          isFalse,
        );
      });

      test('skips messages with empty content', () {
        final conversation = _createConversation(
          id: 'conv-1',
          messages: [
            _createNode(id: 'n1', role: 'user', content: '', parent: null),
            _createNode(
              id: 'n2',
              role: 'user',
              content: 'Real question',
              parent: 'n1',
            ),
          ],
        );

        final result = parser.parse(jsonEncode([conversation]));

        expect(result.memos.first.messages.length, 1);
        expect(result.memos.first.messages.first.content, 'Real question');
      });
    });

    group('parse - smart merge', () {
      test('skips existing unchanged memos', () {
        final conversation = _createConversation(
          id: 'conv-1',
          updateTime: 1704067200.0,
          messages: [
            _createNode(id: 'n1', role: 'user', content: 'Q', parent: null),
          ],
        );

        final result = parser.parse(
          jsonEncode([conversation]),
          existingIds: {'conv-1'},
        );

        expect(result.skippedCount, 1);
        expect(result.memos, isEmpty);
      });

      test('includes updated memos when update time is newer', () {
        final oldTime = DateTime(2024, 1, 1);
        final newTime = DateTime(2024, 2, 1).millisecondsSinceEpoch / 1000;

        final conversation = _createConversation(
          id: 'conv-1',
          updateTime: newTime,
          messages: [
            _createNode(id: 'n1', role: 'user', content: 'Q', parent: null),
          ],
        );

        final result = parser.parse(
          jsonEncode([conversation]),
          existingIds: {'conv-1'},
          existingUpdatedAts: {'conv-1': oldTime},
        );

        expect(result.updatedMemos.length, 1);
        expect(result.memos.length, 1);
      });

      test('includes new memos not in existing set', () {
        final conversation = _createConversation(
          id: 'new-conv',
          messages: [
            _createNode(id: 'n1', role: 'user', content: 'Q', parent: null),
          ],
        );

        final result = parser.parse(
          jsonEncode([conversation]),
          existingIds: {'other-conv'},
        );

        expect(result.newMemos.length, 1);
        expect(result.newMemos.first.id, 'new-conv');
      });
    });

    group('parse - model extraction', () {
      test('extracts model from message metadata', () {
        final conversation = {
          'id': 'conv-1',
          'title': 'Test',
          'create_time': 1704067200.0,
          'current_node': 'node-2',
          'mapping': {
            'node-1': {
              'id': 'node-1',
              'parent': null,
              'children': ['node-2'],
              'message': {
                'author': {'role': 'user'},
                'content': {
                  'content_type': 'text',
                  'parts': ['Question'],
                },
              },
            },
            'node-2': {
              'id': 'node-2',
              'parent': 'node-1',
              'children': [],
              'message': {
                'author': {'role': 'assistant'},
                'content': {
                  'content_type': 'text',
                  'parts': ['Answer'],
                },
                'metadata': {'model_slug': 'gpt-4'},
              },
            },
          },
        };

        final result = parser.parse(jsonEncode([conversation]));

        expect(result.memos.first.source.model, 'gpt-4');
      });
    });

    group('parse - GPTs detection', () {
      test('detects custom GPT via gizmo_id', () {
        final conversation = _createConversation(
          id: 'conv-1',
          gizmoId: 'g-abc123',
          messages: [
            _createNode(id: 'n1', role: 'user', content: 'Q', parent: null),
          ],
        );

        final result = parser.parse(jsonEncode([conversation]));

        expect(result.memos.first.source.workspacePath, 'g-abc123');
      });
    });

    group('parse - content types', () {
      test('handles tether_quote content type', () {
        final conversation = {
          'id': 'conv-1',
          'title': 'Test',
          'create_time': 1704067200.0,
          'current_node': 'node-1',
          'mapping': {
            'node-1': {
              'id': 'node-1',
              'parent': null,
              'children': [],
              'message': {
                'author': {'role': 'assistant'},
                'content': {
                  'content_type': 'tether_quote',
                  'tether_id': 'Some quote text',
                  'domain': 'example.com',
                },
              },
            },
          },
        };

        final result = parser.parse(jsonEncode([conversation]));

        expect(
          result.memos.first.messages.first.content,
          contains('example.com'),
        );
      });
    });

    group('parse - error handling', () {
      test('skips conversations without id', () {
        final conversation = {'title': 'No ID', 'mapping': {}};

        final result = parser.parse(jsonEncode([conversation]));

        expect(result.memos, isEmpty);
      });

      test('skips conversations without mapping', () {
        final conversation = {'id': 'conv-1', 'title': 'No mapping'};

        final result = parser.parse(jsonEncode([conversation]));

        expect(result.memos, isEmpty);
      });

      test('skips conversations with empty messages', () {
        final conversation = {
          'id': 'conv-1',
          'title': 'Empty',
          'mapping': {
            'node-1': {'message': null},
          },
        };

        final result = parser.parse(jsonEncode([conversation]));

        expect(result.memos, isEmpty);
      });
    });

    group('ImportResult', () {
      test('calculates duration correctly', () {
        final conversation = _createConversation(
          id: 'conv-1',
          messages: [
            _createNode(id: 'n1', role: 'user', content: 'Q', parent: null),
          ],
        );

        final result = parser.parse(jsonEncode([conversation]));

        expect(result.duration, isNotNull);
        expect(result.duration!.inMilliseconds, greaterThanOrEqualTo(0));
      });
    });
  });

  group('parseChatGPTInIsolate', () {
    test('parses content without Logger', () {
      final conversation = _createConversation(
        id: 'conv-1',
        messages: [
          _createNode(id: 'n1', role: 'user', content: 'Q', parent: null),
        ],
      );

      final result = parseChatGPTInIsolate(jsonEncode([conversation]));

      expect(result.success, isTrue);
      expect(result.memos.length, 1);
    });

    test('returns failure for invalid JSON', () {
      final result = parseChatGPTInIsolate('invalid json');

      expect(result.success, isFalse);
    });
  });
}

/// Helper to create a conversation structure
Map<String, dynamic> _createConversation({
  required String id,
  String title = 'Test Conversation',
  double? createTime,
  double? updateTime,
  String? gizmoId,
  required List<Map<String, dynamic>> messages,
}) {
  final mapping = <String, dynamic>{};
  String? currentNode;

  for (final msg in messages) {
    mapping[msg['id'] as String] = msg;
    currentNode = msg['id'] as String;
  }

  return {
    'id': id,
    'title': title,
    'create_time': createTime ?? DateTime.now().millisecondsSinceEpoch / 1000,
    'update_time': updateTime ?? DateTime.now().millisecondsSinceEpoch / 1000,
    'current_node': currentNode,
    'mapping': mapping,
    if (gizmoId != null) 'gizmo_id': gizmoId,
  };
}

/// Helper to create a message node
Map<String, dynamic> _createNode({
  required String id,
  required String role,
  required String content,
  required String? parent,
  String? modelSlug,
}) {
  return {
    'id': id,
    'parent': parent,
    'children': <String>[],
    'message': {
      'author': {'role': role},
      'content': {
        'content_type': 'text',
        'parts': [content],
      },
      if (modelSlug != null) 'metadata': {'model_slug': modelSlug},
    },
  };
}
