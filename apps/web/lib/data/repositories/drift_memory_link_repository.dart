import 'package:synapse_core/synapse_core.dart';

import '../database/database.dart';

/// Implementation of MemoryLinkRepository using Drift/WASM for web
class DriftMemoryLinkRepository implements MemoryLinkRepository {
  final SynapseWebDatabase _db;
  final Logger _logger = Logger.db('DriftMemoryLinkRepository');

  DriftMemoryLinkRepository(this._db) {
    _logger.debug('Repository initialized');
  }

  // ===== 基本CRUD操作 =====

  @override
  Future<MemoryLink?> getById(String id) async {
    return _logger.measureAsync(
      'getById($id)',
      () => _db.getMemoryLinkById(id),
    );
  }

  @override
  Future<void> save(MemoryLink link) async {
    _logger.debug(
      'Saving link',
      data: {
        'id': link.id,
        'source': link.sourceMemoryId,
        'target': link.targetMemoryId,
        'type': link.relationType.name,
      },
    );
    return _logger.measureAsync('save', () => _db.saveMemoryLink(link));
  }

  @override
  Future<void> saveAll(List<MemoryLink> links) async {
    _logger.info('Bulk saving links', data: {'count': links.length});
    return _logger.measureAsync(
      'saveAll(${links.length})',
      () => _db.saveAllMemoryLinks(links),
    );
  }

  @override
  Future<void> delete(String id) async {
    _logger.info('Deleting link', data: {'id': id});
    return _logger.measureAsync('delete', () => _db.deleteMemoryLink(id));
  }

  // ===== グラフ探索 =====

  @override
  Future<List<MemoryLink>> getOutboundLinks(String memoryId) async {
    return _logger.measureAsync(
      'getOutboundLinks($memoryId)',
      () => _db.getOutboundMemoryLinks(memoryId),
    );
  }

  @override
  Future<List<MemoryLink>> getInboundLinks(String memoryId) async {
    return _logger.measureAsync(
      'getInboundLinks($memoryId)',
      () => _db.getInboundMemoryLinks(memoryId),
    );
  }

  @override
  Future<List<MemoryLink>> getAllLinksForMemory(String memoryId) async {
    return _logger.measureAsync(
      'getAllLinksForMemory($memoryId)',
      () => _db.getAllMemoryLinksForMemo(memoryId),
    );
  }

  @override
  Future<MemoryLink?> getLinkBetween(
    String sourceMemoryId,
    String targetMemoryId,
  ) async {
    return _logger.measureAsync(
      'getLinkBetween',
      () => _db.getMemoryLinkBetween(sourceMemoryId, targetMemoryId),
    );
  }

  @override
  Future<List<MemoryLink>> getByRelationType(
    LinkRelationType relationType,
  ) async {
    return _logger.measureAsync(
      'getByRelationType(${relationType.name})',
      () => _db.getMemoryLinksByRelationType(relationType),
    );
  }

  // ===== 関係強度 =====

  @override
  Future<List<MemoryLink>> getStrongLinks({double minStrength = 0.7}) async {
    return _logger.measureAsync(
      'getStrongLinks(min: $minStrength)',
      () => _db.getStrongMemoryLinks(minStrength: minStrength),
    );
  }

  @override
  Future<void> updateStrength(String id, double strength) async {
    _logger.debug(
      'Updating link strength',
      data: {'id': id, 'strength': strength},
    );
    return _logger.measureAsync(
      'updateStrength',
      () => _db.updateMemoryLinkStrength(id, strength),
    );
  }

  // ===== Knowledge Graph分析 =====

  @override
  Future<List<MemoryLink>> getLinksWithSharedEntities(
    int minSharedCount,
  ) async {
    _logger.debug(
      'Getting links with shared entities',
      data: {'minCount': minSharedCount},
    );
    // Filter locally since DB doesn't have direct method
    final allLinks = await _db.getStrongMemoryLinks(minStrength: 0);
    return allLinks
        .where((link) => (link.sharedEntities?.length ?? 0) >= minSharedCount)
        .toList();
  }

  @override
  Future<List<MemoryLink>> getContradictingLinks() async {
    return _logger.measureAsync(
      'getContradictingLinks',
      () => _db.getContradictingMemoryLinks(),
    );
  }

  // ===== 統計 =====

  @override
  Future<int> getCount() async {
    return _logger.measureAsync('getCount', () => _db.getMemoryLinkCount());
  }

  @override
  Future<Map<LinkRelationType, int>> getCountByRelationType() async {
    _logger.debug('Getting count by relation type');
    // Count locally since DB doesn't have direct method
    final allLinks = await _db.getStrongMemoryLinks(minStrength: 0);
    final counts = <LinkRelationType, int>{};
    for (final link in allLinks) {
      counts[link.relationType] = (counts[link.relationType] ?? 0) + 1;
    }
    return counts;
  }

  // ===== メンテナンス =====

  @override
  Future<int> deleteByMemoryId(String memoryId) async {
    _logger.info('Deleting links by memoryId', data: {'memoryId': memoryId});
    return _logger.measureAsync(
      'deleteByMemoryId',
      () => _db.deleteMemoryLinksByMemoryId(memoryId),
    );
  }

  @override
  Future<int> deleteOrphaned() async {
    _logger.info('Deleting orphaned links');
    // TODO: Implement when needed
    return 0;
  }
}
