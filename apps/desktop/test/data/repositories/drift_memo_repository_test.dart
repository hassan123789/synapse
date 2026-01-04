import 'package:flutter_test/flutter_test.dart';
import 'package:synapse_core/synapse_core.dart';
import 'package:synapse_desktop/data/repositories/drift_memo_repository.dart';

import '../database/test_database.dart';

void main() {
  late SynapseDatabase db;
  late DriftMemoRepository repository;

  setUp(() {
    db = createTestDatabase();
    repository = DriftMemoRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  AIMemo createTestMemo({
    required String id,
    String title = 'Test Memo',
    bool isPinned = false,
    bool isArchived = false,
    List<String> tags = const [],
    MemoColor color = MemoColor.none,
    String? sessionId,
    DateTime? createdAt,
    DateTime? updatedAt,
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
      messages: const [
        Message(role: MessageRole.user, content: 'Test question'),
        Message(role: MessageRole.assistant, content: 'Test answer'),
      ],
      createdAt: createdAt ?? now,
      updatedAt: updatedAt ?? now,
      capturedAt: now,
      isPinned: isPinned,
      isArchived: isArchived,
      tags: tags,
      color: color,
    );
  }

  group('DriftMemoRepository', () {
    group('save and getById', () {
      test('saves and retrieves a memo', () async {
        final memo = createTestMemo(id: 'test-1', title: 'Test Memo');

        await repository.save(memo);
        final retrieved = await repository.getById('test-1');

        expect(retrieved, isNotNull);
        expect(retrieved!.id, 'test-1');
        expect(retrieved.title, 'Test Memo');
      });

      test('returns null for non-existent memo', () async {
        final retrieved = await repository.getById('non-existent');
        expect(retrieved, isNull);
      });

      test('updates memo on conflict', () async {
        final original = createTestMemo(id: 'test-1', title: 'Original');
        await repository.save(original);

        final updated = original.copyWith(title: 'Updated');
        await repository.save(updated);

        final retrieved = await repository.getById('test-1');
        expect(retrieved!.title, 'Updated');
      });
    });

    group('getAll', () {
      test('returns empty list when no memos', () async {
        final memos = await repository.getAll();
        expect(memos, isEmpty);
      });

      test('returns all memos', () async {
        await repository.save(createTestMemo(id: '1'));
        await repository.save(createTestMemo(id: '2'));
        await repository.save(createTestMemo(id: '3'));

        final memos = await repository.getAll();
        expect(memos, hasLength(3));
      });
    });

    group('getPaginated', () {
      test('returns paginated results', () async {
        for (int i = 0; i < 10; i++) {
          await repository.save(createTestMemo(id: 'memo-$i'));
        }

        final page1 = await repository.getPaginated(offset: 0, limit: 3);
        expect(page1, hasLength(3));

        final page2 = await repository.getPaginated(offset: 3, limit: 3);
        expect(page2, hasLength(3));
      });

      test('returns pinned first when enabled', () async {
        final now = DateTime.now();
        await repository.save(
          createTestMemo(
            id: '1',
            isPinned: false,
            updatedAt: now.subtract(const Duration(hours: 1)),
          ),
        );
        await repository.save(
          createTestMemo(id: '2', isPinned: true, updatedAt: now),
        );
        await repository.save(
          createTestMemo(
            id: '3',
            isPinned: false,
            updatedAt: now.add(const Duration(hours: 1)),
          ),
        );

        final memos = await repository.getPaginated(
          offset: 0,
          limit: 10,
          pinnedFirst: true,
        );

        expect(memos.first.isPinned, isTrue);
      });
    });

    group('search', () {
      test('finds memos by title', () async {
        await repository.save(createTestMemo(id: '1', title: 'Flutter Guide'));
        await repository.save(createTestMemo(id: '2', title: 'Dart Tutorial'));
        await repository.save(createTestMemo(id: '3', title: 'React Intro'));

        final results = await repository.search('Flutter');
        expect(results, hasLength(1));
        expect(results.first.title, 'Flutter Guide');
      });

      test('returns empty for no matches', () async {
        await repository.save(createTestMemo(id: '1', title: 'Something'));

        final results = await repository.search('NonExistent');
        expect(results, isEmpty);
      });
    });

    group('getByTag', () {
      test('returns memos with specific tag', () async {
        await repository.save(
          createTestMemo(id: '1', tags: ['dart', 'flutter']),
        );
        await repository.save(createTestMemo(id: '2', tags: ['react']));
        await repository.save(createTestMemo(id: '3', tags: ['dart']));

        final results = await repository.getByTag('dart');
        expect(results, hasLength(2));
      });
    });

    group('getPinned and getArchived', () {
      test('returns only pinned memos', () async {
        await repository.save(createTestMemo(id: '1', isPinned: true));
        await repository.save(createTestMemo(id: '2', isPinned: false));
        await repository.save(createTestMemo(id: '3', isPinned: true));

        final pinned = await repository.getPinned();
        expect(pinned, hasLength(2));
        expect(pinned.every((m) => m.isPinned), isTrue);
      });

      test('returns only archived memos', () async {
        await repository.save(createTestMemo(id: '1', isArchived: true));
        await repository.save(createTestMemo(id: '2', isArchived: false));

        final archived = await repository.getArchived();
        expect(archived, hasLength(1));
        expect(archived.every((m) => m.isArchived), isTrue);
      });
    });

    group('saveAll', () {
      test('saves multiple memos', () async {
        final memos = List.generate(5, (i) => createTestMemo(id: 'batch-$i'));

        await repository.saveAll(memos);
        final all = await repository.getAll();

        expect(all, hasLength(5));
      });
    });

    group('delete', () {
      test('deletes existing memo', () async {
        await repository.save(createTestMemo(id: 'to-delete'));

        await repository.delete('to-delete');
        final retrieved = await repository.getById('to-delete');

        expect(retrieved, isNull);
      });
    });

    group('togglePin', () {
      test('toggles pin from false to true', () async {
        await repository.save(createTestMemo(id: 'pin-test', isPinned: false));

        await repository.togglePin('pin-test');
        final retrieved = await repository.getById('pin-test');

        expect(retrieved!.isPinned, isTrue);
      });

      test('toggles pin from true to false', () async {
        await repository.save(createTestMemo(id: 'unpin-test', isPinned: true));

        await repository.togglePin('unpin-test');
        final retrieved = await repository.getById('unpin-test');

        expect(retrieved!.isPinned, isFalse);
      });
    });

    group('toggleArchive', () {
      test('toggles archive status', () async {
        await repository.save(
          createTestMemo(id: 'archive-test', isArchived: false),
        );

        await repository.toggleArchive('archive-test');
        final retrieved = await repository.getById('archive-test');

        expect(retrieved!.isArchived, isTrue);
      });
    });

    group('updateTags', () {
      test('updates tags for a memo', () async {
        await repository.save(createTestMemo(id: 'tag-test', tags: ['old']));

        await repository.updateTags('tag-test', ['new', 'updated']);
        final retrieved = await repository.getById('tag-test');

        expect(retrieved!.tags, ['new', 'updated']);
      });
    });

    group('updateColor', () {
      test('updates color for a memo', () async {
        await repository.save(createTestMemo(id: 'color-test'));

        await repository.updateColor('color-test', MemoColor.blue);
        final retrieved = await repository.getById('color-test');

        expect(retrieved!.color, MemoColor.blue);
      });
    });

    group('existsBySessionId', () {
      test('returns true for existing session', () async {
        await repository.save(
          createTestMemo(id: '1', sessionId: 'session-abc'),
        );

        final exists = await repository.existsBySessionId('session-abc');
        expect(exists, isTrue);
      });

      test('returns false for non-existent session', () async {
        final exists = await repository.existsBySessionId('non-existent');
        expect(exists, isFalse);
      });
    });

    group('getAllTags', () {
      test('returns all unique tags sorted', () async {
        await repository.save(
          createTestMemo(id: '1', tags: ['dart', 'flutter']),
        );
        await repository.save(createTestMemo(id: '2', tags: ['react', 'dart']));

        final tags = await repository.getAllTags();

        expect(tags, containsAll(['dart', 'flutter', 'react']));
      });
    });

    group('watchAll', () {
      test('returns a stream', () {
        final stream = repository.watchAll();
        expect(stream, isA<Stream<List<AIMemo>>>());
      });

      test('emits updates when memos change', () async {
        final stream = repository.watchAll();

        // Get initial emission
        final first = await stream.first;
        expect(first, isEmpty);

        // Add a memo
        await repository.save(createTestMemo(id: '1', title: 'New Memo'));

        // Get next emission
        final second = await stream.first;
        expect(second, hasLength(1));
      });
    });
  });
}
