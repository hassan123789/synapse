import 'package:flutter_test/flutter_test.dart';
import 'package:synapse_core/synapse_core.dart';

/// Mock implementation of MemoRepository for testing
class MockMemoRepository implements MemoRepository {
  final List<AIMemo> _memos = [];

  @override
  Future<List<AIMemo>> getAll() async => List.from(_memos);

  @override
  Future<List<AIMemo>> getPaginated({
    required int offset,
    required int limit,
    bool pinnedFirst = true,
  }) async {
    final sorted = List<AIMemo>.from(_memos);
    if (pinnedFirst) {
      sorted.sort((a, b) {
        if (a.isPinned && !b.isPinned) return -1;
        if (!a.isPinned && b.isPinned) return 1;
        return b.updatedAt.compareTo(a.updatedAt);
      });
    }
    return sorted.skip(offset).take(limit).toList();
  }

  @override
  Future<AIMemo?> getById(String id) async {
    try {
      return _memos.firstWhere((m) => m.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<AIMemo>> search(String query) async {
    final lowerQuery = query.toLowerCase();
    return _memos
        .where(
          (m) =>
              m.title.toLowerCase().contains(lowerQuery) ||
              m.messages.any(
                (msg) => msg.content.toLowerCase().contains(lowerQuery),
              ),
        )
        .toList();
  }

  @override
  Future<List<AIMemo>> getByTag(String tag) async {
    return _memos.where((m) => m.tags.contains(tag)).toList();
  }

  @override
  Future<List<AIMemo>> getPinned() async {
    return _memos.where((m) => m.isPinned).toList();
  }

  @override
  Future<List<AIMemo>> getArchived() async {
    return _memos.where((m) => m.isArchived).toList();
  }

  @override
  Future<void> save(AIMemo memo) async {
    final index = _memos.indexWhere((m) => m.id == memo.id);
    if (index >= 0) {
      _memos[index] = memo;
    } else {
      _memos.add(memo);
    }
  }

  @override
  Future<void> saveAll(List<AIMemo> memos) async {
    for (final memo in memos) {
      await save(memo);
    }
  }

  @override
  Future<void> delete(String id) async {
    _memos.removeWhere((m) => m.id == id);
  }

  @override
  Future<void> togglePin(String id) async {
    final index = _memos.indexWhere((m) => m.id == id);
    if (index >= 0) {
      final memo = _memos[index];
      _memos[index] = memo.copyWith(isPinned: !memo.isPinned);
    }
  }

  @override
  Future<void> toggleArchive(String id) async {
    final index = _memos.indexWhere((m) => m.id == id);
    if (index >= 0) {
      final memo = _memos[index];
      _memos[index] = memo.copyWith(isArchived: !memo.isArchived);
    }
  }

  @override
  Future<void> updateTags(String id, List<String> tags) async {
    final index = _memos.indexWhere((m) => m.id == id);
    if (index >= 0) {
      _memos[index] = _memos[index].copyWith(tags: tags);
    }
  }

  @override
  Future<void> updateColor(String id, MemoColor color) async {
    final index = _memos.indexWhere((m) => m.id == id);
    if (index >= 0) {
      _memos[index] = _memos[index].copyWith(color: color);
    }
  }

  @override
  Future<bool> existsBySessionId(String sessionId) async {
    return _memos.any((m) => m.source.sessionId == sessionId);
  }

  @override
  Future<List<String>> getAllTags() async {
    final tags = <String>{};
    for (final memo in _memos) {
      tags.addAll(memo.tags);
    }
    return tags.toList()..sort();
  }

  @override
  Stream<List<AIMemo>> watchAll() {
    return Stream.value(_memos);
  }
}

void main() {
  group('MemoRepository Interface', () {
    late MockMemoRepository repository;

    setUp(() {
      repository = MockMemoRepository();
    });

    AIMemo createTestMemo({
      required String id,
      String title = 'Test Memo',
      bool isPinned = false,
      bool isArchived = false,
      List<String> tags = const [],
      MemoColor color = MemoColor.none,
      String? sessionId,
    }) {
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
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        capturedAt: DateTime.now(),
        isPinned: isPinned,
        isArchived: isArchived,
        tags: tags,
        color: color,
      );
    }

    group('save and getById', () {
      test('saves and retrieves a memo', () async {
        final memo = createTestMemo(id: 'test-1');

        await repository.save(memo);
        final retrieved = await repository.getById('test-1');

        expect(retrieved, isNotNull);
        expect(retrieved!.id, 'test-1');
      });

      test('returns null for non-existent memo', () async {
        final retrieved = await repository.getById('non-existent');
        expect(retrieved, isNull);
      });

      test('updates memo on save with same id', () async {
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
        for (var i = 0; i < 10; i++) {
          await repository.save(createTestMemo(id: 'memo-$i'));
        }

        final page1 = await repository.getPaginated(offset: 0, limit: 3);
        expect(page1, hasLength(3));

        final page2 = await repository.getPaginated(offset: 3, limit: 3);
        expect(page2, hasLength(3));

        final page4 = await repository.getPaginated(offset: 9, limit: 3);
        expect(page4, hasLength(1));
      });

      test('returns pinned first when enabled', () async {
        await repository.save(createTestMemo(id: '1'));
        await repository.save(createTestMemo(id: '2', isPinned: true));
        await repository.save(createTestMemo(id: '3'));

        final memos = await repository.getPaginated(
          offset: 0,
          limit: 10,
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

      test('search is case-insensitive', () async {
        await repository.save(createTestMemo(id: '1', title: 'FLUTTER'));

        final results = await repository.search('flutter');
        expect(results, hasLength(1));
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

      test('returns empty for non-existent tag', () async {
        await repository.save(createTestMemo(id: '1', tags: ['dart']));

        final results = await repository.getByTag('python');
        expect(results, isEmpty);
      });
    });

    group('getPinned and getArchived', () {
      test('returns only pinned memos', () async {
        await repository.save(createTestMemo(id: '1', isPinned: true));
        await repository.save(createTestMemo(id: '2'));
        await repository.save(createTestMemo(id: '3', isPinned: true));

        final pinned = await repository.getPinned();
        expect(pinned, hasLength(2));
        expect(pinned.every((m) => m.isPinned), isTrue);
      });

      test('returns only archived memos', () async {
        await repository.save(createTestMemo(id: '1', isArchived: true));
        await repository.save(createTestMemo(id: '2'));

        final archived = await repository.getArchived();
        expect(archived, hasLength(1));
        expect(archived.every((m) => m.isArchived), isTrue);
      });
    });

    group('saveAll', () {
      test('saves multiple memos', () async {
        final memos = List.generate(
          5,
          (i) => createTestMemo(id: 'batch-$i'),
        );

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

      test('does not throw when deleting non-existent memo', () async {
        await expectLater(repository.delete('non-existent'), completes);
      });
    });

    group('togglePin', () {
      test('toggles pin from false to true', () async {
        await repository.save(createTestMemo(id: 'pin-test'));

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
          createTestMemo(id: 'archive-test'),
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

        expect(tags, ['dart', 'flutter', 'react']);
      });

      test('returns empty list when no tags', () async {
        await repository.save(createTestMemo(id: '1'));

        final tags = await repository.getAllTags();

        expect(tags, isEmpty);
      });
    });

    group('watchAll', () {
      test('returns a stream', () {
        final stream = repository.watchAll();
        expect(stream, isA<Stream<List<AIMemo>>>());
      });
    });
  });
}
