import 'package:synapse_core/synapse_core.dart';
import 'package:test/test.dart';

void main() {
  group('CardState', () {
    test('has all expected values', () {
      expect(CardState.values, hasLength(4));
      expect(CardState.newCard, isNotNull);
      expect(CardState.learning, isNotNull);
      expect(CardState.review, isNotNull);
      expect(CardState.relearning, isNotNull);
    });

    test('can be compared', () {
      expect(CardState.newCard == CardState.newCard, isTrue);
      expect(CardState.newCard == CardState.learning, isFalse);
    });
  });

  group('ReviewRating', () {
    test('has all expected values', () {
      expect(ReviewRating.values, hasLength(4));
      expect(ReviewRating.again, isNotNull);
      expect(ReviewRating.hard, isNotNull);
      expect(ReviewRating.good, isNotNull);
      expect(ReviewRating.easy, isNotNull);
    });

    test('has correct numeric values', () {
      expect(ReviewRating.again.value, 1);
      expect(ReviewRating.hard.value, 2);
      expect(ReviewRating.good.value, 3);
      expect(ReviewRating.easy.value, 4);
    });

    test('values are ordered correctly', () {
      expect(ReviewRating.again.value, lessThan(ReviewRating.hard.value));
      expect(ReviewRating.hard.value, lessThan(ReviewRating.good.value));
      expect(ReviewRating.good.value, lessThan(ReviewRating.easy.value));
    });
  });

  group('FlashbackCard', () {
    test('creates with required fields', () {
      final now = DateTime.now();
      final card = FlashbackCard(
        memoId: 'memo-123',
        due: now,
        createdAt: now,
        updatedAt: now,
      );

      expect(card.memoId, 'memo-123');
      expect(card.due, now);
      expect(card.createdAt, now);
      expect(card.updatedAt, now);
    });

    test('has correct default values', () {
      final now = DateTime.now();
      final card = FlashbackCard(
        memoId: 'memo-123',
        due: now,
        createdAt: now,
        updatedAt: now,
      );

      expect(card.stability, 0.0);
      expect(card.difficulty, 0.5);
      expect(card.elapsedDays, 0);
      expect(card.scheduledDays, 0);
      expect(card.reps, 0);
      expect(card.lapses, 0);
      expect(card.state, CardState.newCard);
      expect(card.lastReview, isNull);
    });

    test('creates with custom values', () {
      final now = DateTime.now();
      final lastReview = now.subtract(const Duration(days: 3));
      final card = FlashbackCard(
        memoId: 'memo-456',
        due: now,
        createdAt: now,
        updatedAt: now,
        stability: 5.5,
        difficulty: 0.7,
        elapsedDays: 3,
        scheduledDays: 7,
        reps: 5,
        lapses: 1,
        state: CardState.review,
        lastReview: lastReview,
      );

      expect(card.stability, 5.5);
      expect(card.difficulty, 0.7);
      expect(card.elapsedDays, 3);
      expect(card.scheduledDays, 7);
      expect(card.reps, 5);
      expect(card.lapses, 1);
      expect(card.state, CardState.review);
      expect(card.lastReview, lastReview);
    });

    group('create factory', () {
      test('creates new card with memoId', () {
        final beforeCreate = DateTime.now();
        final card = FlashbackCard.create(memoId: 'new-memo');
        final afterCreate = DateTime.now();

        expect(card.memoId, 'new-memo');
        expect(card.state, CardState.newCard);
        expect(card.stability, 0.0);
        expect(card.difficulty, 0.5);
        expect(card.reps, 0);
        expect(card.lapses, 0);

        // Due date should be approximately now
        expect(
          card.due.isAfter(beforeCreate.subtract(const Duration(seconds: 1))),
          isTrue,
        );
        expect(
          card.due.isBefore(afterCreate.add(const Duration(seconds: 1))),
          isTrue,
        );

        // Dates should be set correctly
        expect(
          card.createdAt.isAfter(
            beforeCreate.subtract(const Duration(seconds: 1)),
          ),
          isTrue,
        );
        expect(
          card.updatedAt.isAfter(
            beforeCreate.subtract(const Duration(seconds: 1)),
          ),
          isTrue,
        );
      });
    });

    group('copyWith', () {
      test('copies with new memoId', () {
        final card = FlashbackCard.create(memoId: 'original');
        final copied = card.copyWith(memoId: 'new-id');

        expect(copied.memoId, 'new-id');
        expect(card.memoId, 'original');
      });

      test('copies with new state', () {
        final card = FlashbackCard.create(memoId: 'test');
        final copied = card.copyWith(state: CardState.learning);

        expect(copied.state, CardState.learning);
        expect(card.state, CardState.newCard);
      });

      test('copies with new stability', () {
        final card = FlashbackCard.create(memoId: 'test');
        final copied = card.copyWith(stability: 10.0);

        expect(copied.stability, 10.0);
        expect(card.stability, 0.0);
      });

      test('copies with new difficulty', () {
        final card = FlashbackCard.create(memoId: 'test');
        final copied = card.copyWith(difficulty: 0.9);

        expect(copied.difficulty, 0.9);
        expect(card.difficulty, 0.5);
      });

      test('copies with new reps and lapses', () {
        final card = FlashbackCard.create(memoId: 'test');
        final copied = card.copyWith(reps: 10, lapses: 2);

        expect(copied.reps, 10);
        expect(copied.lapses, 2);
      });

      test('preserves other values when copying', () {
        final now = DateTime.now();
        final card = FlashbackCard(
          memoId: 'test',
          due: now,
          createdAt: now,
          updatedAt: now,
          stability: 5.0,
          difficulty: 0.6,
          reps: 3,
        );
        final copied = card.copyWith(reps: 4);

        expect(copied.stability, 5.0);
        expect(copied.difficulty, 0.6);
        expect(copied.memoId, 'test');
      });
    });

    group('JSON serialization', () {
      test('serializes to JSON', () {
        final now = DateTime(2024, 1, 15, 10, 30);
        final card = FlashbackCard(
          memoId: 'json-test',
          due: now,
          createdAt: now,
          updatedAt: now,
          stability: 3.5,
          difficulty: 0.6,
          state: CardState.review,
        );

        final json = card.toJson();

        expect(json['memoId'], 'json-test');
        expect(json['stability'], 3.5);
        expect(json['difficulty'], 0.6);
        expect(json['state'], 'review');
      });

      test('deserializes from JSON', () {
        final json = <String, Object?>{
          'memoId': 'from-json',
          'due': '2024-01-15T10:30:00.000',
          'createdAt': '2024-01-15T10:30:00.000',
          'updatedAt': '2024-01-15T10:30:00.000',
          'stability': 4.0,
          'difficulty': 0.7,
          'elapsedDays': 5,
          'scheduledDays': 10,
          'reps': 3,
          'lapses': 1,
          'state': 'learning',
          'lastReview': null,
        };

        final card = FlashbackCard.fromJson(json);

        expect(card.memoId, 'from-json');
        expect(card.stability, 4.0);
        expect(card.difficulty, 0.7);
        expect(card.elapsedDays, 5);
        expect(card.scheduledDays, 10);
        expect(card.reps, 3);
        expect(card.lapses, 1);
        expect(card.state, CardState.learning);
      });

      test('round-trips through JSON', () {
        final original = FlashbackCard.create(memoId: 'roundtrip');
        final withState = original.copyWith(
          state: CardState.review,
          stability: 5.0,
          reps: 10,
        );

        final json = withState.toJson();
        final restored = FlashbackCard.fromJson(json);

        expect(restored.memoId, withState.memoId);
        expect(restored.state, withState.state);
        expect(restored.stability, withState.stability);
        expect(restored.reps, withState.reps);
      });
    });

    group('equality', () {
      test('equal cards are equal', () {
        final now = DateTime(2024, 1, 15, 10, 30);
        final card1 = FlashbackCard(
          memoId: 'equal-test',
          due: now,
          createdAt: now,
          updatedAt: now,
        );
        final card2 = FlashbackCard(
          memoId: 'equal-test',
          due: now,
          createdAt: now,
          updatedAt: now,
        );

        expect(card1, equals(card2));
        expect(card1.hashCode, equals(card2.hashCode));
      });

      test('different cards are not equal', () {
        final now = DateTime.now();
        final card1 = FlashbackCard(
          memoId: 'card-1',
          due: now,
          createdAt: now,
          updatedAt: now,
        );
        final card2 = FlashbackCard(
          memoId: 'card-2',
          due: now,
          createdAt: now,
          updatedAt: now,
        );

        expect(card1, isNot(equals(card2)));
      });
    });
  });

  group('ReviewLog', () {
    test('creates with required fields', () {
      final now = DateTime.now();
      final log = ReviewLog(
        memoId: 'memo-123',
        reviewedAt: now,
        rating: ReviewRating.good,
        stateBefore: CardState.newCard,
        stateAfter: CardState.learning,
      );

      expect(log.memoId, 'memo-123');
      expect(log.reviewedAt, now);
      expect(log.rating, ReviewRating.good);
      expect(log.stateBefore, CardState.newCard);
      expect(log.stateAfter, CardState.learning);
    });

    test('has correct default values', () {
      final now = DateTime.now();
      final log = ReviewLog(
        memoId: 'memo-123',
        reviewedAt: now,
        rating: ReviewRating.good,
        stateBefore: CardState.newCard,
        stateAfter: CardState.learning,
      );

      expect(log.elapsedDays, 0);
      expect(log.scheduledDays, 0);
      expect(log.stability, 0.0);
      expect(log.difficulty, 0.5);
    });

    test('creates with custom values', () {
      final now = DateTime.now();
      final log = ReviewLog(
        memoId: 'memo-456',
        reviewedAt: now,
        rating: ReviewRating.hard,
        stateBefore: CardState.review,
        stateAfter: CardState.relearning,
        elapsedDays: 7,
        scheduledDays: 1,
        stability: 3.0,
        difficulty: 0.8,
      );

      expect(log.elapsedDays, 7);
      expect(log.scheduledDays, 1);
      expect(log.stability, 3.0);
      expect(log.difficulty, 0.8);
    });

    group('JSON serialization', () {
      test('serializes to JSON', () {
        final now = DateTime(2024, 1, 15, 10, 30);
        final log = ReviewLog(
          memoId: 'json-log',
          reviewedAt: now,
          rating: ReviewRating.easy,
          stateBefore: CardState.learning,
          stateAfter: CardState.review,
          elapsedDays: 1,
          scheduledDays: 4,
        );

        final json = log.toJson();

        expect(json['memoId'], 'json-log');
        expect(json['rating'], 'easy');
        expect(json['stateBefore'], 'learning');
        expect(json['stateAfter'], 'review');
        expect(json['elapsedDays'], 1);
        expect(json['scheduledDays'], 4);
      });

      test('deserializes from JSON', () {
        final json = <String, Object?>{
          'memoId': 'from-json-log',
          'reviewedAt': '2024-01-15T10:30:00.000',
          'rating': 'again',
          'stateBefore': 'review',
          'stateAfter': 'relearning',
          'elapsedDays': 14,
          'scheduledDays': 1,
          'stability': 2.0,
          'difficulty': 0.9,
        };

        final log = ReviewLog.fromJson(json);

        expect(log.memoId, 'from-json-log');
        expect(log.rating, ReviewRating.again);
        expect(log.stateBefore, CardState.review);
        expect(log.stateAfter, CardState.relearning);
        expect(log.elapsedDays, 14);
        expect(log.scheduledDays, 1);
        expect(log.stability, 2.0);
        expect(log.difficulty, 0.9);
      });

      test('round-trips through JSON', () {
        final now = DateTime(2024, 1, 15, 10, 30);
        final original = ReviewLog(
          memoId: 'roundtrip-log',
          reviewedAt: now,
          rating: ReviewRating.good,
          stateBefore: CardState.newCard,
          stateAfter: CardState.learning,
          elapsedDays: 0,
          scheduledDays: 1,
          stability: 1.5,
          difficulty: 0.55,
        );

        final json = original.toJson();
        final restored = ReviewLog.fromJson(json);

        expect(restored.memoId, original.memoId);
        expect(restored.rating, original.rating);
        expect(restored.stateBefore, original.stateBefore);
        expect(restored.stateAfter, original.stateAfter);
        expect(restored.stability, original.stability);
      });
    });

    group('copyWith', () {
      test('copies with new rating', () {
        final now = DateTime.now();
        final log = ReviewLog(
          memoId: 'copy-test',
          reviewedAt: now,
          rating: ReviewRating.good,
          stateBefore: CardState.newCard,
          stateAfter: CardState.learning,
        );
        final copied = log.copyWith(rating: ReviewRating.easy);

        expect(copied.rating, ReviewRating.easy);
        expect(log.rating, ReviewRating.good);
      });

      test('preserves other values when copying', () {
        final now = DateTime.now();
        final log = ReviewLog(
          memoId: 'preserve-test',
          reviewedAt: now,
          rating: ReviewRating.hard,
          stateBefore: CardState.review,
          stateAfter: CardState.relearning,
          elapsedDays: 5,
        );
        final copied = log.copyWith(rating: ReviewRating.good);

        expect(copied.memoId, 'preserve-test');
        expect(copied.stateBefore, CardState.review);
        expect(copied.stateAfter, CardState.relearning);
        expect(copied.elapsedDays, 5);
      });
    });

    group('equality', () {
      test('equal logs are equal', () {
        final now = DateTime(2024, 1, 15, 10, 30);
        final log1 = ReviewLog(
          memoId: 'equal-log',
          reviewedAt: now,
          rating: ReviewRating.good,
          stateBefore: CardState.newCard,
          stateAfter: CardState.learning,
        );
        final log2 = ReviewLog(
          memoId: 'equal-log',
          reviewedAt: now,
          rating: ReviewRating.good,
          stateBefore: CardState.newCard,
          stateAfter: CardState.learning,
        );

        expect(log1, equals(log2));
        expect(log1.hashCode, equals(log2.hashCode));
      });
    });
  });
}
