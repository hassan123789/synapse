import 'package:flutter_test/flutter_test.dart';
import 'package:synapse_core/synapse_core.dart';

import 'test_database.dart';

void main() {
  late SynapseDatabase db;

  setUp(() {
    db = createTestDatabase();
  });

  tearDown(() async {
    await db.close();
  });

  group('SynapseDatabase', () {
    group('saveMemo and getMemoById', () {
      test('should save and retrieve a memo', () async {
        final memo = _createTestMemo(id: 'test-1', title: 'Test Memo');

        await db.saveMemo(memo);
        final retrieved = await db.getMemoById('test-1');

        expect(retrieved, isNotNull);
        expect(retrieved!.id, 'test-1');
        expect(retrieved.title, 'Test Memo');
      });

      test('should return null for non-existent memo', () async {
        final retrieved = await db.getMemoById('non-existent');
        expect(retrieved, isNull);
      });

      test('should update memo on conflict', () async {
        final original = _createTestMemo(id: 'test-1', title: 'Original');
        await db.saveMemo(original);

        final updated = original.copyWith(title: 'Updated');
        await db.saveMemo(updated);

        final retrieved = await db.getMemoById('test-1');
        expect(retrieved!.title, 'Updated');

        // Should still only have 1 memo
        final count = await db.getMemoCount();
        expect(count, 1);
      });
    });

    group('getAllMemos', () {
      test('should return empty list when no memos', () async {
        final memos = await db.getAllMemos();
        expect(memos, isEmpty);
      });

      test(
        'should return memos ordered by pinned first, then updatedAt',
        () async {
          final now = DateTime.now();
          final memo1 = _createTestMemo(
            id: '1',
            title: 'Not Pinned Old',
            isPinned: false,
            updatedAt: now.subtract(const Duration(hours: 2)),
          );
          final memo2 = _createTestMemo(
            id: '2',
            title: 'Not Pinned New',
            isPinned: false,
            updatedAt: now,
          );
          final memo3 = _createTestMemo(
            id: '3',
            title: 'Pinned',
            isPinned: true,
            updatedAt: now.subtract(const Duration(hours: 1)),
          );

          await db.saveMemo(memo1);
          await db.saveMemo(memo2);
          await db.saveMemo(memo3);

          final memos = await db.getAllMemos();

          expect(memos, hasLength(3));
          expect(memos[0].id, '3'); // Pinned first
          expect(memos[1].id, '2'); // Then by updatedAt desc
          expect(memos[2].id, '1');
        },
      );
    });

    group('saveAllMemos', () {
      test('should save multiple memos in batch', () async {
        final memos = List.generate(
          10,
          (i) => _createTestMemo(id: 'batch-$i', title: 'Memo $i'),
        );

        await db.saveAllMemos(memos);
        final count = await db.getMemoCount();

        expect(count, 10);
      });
    });

    group('deleteMemo', () {
      test('should delete existing memo', () async {
        final memo = _createTestMemo(id: 'to-delete', title: 'Delete Me');
        await db.saveMemo(memo);

        await db.deleteMemo('to-delete');
        final retrieved = await db.getMemoById('to-delete');

        expect(retrieved, isNull);
      });

      test('should not throw when deleting non-existent memo', () async {
        await expectLater(db.deleteMemo('non-existent'), completes);
      });
    });

    group('togglePin', () {
      test('should toggle pin from false to true', () async {
        final memo = _createTestMemo(id: 'pin-test', isPinned: false);
        await db.saveMemo(memo);

        await db.togglePin('pin-test');
        final retrieved = await db.getMemoById('pin-test');

        expect(retrieved!.isPinned, isTrue);
      });

      test('should toggle pin from true to false', () async {
        final memo = _createTestMemo(id: 'unpin-test', isPinned: true);
        await db.saveMemo(memo);

        await db.togglePin('unpin-test');
        final retrieved = await db.getMemoById('unpin-test');

        expect(retrieved!.isPinned, isFalse);
      });

      test('should update updatedAt timestamp', () async {
        final oldTime = DateTime(2020, 1, 1);
        final memo = _createTestMemo(
          id: 'time-test',
          isPinned: false,
          updatedAt: oldTime,
        );
        await db.saveMemo(memo);

        await db.togglePin('time-test');
        final retrieved = await db.getMemoById('time-test');

        expect(retrieved!.updatedAt.isAfter(oldTime), isTrue);
      });
    });

    group('toggleArchive', () {
      test('should toggle archive from false to true', () async {
        final memo = _createTestMemo(id: 'archive-test', isArchived: false);
        await db.saveMemo(memo);

        await db.toggleArchive('archive-test');
        final retrieved = await db.getMemoById('archive-test');

        expect(retrieved!.isArchived, isTrue);
      });

      test('should toggle archive from true to false', () async {
        final memo = _createTestMemo(id: 'unarchive-test', isArchived: true);
        await db.saveMemo(memo);

        await db.toggleArchive('unarchive-test');
        final retrieved = await db.getMemoById('unarchive-test');

        expect(retrieved!.isArchived, isFalse);
      });
    });

    group('searchMemos', () {
      test('should find memos by title', () async {
        await db.saveMemo(_createTestMemo(id: '1', title: 'Flutter Tutorial'));
        await db.saveMemo(_createTestMemo(id: '2', title: 'Dart Guide'));
        await db.saveMemo(_createTestMemo(id: '3', title: 'React Intro'));

        final results = await db.searchMemos('Flutter');

        expect(results, hasLength(1));
        expect(results[0].title, 'Flutter Tutorial');
      });

      test('should find memos by message content', () async {
        final memo = _createTestMemo(
          id: '1',
          title: 'Question',
          messages: [
            Message(role: MessageRole.user, content: 'How do I use Riverpod?'),
            Message(
              role: MessageRole.assistant,
              content: 'Riverpod is a state management library...',
            ),
          ],
        );
        await db.saveMemo(memo);
        await db.saveMemo(_createTestMemo(id: '2', title: 'Unrelated'));

        final results = await db.searchMemos('Riverpod');

        expect(results, hasLength(1));
        expect(results[0].id, '1');
      });

      test('should return empty for no matches', () async {
        await db.saveMemo(_createTestMemo(id: '1', title: 'Something'));

        final results = await db.searchMemos('NonExistent');

        expect(results, isEmpty);
      });
    });

    group('updateTags', () {
      test('should update memo tags', () async {
        final memo = _createTestMemo(id: 'tag-test', tags: ['old', 'tags']);
        await db.saveMemo(memo);

        await db.updateTags('tag-test', ['new', 'updated', 'tags']);
        final retrieved = await db.getMemoById('tag-test');

        expect(retrieved!.tags, ['new', 'updated', 'tags']);
      });

      test('should clear tags when empty list provided', () async {
        final memo = _createTestMemo(id: 'clear-tags', tags: ['some', 'tags']);
        await db.saveMemo(memo);

        await db.updateTags('clear-tags', []);
        final retrieved = await db.getMemoById('clear-tags');

        expect(retrieved!.tags, isEmpty);
      });
    });

    group('existsBySessionId', () {
      test('should return true for existing session', () async {
        final memo = _createTestMemo(id: '1', sessionId: 'session-abc');
        await db.saveMemo(memo);

        final exists = await db.existsBySessionId('session-abc');
        expect(exists, isTrue);
      });

      test('should return false for non-existent session', () async {
        final exists = await db.existsBySessionId('non-existent');
        expect(exists, isFalse);
      });
    });

    group('watchAllMemos', () {
      test('should emit updates when memos change', () async {
        final stream = db.watchAllMemos();

        // Initial state
        final first = await stream.first;
        expect(first, isEmpty);

        // Add a memo
        await db.saveMemo(_createTestMemo(id: '1', title: 'New Memo'));

        // Get next emission
        final second = await stream.first;
        expect(second, hasLength(1));
        expect(second[0].title, 'New Memo');
      });
    });

    group('deleteAllMemos', () {
      test('should delete all memos and return count', () async {
        await db.saveAllMemos([
          _createTestMemo(id: '1'),
          _createTestMemo(id: '2'),
          _createTestMemo(id: '3'),
        ]);

        final deletedCount = await db.deleteAllMemos();
        expect(deletedCount, 3);

        final remaining = await db.getMemoCount();
        expect(remaining, 0);
      });
    });
  });
}

/// Helper to create test memos
AIMemo _createTestMemo({
  required String id,
  String title = 'Test Memo',
  String? sessionId,
  bool isPinned = false,
  bool isArchived = false,
  DateTime? createdAt,
  DateTime? updatedAt,
  List<String> tags = const [],
  List<Message>? messages,
}) {
  final now = DateTime.now();
  return AIMemo(
    id: id,
    title: title,
    source: AISource(
      platform: AIPlatform.copilot,
      client: AIClient.vscode,
      sessionId: sessionId,
    ),
    messages:
        messages ??
        [
          Message(role: MessageRole.user, content: 'Test question'),
          Message(role: MessageRole.assistant, content: 'Test answer'),
        ],
    createdAt: createdAt ?? now,
    updatedAt: updatedAt ?? now,
    capturedAt: createdAt ?? now,
    tags: tags,
    isPinned: isPinned,
    isArchived: isArchived,
  );
}
