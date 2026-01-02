import 'package:synapse_core/src/models/flashback_card.dart';

/// Abstract repository for Flashback cards (FSRS-6 spaced repetition)
abstract class FlashbackCardRepository {
  /// Get or create a flashback card for a memo
  /// If the card doesn't exist, creates a new one with default values
  Future<FlashbackCard> getOrCreate(String memoId);

  /// Get a flashback card by memo ID
  Future<FlashbackCard?> getById(String memoId);

  /// Get all cards that are due for review (due date <= today)
  Future<List<FlashbackCard>> getDueCards(DateTime today);

  /// Get memo IDs of all due cards
  Future<Set<String>> getDueMemoIds(DateTime today);

  /// Save a flashback card (insert or update)
  Future<void> save(FlashbackCard card);

  /// Save multiple flashback cards
  Future<void> saveAll(List<FlashbackCard> cards);

  /// Delete a flashback card
  Future<void> delete(String memoId);

  /// Save a review log entry
  Future<void> saveReviewLog(ReviewLog log);

  /// Get review logs for a specific memo
  Future<List<ReviewLog>> getReviewLogs(String memoId);

  /// Get total count of cards
  Future<int> getCardCount();

  /// Get count of cards by state
  Future<Map<CardState, int>> getCardCountByState();

  /// Get cards by state
  Future<List<FlashbackCard>> getCardsByState(CardState state);

  /// Watch for card changes (optional for providers)
  Stream<List<FlashbackCard>> watchDueCards(DateTime today);
}
