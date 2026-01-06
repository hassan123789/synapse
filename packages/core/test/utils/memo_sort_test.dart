import 'package:flutter_test/flutter_test.dart';
import 'package:synapse_core/synapse_core.dart';

void main() {
  group('MemoSortOption', () {
    test('should have correct labels', () {
      expect(MemoSortOption.updatedDesc.label, t.sort.updatedDesc);
      expect(MemoSortOption.updatedAsc.label, t.sort.updatedAsc);
      expect(MemoSortOption.createdDesc.label, t.sort.createdDesc);
      expect(MemoSortOption.createdAsc.label, t.sort.createdAsc);
      expect(MemoSortOption.messageCountDesc.label, t.sort.messageCountDesc);
      expect(MemoSortOption.messageCountAsc.label, t.sort.messageCountAsc);
      expect(MemoSortOption.titleAsc.label, t.sort.titleAsc);
      expect(MemoSortOption.titleDesc.label, t.sort.titleDesc);
    });

    test('should have 8 sort options', () {
      expect(MemoSortOption.values, hasLength(8));
    });
  });

  group('sortMemos', () {
    late List<AIMemo> testMemos;
    late DateTime baseTime;

    setUp(() {
      baseTime = DateTime(2024, 1, 15, 10);

      testMemos = [
        _createMemo(
          id: '1',
          title: 'Beta',
          createdAt: baseTime.subtract(const Duration(days: 2)),
          updatedAt: baseTime.subtract(const Duration(days: 1)),
          messageCount: 5,
        ),
        _createMemo(
          id: '2',
          title: 'Alpha',
          createdAt: baseTime.subtract(const Duration(days: 1)),
          updatedAt: baseTime,
          messageCount: 3,
        ),
        _createMemo(
          id: '3',
          title: 'Gamma',
          createdAt: baseTime,
          updatedAt: baseTime.subtract(const Duration(days: 2)),
          messageCount: 10,
        ),
      ];
    });

    test('should not modify original list', () {
      final original = [...testMemos];
      sortMemos(testMemos, MemoSortOption.titleAsc);

      expect(testMemos[0].id, original[0].id);
      expect(testMemos[1].id, original[1].id);
      expect(testMemos[2].id, original[2].id);
    });

    group('updatedDesc', () {
      test('should sort by updatedAt descending', () {
        final sorted = sortMemos(testMemos, MemoSortOption.updatedDesc);

        expect(sorted[0].id, '2'); // most recently updated
        expect(sorted[1].id, '1');
        expect(sorted[2].id, '3'); // least recently updated
      });
    });

    group('updatedAsc', () {
      test('should sort by updatedAt ascending', () {
        final sorted = sortMemos(testMemos, MemoSortOption.updatedAsc);

        expect(sorted[0].id, '3'); // least recently updated
        expect(sorted[1].id, '1');
        expect(sorted[2].id, '2'); // most recently updated
      });
    });

    group('createdDesc', () {
      test('should sort by createdAt descending', () {
        final sorted = sortMemos(testMemos, MemoSortOption.createdDesc);

        expect(sorted[0].id, '3'); // most recently created
        expect(sorted[1].id, '2');
        expect(sorted[2].id, '1'); // least recently created
      });
    });

    group('createdAsc', () {
      test('should sort by createdAt ascending', () {
        final sorted = sortMemos(testMemos, MemoSortOption.createdAsc);

        expect(sorted[0].id, '1'); // least recently created
        expect(sorted[1].id, '2');
        expect(sorted[2].id, '3'); // most recently created
      });
    });

    group('messageCountDesc', () {
      test('should sort by message count descending', () {
        final sorted = sortMemos(testMemos, MemoSortOption.messageCountDesc);

        expect(sorted[0].id, '3'); // 10 messages
        expect(sorted[1].id, '1'); // 5 messages
        expect(sorted[2].id, '2'); // 3 messages
      });
    });

    group('messageCountAsc', () {
      test('should sort by message count ascending', () {
        final sorted = sortMemos(testMemos, MemoSortOption.messageCountAsc);

        expect(sorted[0].id, '2'); // 3 messages
        expect(sorted[1].id, '1'); // 5 messages
        expect(sorted[2].id, '3'); // 10 messages
      });
    });

    group('titleAsc', () {
      test('should sort by title ascending (A-Z)', () {
        final sorted = sortMemos(testMemos, MemoSortOption.titleAsc);

        expect(sorted[0].title, 'Alpha');
        expect(sorted[1].title, 'Beta');
        expect(sorted[2].title, 'Gamma');
      });

      test('should sort case-insensitively', () {
        final mixedCase = [
          _createMemo(id: '1', title: 'banana'),
          _createMemo(id: '2', title: 'Apple'),
          _createMemo(id: '3', title: 'CHERRY'),
        ];

        final sorted = sortMemos(mixedCase, MemoSortOption.titleAsc);

        expect(sorted[0].title, 'Apple');
        expect(sorted[1].title, 'banana');
        expect(sorted[2].title, 'CHERRY');
      });
    });

    group('titleDesc', () {
      test('should sort by title descending (Z-A)', () {
        final sorted = sortMemos(testMemos, MemoSortOption.titleDesc);

        expect(sorted[0].title, 'Gamma');
        expect(sorted[1].title, 'Beta');
        expect(sorted[2].title, 'Alpha');
      });
    });

    group('edge cases', () {
      test('should handle empty list', () {
        final sorted = sortMemos([], MemoSortOption.updatedDesc);
        expect(sorted, isEmpty);
      });

      test('should handle single item list', () {
        final singleMemo = [testMemos[0]];
        final sorted = sortMemos(singleMemo, MemoSortOption.updatedDesc);

        expect(sorted, hasLength(1));
        expect(sorted[0].id, '1');
      });

      test('should handle list with same dates', () {
        final sameDate = DateTime(2024, 1, 15);
        final sameDateMemos = [
          _createMemo(id: '1', title: 'A', updatedAt: sameDate),
          _createMemo(id: '2', title: 'B', updatedAt: sameDate),
          _createMemo(id: '3', title: 'C', updatedAt: sameDate),
        ];

        final sorted = sortMemos(sameDateMemos, MemoSortOption.updatedDesc);
        expect(sorted, hasLength(3));
      });
    });
  });
}

/// Helper to create test memos with minimal required fields
AIMemo _createMemo({
  required String id,
  required String title,
  DateTime? createdAt,
  DateTime? updatedAt,
  int messageCount = 1,
}) {
  final now = DateTime(2024, 1, 15);
  final messages = List.generate(
    messageCount,
    (i) => Message(
      role: i.isEven ? MessageRole.user : MessageRole.assistant,
      content: 'Message $i',
    ),
  );

  return AIMemo(
    id: id,
    title: title,
    source: const AISource(
      platform: AIPlatform.copilot,
      client: AIClient.vscode,
    ),
    messages: messages,
    createdAt: createdAt ?? now,
    updatedAt: updatedAt ?? now,
    capturedAt: createdAt ?? now,
  );
}
