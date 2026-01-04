import 'package:flutter_test/flutter_test.dart';
import 'package:synapse_core/synapse_core.dart';

/// Mock implementation of FlashbackCardRepository for testing
class MockFlashbackCardRepository implements FlashbackCardRepository {
  final Map<String, FlashbackCard> _cards = {};
  final List<ReviewLog> _logs = [];

  @override
  Future<FlashbackCard> getOrCreate(String memoId) async {
    if (_cards.containsKey(memoId)) {
      return _cards[memoId]!;
    }
    final newCard = FlashbackCard.create(memoId: memoId);
    _cards[memoId] = newCard;
    return newCard;
  }

  @override
  Future<FlashbackCard?> getById(String memoId) async {
    return _cards[memoId];
  }

  @override
  Future<List<FlashbackCard>> getDueCards(DateTime today) async {
    return _cards.values.where((card) {
      return !card.due.isAfter(today);
    }).toList();
  }

  @override
  Future<Set<String>> getDueMemoIds(DateTime today) async {
    final dueCards = await getDueCards(today);
    return dueCards.map((c) => c.memoId).toSet();
  }

  @override
  Future<void> save(FlashbackCard card) async {
    _cards[card.memoId] = card;
  }

  @override
  Future<void> saveAll(List<FlashbackCard> cards) async {
    for (final card in cards) {
      await save(card);
    }
  }

  @override
  Future<void> delete(String memoId) async {
    _cards.remove(memoId);
  }

  @override
  Future<void> saveReviewLog(ReviewLog log) async {
    _logs.add(log);
  }

  @override
  Future<List<ReviewLog>> getReviewLogs(String memoId) async {
    return _logs.where((log) => log.memoId == memoId).toList();
  }

  @override
  Future<int> getCardCount() async {
    return _cards.length;
  }

  @override
  Future<Map<CardState, int>> getCardCountByState() async {
    final counts = <CardState, int>{};
    for (final state in CardState.values) {
      counts[state] = _cards.values.where((c) => c.state == state).length;
    }
    return counts;
  }

  @override
  Future<List<FlashbackCard>> getCardsByState(CardState state) async {
    return _cards.values.where((c) => c.state == state).toList();
  }

  @override
  Stream<List<FlashbackCard>> watchDueCards(DateTime today) {
    return Stream.fromFuture(getDueCards(today));
  }
}

void main() {
  group('FlashbackCardRepository Interface', () {
    late MockFlashbackCardRepository repository;

    setUp(() {
      repository = MockFlashbackCardRepository();
    });

    group('getOrCreate', () {
      test('creates new card when not exists', () async {
        final card = await repository.getOrCreate('memo-1');

        expect(card.memoId, 'memo-1');
        expect(card.state, CardState.newCard);
      });

      test('returns existing card when exists', () async {
        // Create initial card
        final initialCard = await repository.getOrCreate('memo-1');

        // Modify and save
        final modifiedCard = initialCard.copyWith(state: CardState.learning);
        await repository.save(modifiedCard);

        // Get again should return modified card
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
        await repository.getOrCreate('memo-1');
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

        // Create cards with different due dates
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

        expect(dueCards, hasLength(2));
        expect(
          dueCards.map((c) => c.memoId).toSet(),
          containsAll(['past', 'today']),
        );
      });

      test('returns empty list when no due cards', () async {
        final tomorrow = DateTime.now().add(const Duration(days: 1));

        await repository.save(
          FlashbackCard.create(memoId: 'future').copyWith(due: tomorrow),
        );

        final dueCards = await repository.getDueCards(DateTime.now());

        expect(dueCards, isEmpty);
      });
    });

    group('getDueMemoIds', () {
      test('returns set of memo IDs', () async {
        final now = DateTime.now();
        final yesterday = now.subtract(const Duration(days: 1));

        await repository.save(
          FlashbackCard.create(memoId: 'memo-1').copyWith(due: yesterday),
        );
        await repository.save(
          FlashbackCard.create(memoId: 'memo-2').copyWith(due: yesterday),
        );

        final dueIds = await repository.getDueMemoIds(now);

        expect(dueIds, {'memo-1', 'memo-2'});
      });
    });

    group('save and delete', () {
      test('saves a card', () async {
        final card = FlashbackCard.create(memoId: 'test-card');
        await repository.save(card);

        final retrieved = await repository.getById('test-card');
        expect(retrieved, isNotNull);
      });

      test('deletes a card', () async {
        await repository.save(FlashbackCard.create(memoId: 'to-delete'));
        await repository.delete('to-delete');

        final retrieved = await repository.getById('to-delete');
        expect(retrieved, isNull);
      });
    });

    group('saveAll', () {
      test('saves multiple cards', () async {
        final cards = List.generate(
          5,
          (i) => FlashbackCard.create(memoId: 'card-$i'),
        );

        await repository.saveAll(cards);
        final count = await repository.getCardCount();

        expect(count, 5);
      });
    });

    group('ReviewLog operations', () {
      test('saves and retrieves review logs', () async {
        final log = ReviewLog(
          memoId: 'memo-1',
          reviewedAt: DateTime.now(),
          rating: ReviewRating.good,
          stateBefore: CardState.newCard,
          stateAfter: CardState.learning,
          scheduledDays: 1,
          stability: 1,
          difficulty: 5,
        );

        await repository.saveReviewLog(log);
        final logs = await repository.getReviewLogs('memo-1');

        expect(logs, hasLength(1));
        expect(logs.first.rating, ReviewRating.good);
      });

      test('returns empty list for no logs', () async {
        final logs = await repository.getReviewLogs('no-logs');
        expect(logs, isEmpty);
      });

      test('filters logs by memoId', () async {
        await repository.saveReviewLog(
          ReviewLog(
            memoId: 'memo-1',
            reviewedAt: DateTime.now(),
            rating: ReviewRating.good,
            stateBefore: CardState.newCard,
            stateAfter: CardState.learning,
            scheduledDays: 1,
            stability: 1,
            difficulty: 5,
          ),
        );
        await repository.saveReviewLog(
          ReviewLog(
            memoId: 'memo-2',
            reviewedAt: DateTime.now(),
            rating: ReviewRating.easy,
            stateBefore: CardState.newCard,
            stateAfter: CardState.review,
            scheduledDays: 4,
            stability: 4,
            difficulty: 4,
          ),
        );

        final logs1 = await repository.getReviewLogs('memo-1');
        final logs2 = await repository.getReviewLogs('memo-2');

        expect(logs1, hasLength(1));
        expect(logs2, hasLength(1));
        expect(logs1.first.rating, ReviewRating.good);
        expect(logs2.first.rating, ReviewRating.easy);
      });
    });

    group('getCardCount', () {
      test('returns total card count', () async {
        await repository.save(FlashbackCard.create(memoId: 'card-1'));
        await repository.save(FlashbackCard.create(memoId: 'card-2'));
        await repository.save(FlashbackCard.create(memoId: 'card-3'));

        final count = await repository.getCardCount();
        expect(count, 3);
      });

      test('returns 0 when no cards', () async {
        final count = await repository.getCardCount();
        expect(count, 0);
      });
    });

    group('getCardCountByState', () {
      test('returns count grouped by state', () async {
        await repository.save(
          FlashbackCard.create(memoId: 'new-1'),
        );
        await repository.save(
          FlashbackCard.create(memoId: 'new-2'),
        );
        await repository.save(
          FlashbackCard.create(
            memoId: 'learning-1',
          ).copyWith(state: CardState.learning),
        );
        await repository.save(
          FlashbackCard.create(
            memoId: 'review-1',
          ).copyWith(state: CardState.review),
        );

        final counts = await repository.getCardCountByState();

        expect(counts[CardState.newCard], 2);
        expect(counts[CardState.learning], 1);
        expect(counts[CardState.review], 1);
        expect(counts[CardState.relearning], 0);
      });
    });

    group('getCardsByState', () {
      test('returns cards filtered by state', () async {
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
