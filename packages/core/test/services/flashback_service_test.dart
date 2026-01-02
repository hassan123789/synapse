import 'package:test/test.dart';
import 'package:synapse_core/synapse_core.dart';

void main() {
  group('FlashbackService', () {
    late FlashbackService service;

    setUp(() {
      service = FlashbackService(
        desiredRetention: 0.9,
        learningSteps: [1, 10],
        enableFuzzing: false, // Disable for deterministic tests
      );
    });

    group('reviewCard - New Card', () {
      test('again rating puts card in learning state', () {
        final card = FlashbackCard.create(memoId: 'test-1');
        expect(card.state, CardState.newCard);

        final result = service.reviewCard(card, ReviewRating.again);

        expect(result.state, CardState.learning);
        expect(result.reps, 1);
        expect(result.stability, greaterThan(0));
        expect(result.lastReview, isNotNull);
      });

      test('hard rating puts card in learning state', () {
        final card = FlashbackCard.create(memoId: 'test-2');

        final result = service.reviewCard(card, ReviewRating.hard);

        expect(result.state, CardState.learning);
        expect(result.reps, 1);
      });

      test('good rating puts card in learning state', () {
        final card = FlashbackCard.create(memoId: 'test-3');

        final result = service.reviewCard(card, ReviewRating.good);

        expect(result.state, CardState.learning);
        expect(result.reps, 1);
      });

      test('easy rating graduates card to review state immediately', () {
        final card = FlashbackCard.create(memoId: 'test-4');

        final result = service.reviewCard(card, ReviewRating.easy);

        expect(result.state, CardState.review);
        expect(result.reps, 1);
        expect(result.scheduledDays, greaterThan(0));
      });
    });

    group('reviewCard - Learning Card', () {
      test('again rating resets to first learning step', () {
        final now = DateTime.now();
        final card = FlashbackCard.create(memoId: 'test-5').copyWith(
          due: now,
          state: CardState.learning,
          stability: 1.0,
          difficulty: 0.5,
          reps: 1,
          lapses: 0,
        );

        final result = service.reviewCard(card, ReviewRating.again);

        expect(result.state, CardState.learning);
        expect(result.lapses, 1);
      });

      test('good rating graduates card to review state', () {
        final now = DateTime.now();
        final card = FlashbackCard.create(memoId: 'test-6').copyWith(
          due: now,
          state: CardState.learning,
          stability: 5.0, // Higher stability to ensure interval > 0
          difficulty: 0.5,
          reps: 1,
          lapses: 0,
        );

        final result = service.reviewCard(card, ReviewRating.good);

        expect(result.state, CardState.review);
        expect(result.reps, 2);
        expect(result.scheduledDays, greaterThanOrEqualTo(0));
      });

      test('easy rating graduates card to review state', () {
        final now = DateTime.now();
        final card = FlashbackCard.create(memoId: 'test-7').copyWith(
          due: now,
          state: CardState.learning,
          stability: 1.0,
          difficulty: 0.5,
          reps: 1,
          lapses: 0,
        );

        final result = service.reviewCard(card, ReviewRating.easy);

        expect(result.state, CardState.review);
        expect(result.reps, 2);
      });
    });

    group('reviewCard - Review Card', () {
      test('again rating puts card in relearning state', () {
        final now = DateTime.now();
        final card = FlashbackCard.create(memoId: 'test-8').copyWith(
          due: now,
          state: CardState.review,
          stability: 10.0,
          difficulty: 0.5,
          reps: 5,
          lapses: 0,
          lastReview: now.subtract(const Duration(days: 10)),
        );

        final result = service.reviewCard(card, ReviewRating.again);

        expect(result.state, CardState.relearning);
        expect(result.lapses, 1);
      });

      test('good rating increases stability and schedules next review', () {
        final now = DateTime.now();
        final card = FlashbackCard.create(memoId: 'test-9').copyWith(
          due: now,
          state: CardState.review,
          stability: 10.0,
          difficulty: 0.5,
          reps: 5,
          lapses: 0,
          lastReview: now.subtract(const Duration(days: 10)),
        );

        final result = service.reviewCard(card, ReviewRating.good);

        expect(result.state, CardState.review);
        expect(result.stability, greaterThan(card.stability));
        expect(result.reps, 6);
        expect(result.scheduledDays, greaterThan(0));
      });

      test('easy rating gives bonus to stability', () {
        final now = DateTime.now();
        final card = FlashbackCard.create(memoId: 'test-10').copyWith(
          due: now,
          state: CardState.review,
          stability: 10.0,
          difficulty: 0.5,
          reps: 5,
          lapses: 0,
          lastReview: now.subtract(const Duration(days: 10)),
        );

        final goodResult = service.reviewCard(card, ReviewRating.good);
        final easyResult = service.reviewCard(card, ReviewRating.easy);

        expect(easyResult.stability, greaterThan(goodResult.stability));
      });

      test('hard rating applies penalty to stability', () {
        final now = DateTime.now();
        final card = FlashbackCard.create(memoId: 'test-11').copyWith(
          due: now,
          state: CardState.review,
          stability: 10.0,
          difficulty: 0.5,
          reps: 5,
          lapses: 0,
          lastReview: now.subtract(const Duration(days: 10)),
        );

        final goodResult = service.reviewCard(card, ReviewRating.good);
        final hardResult = service.reviewCard(card, ReviewRating.hard);

        expect(hardResult.stability, lessThan(goodResult.stability));
      });
    });

    group('getRetrievability', () {
      test('returns 1.0 for new card without lastReview', () {
        final card = FlashbackCard.create(memoId: 'test-12');

        final retrievability = service.getRetrievability(card);

        expect(retrievability, 1.0);
      });

      test('returns lower value as time passes', () {
        final now = DateTime.now();
        final card = FlashbackCard.create(memoId: 'test-13').copyWith(
          due: now,
          state: CardState.review,
          stability: 10.0,
          difficulty: 0.5,
          reps: 5,
          lapses: 0,
          lastReview: now.subtract(const Duration(days: 5)),
        );

        final retrievability = service.getRetrievability(card);

        expect(retrievability, lessThan(1.0));
        expect(retrievability, greaterThan(0.0));
      });
    });

    group('isDueToday', () {
      test('returns true for card due today', () {
        final now = DateTime.now();
        final card = FlashbackCard.create(memoId: 'test-14').copyWith(
          due: now,
          state: CardState.review,
          stability: 10.0,
          difficulty: 0.5,
          reps: 5,
          lapses: 0,
        );

        expect(service.isDueToday(card), isTrue);
      });

      test('returns true for overdue card', () {
        final now = DateTime.now();
        final card = FlashbackCard.create(memoId: 'test-15').copyWith(
          due: now.subtract(const Duration(days: 5)),
          state: CardState.review,
          stability: 10.0,
          difficulty: 0.5,
          reps: 5,
          lapses: 0,
        );

        expect(service.isDueToday(card), isTrue);
      });

      test('returns false for card due tomorrow', () {
        final now = DateTime.now();
        final card = FlashbackCard.create(memoId: 'test-16').copyWith(
          due: now.add(const Duration(days: 1)),
          state: CardState.review,
          stability: 10.0,
          difficulty: 0.5,
          reps: 5,
          lapses: 0,
        );

        expect(service.isDueToday(card), isFalse);
      });
    });
  });

  group('ReviewRating', () {
    test('has correct values', () {
      expect(ReviewRating.again.value, 1);
      expect(ReviewRating.hard.value, 2);
      expect(ReviewRating.good.value, 3);
      expect(ReviewRating.easy.value, 4);
    });
  });

  group('CardState', () {
    test('has all expected states', () {
      expect(CardState.values, contains(CardState.newCard));
      expect(CardState.values, contains(CardState.learning));
      expect(CardState.values, contains(CardState.review));
      expect(CardState.values, contains(CardState.relearning));
    });
  });

  group('FlashbackCard', () {
    test('create() initializes with correct defaults', () {
      final card = FlashbackCard.create(memoId: 'test-memo');

      expect(card.memoId, 'test-memo');
      expect(card.state, CardState.newCard);
      expect(card.stability, 0.0);
      expect(card.difficulty, 0.5);
      expect(card.reps, 0);
      expect(card.lapses, 0);
      expect(card.elapsedDays, 0);
      expect(card.scheduledDays, 0);
      expect(card.lastReview, isNull);
    });

    test('copyWith creates correct copy', () {
      final original = FlashbackCard.create(memoId: 'test-memo');
      final copied = original.copyWith(
        state: CardState.learning,
        stability: 5.0,
        reps: 3,
      );

      expect(copied.memoId, original.memoId);
      expect(copied.state, CardState.learning);
      expect(copied.stability, 5.0);
      expect(copied.reps, 3);
      expect(copied.difficulty, original.difficulty);
    });
  });
}
