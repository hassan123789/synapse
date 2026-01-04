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

  group('DriftFlashbackCardRepository via Database', () {
    group('FlashbackCard operations', () {
      test('getOrCreateFlashbackCard creates new card', () async {
        // First, save a memo
        await db.saveMemo(createTestMemo(id: 'memo-1'));

        // Get or create card
        final card = await db.getOrCreateFlashbackCard('memo-1');

        expect(card.memoId, 'memo-1');
        expect(card.state, CardState.newCard);
      });

      test('getOrCreateFlashbackCard returns existing card', () async {
        await db.saveMemo(createTestMemo(id: 'memo-1'));

        // Create initial card
        final initialCard = await db.getOrCreateFlashbackCard('memo-1');

        // Update and save
        final updatedCard = initialCard.copyWith(state: CardState.learning);
        await db.saveFlashbackCard(updatedCard);

        // Get again
        final retrievedCard = await db.getOrCreateFlashbackCard('memo-1');

        expect(retrievedCard.state, CardState.learning);
      });

      test('getFlashbackCard returns null for non-existent', () async {
        final card = await db.getFlashbackCard('non-existent');
        expect(card, isNull);
      });

      test('saveFlashbackCard saves new card', () async {
        await db.saveMemo(createTestMemo(id: 'memo-1'));

        final card = FlashbackCard.create(memoId: 'memo-1');
        await db.saveFlashbackCard(card);

        final retrieved = await db.getFlashbackCard('memo-1');
        expect(retrieved, isNotNull);
        expect(retrieved!.memoId, 'memo-1');
      });

      test('saveFlashbackCard updates existing card', () async {
        await db.saveMemo(createTestMemo(id: 'memo-1'));

        final card = FlashbackCard.create(memoId: 'memo-1');
        await db.saveFlashbackCard(card);

        final updatedCard = card.copyWith(
          state: CardState.review,
          stability: 10.0,
          difficulty: 3.5,
        );
        await db.saveFlashbackCard(updatedCard);

        final retrieved = await db.getFlashbackCard('memo-1');
        expect(retrieved!.state, CardState.review);
        expect(retrieved.stability, 10.0);
        expect(retrieved.difficulty, 3.5);
      });

      test('deleteFlashbackCard removes card', () async {
        await db.saveMemo(createTestMemo(id: 'memo-1'));
        await db.saveFlashbackCard(FlashbackCard.create(memoId: 'memo-1'));

        await db.deleteFlashbackCard('memo-1');

        final retrieved = await db.getFlashbackCard('memo-1');
        expect(retrieved, isNull);
      });
    });

    group('Due cards operations', () {
      test('getDueCards returns cards due today or earlier', () async {
        final now = DateTime.now();
        final yesterday = now.subtract(const Duration(days: 1));
        final tomorrow = now.add(const Duration(days: 1));

        await db.saveMemo(createTestMemo(id: 'past'));
        await db.saveMemo(createTestMemo(id: 'today'));
        await db.saveMemo(createTestMemo(id: 'future'));

        await db.saveFlashbackCard(
          FlashbackCard.create(memoId: 'past').copyWith(due: yesterday),
        );
        await db.saveFlashbackCard(
          FlashbackCard.create(memoId: 'today').copyWith(due: now),
        );
        await db.saveFlashbackCard(
          FlashbackCard.create(memoId: 'future').copyWith(due: tomorrow),
        );

        final dueCards = await db.getDueCards(now);

        expect(dueCards.length, greaterThanOrEqualTo(2));
        final dueIds = dueCards.map((c) => c.memoId).toSet();
        expect(dueIds, contains('past'));
        expect(dueIds, contains('today'));
      });

      test('getDueCardMemoIds returns set of memo IDs', () async {
        final now = DateTime.now();
        final yesterday = now.subtract(const Duration(days: 1));

        await db.saveMemo(createTestMemo(id: 'memo-1'));
        await db.saveMemo(createTestMemo(id: 'memo-2'));

        await db.saveFlashbackCard(
          FlashbackCard.create(memoId: 'memo-1').copyWith(due: yesterday),
        );
        await db.saveFlashbackCard(
          FlashbackCard.create(memoId: 'memo-2').copyWith(due: yesterday),
        );

        final dueIds = await db.getDueCardMemoIds(now);

        expect(dueIds, contains('memo-1'));
        expect(dueIds, contains('memo-2'));
      });

      test('watchDueCards returns a stream', () async {
        final stream = db.watchDueCards(DateTime.now());
        expect(stream, isA<Stream<List<FlashbackCard>>>());

        // Get first emission
        final first = await stream.first;
        expect(first, isA<List<FlashbackCard>>());
      });
    });

    group('ReviewLog operations', () {
      test('saveReviewLog and getReviewLogs', () async {
        await db.saveMemo(createTestMemo(id: 'memo-1'));
        await db.saveFlashbackCard(FlashbackCard.create(memoId: 'memo-1'));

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

        await db.saveReviewLog(log);

        final logs = await db.getReviewLogs('memo-1');

        expect(logs, hasLength(1));
        expect(logs.first.rating, ReviewRating.good);
        expect(logs.first.stateBefore, CardState.newCard);
        expect(logs.first.stateAfter, CardState.learning);
      });

      test('getReviewLogs returns empty for no logs', () async {
        final logs = await db.getReviewLogs('no-logs');
        expect(logs, isEmpty);
      });

      test('multiple review logs are stored', () async {
        await db.saveMemo(createTestMemo(id: 'memo-1'));
        await db.saveFlashbackCard(FlashbackCard.create(memoId: 'memo-1'));

        for (int i = 0; i < 5; i++) {
          await db.saveReviewLog(
            ReviewLog(
              memoId: 'memo-1',
              reviewedAt: DateTime.now().add(Duration(days: i)),
              rating: ReviewRating.good,
              stateBefore: CardState.learning,
              stateAfter: CardState.review,
              elapsedDays: i,
              scheduledDays: i + 1,
              stability: 1.0 + i,
              difficulty: 5.0,
            ),
          );
        }

        final logs = await db.getReviewLogs('memo-1');

        expect(logs, hasLength(5));
      });
    });

    group('Integration with MemoRepository', () {
      test(
        'deleting memo should work independently of flashback card',
        () async {
          await db.saveMemo(createTestMemo(id: 'memo-1'));
          await db.saveFlashbackCard(FlashbackCard.create(memoId: 'memo-1'));

          // Delete memo
          await db.deleteMemo('memo-1');

          // Memo should be deleted
          final memo = await db.getMemoById('memo-1');
          expect(memo, isNull);

          // Card might still exist (depends on cascade settings)
          // This tests the current behavior
        },
      );
    });
  });
}
