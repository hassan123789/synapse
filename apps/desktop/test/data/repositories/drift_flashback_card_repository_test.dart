import 'package:flutter_test/flutter_test.dart';
import 'package:synapse_core/synapse_core.dart';
import 'package:synapse_desktop/data/repositories/drift_flashback_card_repository.dart';

import '../database/test_database.dart';

void main() {
  late SynapseDatabase db;
  late DriftFlashbackCardRepository repository;

  setUp(() {
    db = createTestDatabase();
    repository = DriftFlashbackCardRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  AIMemo createTestMemo(String id) {
    final now = DateTime.now();
    return AIMemo(
      id: id,
      title: 'Test Memo',
      source: const AISource(
        platform: AIPlatform.copilot,
        client: AIClient.vscode,
      ),
      messages: const [Message(role: MessageRole.user, content: 'Test')],
      createdAt: now,
      updatedAt: now,
      capturedAt: now,
    );
  }

  group('DriftFlashbackCardRepository', () {
    group('getOrCreate', () {
      test('creates new card when not exists', () async {
        await db.saveMemo(createTestMemo('memo-1'));

        final card = await repository.getOrCreate('memo-1');

        expect(card.memoId, 'memo-1');
        expect(card.state, CardState.newCard);
      });

      test('returns existing card when exists', () async {
        await db.saveMemo(createTestMemo('memo-1'));

        // Create and modify card
        final initialCard = await repository.getOrCreate('memo-1');
        final modifiedCard = initialCard.copyWith(state: CardState.learning);
        await repository.save(modifiedCard);

        // Get again
        final retrievedCard = await repository.getOrCreate('memo-1');

        expect(retrievedCard.state, CardState.learning);
      });
    });

    group('getById', () {
      test('returns null for non-existent card', () async {
        final card = await repository.getById('non-existent');
        expect(card, isNull);
      });

      test('returns card when exists', () async {
        await db.saveMemo(createTestMemo('memo-1'));
        await repository.save(FlashbackCard.create(memoId: 'memo-1'));

        final card = await repository.getById('memo-1');

        expect(card, isNotNull);
        expect(card!.memoId, 'memo-1');
      });
    });

    group('getDueCards', () {
      test('returns cards due before or on today', () async {
        final now = DateTime.now();
        final yesterday = now.subtract(const Duration(days: 1));
        final tomorrow = now.add(const Duration(days: 1));

        await db.saveMemo(createTestMemo('past'));
        await db.saveMemo(createTestMemo('today'));
        await db.saveMemo(createTestMemo('future'));

        await repository.save(
          FlashbackCard.create(memoId: 'past').copyWith(due: yesterday),
        );
        await repository.save(
          FlashbackCard.create(memoId: 'today').copyWith(due: now),
        );
        await repository.save(
          FlashbackCard.create(memoId: 'future').copyWith(due: tomorrow),
        );

        final dueCards = await repository.getDueCards(now);

        final dueIds = dueCards.map((c) => c.memoId).toSet();
        expect(dueIds, contains('past'));
        expect(dueIds, contains('today'));
        expect(dueIds.contains('future'), isFalse);
      });
    });

    group('getDueMemoIds', () {
      test('returns set of memo IDs', () async {
        final now = DateTime.now();
        final yesterday = now.subtract(const Duration(days: 1));

        await db.saveMemo(createTestMemo('memo-1'));
        await db.saveMemo(createTestMemo('memo-2'));

        await repository.save(
          FlashbackCard.create(memoId: 'memo-1').copyWith(due: yesterday),
        );
        await repository.save(
          FlashbackCard.create(memoId: 'memo-2').copyWith(due: yesterday),
        );

        final dueIds = await repository.getDueMemoIds(now);

        expect(dueIds, contains('memo-1'));
        expect(dueIds, contains('memo-2'));
      });
    });

    group('save', () {
      test('saves a new card', () async {
        await db.saveMemo(createTestMemo('memo-1'));

        final card = FlashbackCard.create(memoId: 'memo-1');
        await repository.save(card);

        final retrieved = await repository.getById('memo-1');
        expect(retrieved, isNotNull);
      });

      test('updates existing card', () async {
        await db.saveMemo(createTestMemo('memo-1'));

        await repository.save(FlashbackCard.create(memoId: 'memo-1'));

        final updatedCard = FlashbackCard.create(
          memoId: 'memo-1',
        ).copyWith(state: CardState.review, stability: 10.0);
        await repository.save(updatedCard);

        final retrieved = await repository.getById('memo-1');
        expect(retrieved!.state, CardState.review);
        expect(retrieved.stability, 10.0);
      });
    });

    group('saveAll', () {
      test('saves multiple cards', () async {
        for (int i = 0; i < 5; i++) {
          await db.saveMemo(createTestMemo('memo-$i'));
        }

        final cards = List.generate(
          5,
          (i) => FlashbackCard.create(memoId: 'memo-$i'),
        );

        await repository.saveAll(cards);
        final count = await repository.getCardCount();

        expect(count, 5);
      });
    });

    group('delete', () {
      test('deletes a card', () async {
        await db.saveMemo(createTestMemo('to-delete'));
        await repository.save(FlashbackCard.create(memoId: 'to-delete'));

        await repository.delete('to-delete');

        final retrieved = await repository.getById('to-delete');
        expect(retrieved, isNull);
      });
    });

    group('ReviewLog operations', () {
      test('saves and retrieves review logs', () async {
        await db.saveMemo(createTestMemo('memo-1'));
        await repository.save(FlashbackCard.create(memoId: 'memo-1'));

        final log = ReviewLog(
          memoId: 'memo-1',
          reviewedAt: DateTime.now(),
          rating: ReviewRating.good,
          stateBefore: CardState.newCard,
          stateAfter: CardState.learning,
          elapsedDays: 0,
          scheduledDays: 1,
          stability: 1.5,
          difficulty: 5.0,
        );

        await repository.saveReviewLog(log);
        final logs = await repository.getReviewLogs('memo-1');

        expect(logs, hasLength(1));
        expect(logs.first.rating, ReviewRating.good);
      });
    });

    group('getCardCount', () {
      test('returns total card count', () async {
        for (int i = 0; i < 3; i++) {
          await db.saveMemo(createTestMemo('memo-$i'));
          await repository.save(FlashbackCard.create(memoId: 'memo-$i'));
        }

        final count = await repository.getCardCount();
        expect(count, 3);
      });
    });

    group('getCardCountByState', () {
      test('returns count grouped by state', () async {
        await db.saveMemo(createTestMemo('new-1'));
        await db.saveMemo(createTestMemo('new-2'));
        await db.saveMemo(createTestMemo('learning-1'));

        await repository.save(FlashbackCard.create(memoId: 'new-1'));
        await repository.save(FlashbackCard.create(memoId: 'new-2'));
        await repository.save(
          FlashbackCard.create(
            memoId: 'learning-1',
          ).copyWith(state: CardState.learning),
        );

        final counts = await repository.getCardCountByState();

        expect(counts[CardState.newCard], 2);
        expect(counts[CardState.learning], 1);
      });
    });

    group('getCardsByState', () {
      test('returns cards filtered by state', () async {
        await db.saveMemo(createTestMemo('new-1'));
        await db.saveMemo(createTestMemo('learning-1'));
        await db.saveMemo(createTestMemo('learning-2'));

        await repository.save(FlashbackCard.create(memoId: 'new-1'));
        await repository.save(
          FlashbackCard.create(
            memoId: 'learning-1',
          ).copyWith(state: CardState.learning),
        );
        await repository.save(
          FlashbackCard.create(
            memoId: 'learning-2',
          ).copyWith(state: CardState.learning),
        );

        final learningCards = await repository.getCardsByState(
          CardState.learning,
        );

        expect(learningCards, hasLength(2));
        expect(
          learningCards.every((c) => c.state == CardState.learning),
          isTrue,
        );
      });
    });

    group('watchDueCards', () {
      test('returns a stream', () {
        final stream = repository.watchDueCards(DateTime.now());
        expect(stream, isA<Stream<List<FlashbackCard>>>());
      });
    });
  });
}
