import 'package:synapse_core/synapse_core.dart';

import '../database/database.dart';

/// Implementation of MemoryEntityRepository using Drift/WASM for web
class DriftMemoryEntityRepository implements MemoryEntityRepository {
  final SynapseWebDatabase _db;
  final Logger _logger = Logger.db('DriftMemoryEntityRepository');

  DriftMemoryEntityRepository(this._db) {
    _logger.debug('Repository initialized');
  }

  // ===== 基本CRUD操作 =====

  @override
  Future<List<MemoryEntity>> getAll() async {
    return _logger.measureAsync('getAll', () => _db.getAllMemoryEntities());
  }

  @override
  Future<MemoryEntity?> getById(String id) async {
    return _logger.measureAsync(
      'getById($id)',
      () => _db.getMemoryEntityById(id),
    );
  }

  @override
  Future<MemoryEntity?> getByName(String name, EntityType type) async {
    return _logger.measureAsync(
      'getByName($name, ${type.name})',
      () => _db.getMemoryEntityByName(name, type),
    );
  }

  @override
  Future<void> save(MemoryEntity entity) async {
    _logger.debug(
      'Saving entity',
      data: {'id': entity.id, 'name': entity.name, 'type': entity.type.name},
    );
    return _logger.measureAsync('save', () => _db.saveMemoryEntity(entity));
  }

  @override
  Future<void> saveAll(List<MemoryEntity> entities) async {
    _logger.info('Bulk saving entities', data: {'count': entities.length});
    return _logger.measureAsync(
      'saveAll(${entities.length})',
      () => _db.saveAllMemoryEntities(entities),
    );
  }

  @override
  Future<void> delete(String id) async {
    _logger.info('Deleting entity', data: {'id': id});
    return _logger.measureAsync('delete', () => _db.deleteMemoryEntity(id));
  }

  // ===== 検索 =====

  @override
  Future<List<MemoryEntity>> getByType(EntityType type) async {
    return _logger.measureAsync(
      'getByType(${type.name})',
      () => _db.getMemoryEntitiesByType(type),
    );
  }

  @override
  Future<List<MemoryEntity>> getByMemoryId(String memoryId) async {
    return _logger.measureAsync(
      'getByMemoryId($memoryId)',
      () => _db.getMemoryEntitiesByMemoryId(memoryId),
    );
  }

  @override
  Future<List<MemoryEntity>> search(String query) async {
    _logger.debug('Searching entities', data: {'query': query});
    return _logger.measureAsync(
      'search',
      () => _db.searchMemoryEntities(query),
    );
  }

  // ===== メモとの関連付け =====

  @override
  Future<void> addMemoryId(String entityId, String memoryId) async {
    _logger.debug(
      'Adding memoryId to entity',
      data: {'entityId': entityId, 'memoryId': memoryId},
    );
    return _logger.measureAsync(
      'addMemoryId',
      () => _db.addMemoryIdToEntity(entityId, memoryId),
    );
  }

  @override
  Future<void> removeMemoryId(String entityId, String memoryId) async {
    _logger.debug(
      'Removing memoryId from entity',
      data: {'entityId': entityId, 'memoryId': memoryId},
    );
    // Get entity, remove memoryId, save back
    final entity = await _db.getMemoryEntityById(entityId);
    if (entity != null) {
      final updatedIds = entity.memoryIds
          .where((id) => id != memoryId)
          .toList();
      final updated = entity.copyWith(memoryIds: updatedIds);
      await _db.saveMemoryEntity(updated);
    }
  }

  @override
  Future<void> incrementMentionCount(String entityId) async {
    return _logger.measureAsync(
      'incrementMentionCount',
      () => _db.incrementEntityMentionCount(entityId),
    );
  }

  // ===== トピック分析 =====

  @override
  Future<List<MemoryEntity>> getMostMentioned({int limit = 10}) async {
    return _logger.measureAsync(
      'getMostMentioned(limit: $limit)',
      () => _db.getMostMentionedEntities(limit: limit),
    );
  }

  @override
  Future<List<MemoryEntity>> getRecentlyMentioned({
    int limit = 10,
    Duration? within,
  }) async {
    return _logger.measureAsync(
      'getRecentlyMentioned(limit: $limit)',
      () => _db.getRecentlyMentionedEntities(limit: limit, within: within),
    );
  }

  @override
  Future<List<MemoryEntity>> getSharedEntities(List<String> memoryIds) async {
    _logger.debug(
      'Getting shared entities',
      data: {'memoryCount': memoryIds.length},
    );
    // Get all entities and filter for those appearing in multiple memos
    final allEntities = await _db.getAllMemoryEntities();
    return allEntities.where((entity) {
      final matchCount = memoryIds
          .where((id) => entity.memoryIds.contains(id))
          .length;
      return matchCount >= 2;
    }).toList();
  }

  // ===== 統計 =====

  @override
  Future<int> getCount() async {
    return _logger.measureAsync('getCount', () => _db.getMemoryEntityCount());
  }

  @override
  Future<Map<EntityType, int>> getCountByType() async {
    _logger.debug('Getting count by type');
    final allEntities = await _db.getAllMemoryEntities();
    final counts = <EntityType, int>{};
    for (final entity in allEntities) {
      counts[entity.type] = (counts[entity.type] ?? 0) + 1;
    }
    return counts;
  }

  // ===== メンテナンス =====

  @override
  Future<int> deleteUnused() async {
    _logger.info('Deleting unused entities');
    return _logger.measureAsync(
      'deleteUnused',
      () => _db.deleteUnusedMemoryEntities(),
    );
  }

  // ===== Stream =====

  @override
  Stream<List<MemoryEntity>> watchAll() {
    _logger.debug('Starting entity watch stream');
    return _db.watchAllMemoryEntities();
  }
}
