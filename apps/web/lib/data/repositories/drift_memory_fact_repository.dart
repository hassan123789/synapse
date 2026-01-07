import 'package:synapse_core/synapse_core.dart';

import '../database/database.dart';

/// Implementation of MemoryFactRepository using Drift/WASM for web
class DriftMemoryFactRepository implements MemoryFactRepository {
  final SynapseWebDatabase _db;
  final Logger _logger = Logger.db('DriftMemoryFactRepository');

  DriftMemoryFactRepository(this._db) {
    _logger.debug('Repository initialized');
  }

  // ===== 基本CRUD操作 =====

  @override
  Future<List<MemoryFact>> getAll() async {
    return _logger.measureAsync('getAll', () => _db.getAllMemoryFacts());
  }

  @override
  Future<MemoryFact?> getById(String id) async {
    return _logger.measureAsync(
      'getById($id)',
      () => _db.getMemoryFactById(id),
    );
  }

  @override
  Future<void> save(MemoryFact fact) async {
    _logger.debug(
      'Saving fact',
      data: {'id': fact.id, 'category': fact.category.name},
    );
    return _logger.measureAsync('save', () => _db.saveMemoryFact(fact));
  }

  @override
  Future<void> saveAll(List<MemoryFact> facts) async {
    _logger.info('Bulk saving facts', data: {'count': facts.length});
    return _logger.measureAsync(
      'saveAll(${facts.length})',
      () => _db.saveAllMemoryFacts(facts),
    );
  }

  @override
  Future<void> delete(String id) async {
    _logger.info('Deleting fact', data: {'id': id});
    return _logger.measureAsync('delete', () => _db.deleteMemoryFact(id));
  }

  // ===== フィルタリング =====

  @override
  Future<List<MemoryFact>> getByCategory(FactCategory category) async {
    return _logger.measureAsync(
      'getByCategory(${category.name})',
      () => _db.getMemoryFactsByCategory(category),
    );
  }

  @override
  Future<List<MemoryFact>> getBySourceMemoryId(String memoryId) async {
    return _logger.measureAsync(
      'getBySourceMemoryId($memoryId)',
      () => _db.getMemoryFactsBySourceMemoId(memoryId),
    );
  }

  @override
  Future<List<MemoryFact>> getVerified() async {
    return _logger.measureAsync(
      'getVerified',
      () => _db.getVerifiedMemoryFacts(),
    );
  }

  @override
  Future<List<MemoryFact>> getActive() async {
    return _logger.measureAsync('getActive', () => _db.getActiveMemoryFacts());
  }

  @override
  Future<List<MemoryFact>> getNonSensitive() async {
    // Filter locally since DB doesn't have direct method
    final all = await _db.getActiveMemoryFacts();
    return all.where((f) => !f.isSensitive).toList();
  }

  @override
  Future<bool> hasFactsFromSource(String sourceMemoryId) async {
    final facts = await getBySourceMemoryId(sourceMemoryId);
    return facts.isNotEmpty;
  }

  @override
  Future<void> deleteBySourceMemoryId(String sourceMemoryId) async {
    _logger.info(
      'Deleting facts by source',
      data: {'sourceMemoryId': sourceMemoryId},
    );
    final facts = await getBySourceMemoryId(sourceMemoryId);
    for (final fact in facts) {
      await delete(fact.id);
    }
    _logger.debug(
      'Deleted facts from source',
      data: {'count': facts.length, 'sourceMemoryId': sourceMemoryId},
    );
  }

  // ===== 検索 =====

  @override
  Future<List<MemoryFact>> search(String query) async {
    _logger.debug('Searching facts', data: {'query': query});
    return _logger.measureAsync('search', () => _db.searchMemoryFacts(query));
  }

  // ===== 更新操作 =====

  @override
  Future<void> updateVerified(String id, {required bool isVerified}) async {
    _logger.debug(
      'Updating verified status',
      data: {'id': id, 'isVerified': isVerified},
    );
    return _logger.measureAsync(
      'updateVerified',
      () => _db.updateMemoryFactVerified(id, isVerified: isVerified),
    );
  }

  @override
  Future<void> updateArchived(String id, {required bool isArchived}) async {
    _logger.debug(
      'Updating archived status',
      data: {'id': id, 'isArchived': isArchived},
    );
    return _logger.measureAsync(
      'updateArchived',
      () => _db.updateMemoryFactArchived(id, isArchived: isArchived),
    );
  }

  @override
  Future<void> updateImportanceScore(String id, double score) async {
    _logger.debug(
      'Updating importance score',
      data: {'id': id, 'score': score},
    );
    return _logger.measureAsync(
      'updateImportanceScore',
      () => _db.updateMemoryFactImportanceScore(id, score),
    );
  }

  @override
  Future<void> touchLastAccessed(String id) async {
    return _logger.measureAsync(
      'touchLastAccessed',
      () => _db.touchMemoryFactLastAccessed(id),
    );
  }

  // ===== 統計 =====

  @override
  Future<int> getCount() async {
    return _logger.measureAsync('getCount', () => _db.getMemoryFactCount());
  }

  @override
  Future<Map<FactCategory, int>> getCountByCategory() async {
    return _logger.measureAsync(
      'getCountByCategory',
      () => _db.getMemoryFactCountByCategory(),
    );
  }

  // ===== Stream =====

  @override
  Stream<List<MemoryFact>> watchAll() {
    _logger.debug('Starting fact watch stream');
    return _db.watchAllMemoryFacts();
  }

  @override
  Stream<List<MemoryFact>> watchByCategory(FactCategory category) {
    _logger.debug(
      'Starting category watch stream',
      data: {'category': category.name},
    );
    return _db.watchMemoryFactsByCategory(category);
  }
}
