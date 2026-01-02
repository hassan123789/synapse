import 'package:synapse_core/synapse_core.dart';
import '../database/database.dart';

/// Implementation of FlashbackCardRepository using drift/WASM for web
class DriftFlashbackCardRepository implements FlashbackCardRepository {
  final SynapseWebDatabase _db;
  final Logger _logger = Logger.db('DriftFlashbackCardRepository');

  DriftFlashbackCardRepository(this._db) {
    _logger.debug('FlashbackCard Repository (Web) initialized');
  }

  @override
  Future<FlashbackCard> getOrCreate(String memoId) async {
    return _logger.measureAsync(
      'getOrCreate($memoId)',
      () => _db.getOrCreateFlashbackCard(memoId),
    );
  }

  @override
  Future<FlashbackCard?> getById(String memoId) async {
    return _logger.measureAsync(
      'getById($memoId)',
      () => _db.getFlashbackCard(memoId),
    );
  }

  @override
  Future<List<FlashbackCard>> getDueCards(DateTime today) async {
    return _logger.measureAsync('getDueCards', () => _db.getDueCards(today));
  }

  @override
  Future<Set<String>> getDueMemoIds(DateTime today) async {
    return _logger.measureAsync(
      'getDueMemoIds',
      () => _db.getDueCardMemoIds(today),
    );
  }

  @override
  Future<void> save(FlashbackCard card) async {
    _logger.debug(
      'Saving flashback card',
      data: {
        'memoId': card.memoId,
        'state': card.state.name,
        'due': card.due.toIso8601String(),
      },
    );
    return _logger.measureAsync('save', () => _db.saveFlashbackCard(card));
  }

  @override
  Future<void> saveAll(List<FlashbackCard> cards) async {
    _logger.info('Bulk saving flashback cards', data: {'count': cards.length});
    for (final card in cards) {
      await _db.saveFlashbackCard(card);
    }
  }

  @override
  Future<void> delete(String memoId) async {
    _logger.info('Deleting flashback card', data: {'memoId': memoId});
    return _logger.measureAsync(
      'delete',
      () => _db.deleteFlashbackCard(memoId),
    );
  }

  @override
  Future<void> saveReviewLog(ReviewLog log) async {
    _logger.debug(
      'Saving review log',
      data: {'memoId': log.memoId, 'rating': log.rating.name},
    );
    return _logger.measureAsync('saveReviewLog', () => _db.saveReviewLog(log));
  }

  @override
  Future<List<ReviewLog>> getReviewLogs(String memoId) async {
    return _logger.measureAsync(
      'getReviewLogs($memoId)',
      () => _db.getReviewLogs(memoId),
    );
  }

  @override
  Future<int> getCardCount() async {
    final cards = await _db.getDueCards(DateTime(9999));
    return cards.length;
  }

  @override
  Future<Map<CardState, int>> getCardCountByState() async {
    final cards = await _db.getDueCards(DateTime(9999));
    final counts = <CardState, int>{};
    for (final state in CardState.values) {
      counts[state] = cards.where((c) => c.state == state).length;
    }
    return counts;
  }

  @override
  Future<List<FlashbackCard>> getCardsByState(CardState state) async {
    final cards = await _db.getDueCards(DateTime(9999));
    return cards.where((c) => c.state == state).toList();
  }

  @override
  Stream<List<FlashbackCard>> watchDueCards(DateTime today) {
    // TODO: Implement stream-based watching when needed
    _logger.debug('watchDueCards called - returning empty stream for now');
    return Stream.value([]);
  }
}
