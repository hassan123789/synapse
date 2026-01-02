import 'package:synapse_core/synapse_core.dart';
import '../database/database.dart';

/// Implementation of MemoRepository using drift/WASM for web
class DriftMemoRepository implements MemoRepository {
  final SynapseWebDatabase _db;
  final Logger _logger = Logger.db('DriftMemoRepository');

  DriftMemoRepository(this._db) {
    _logger.debug('Web repository initialized');
  }

  @override
  Future<List<AIMemo>> getAll() async {
    return _logger.measureAsync('getAll', () => _db.getAllMemos());
  }

  @override
  Future<List<AIMemo>> getPaginated({
    required int offset,
    required int limit,
    bool pinnedFirst = true,
  }) async {
    // Web version uses simple getAll for now
    final all = await getAll();
    return all.skip(offset).take(limit).toList();
  }

  @override
  Future<AIMemo?> getById(String id) async {
    return _logger.measureAsync('getById($id)', () => _db.getMemoById(id));
  }

  @override
  Future<List<AIMemo>> search(String query) async {
    _logger.debug('Searching memos', data: {'query': query});
    return _logger.measureAsync('search', () => _db.searchMemos(query));
  }

  @override
  Future<List<AIMemo>> getByTag(String tag) async {
    return _logger.measureAsync('getByTag($tag)', () => _db.getMemosByTag(tag));
  }

  @override
  Future<List<AIMemo>> getPinned() async {
    return _logger.measureAsync('getPinned', () => _db.getPinnedMemos());
  }

  @override
  Future<List<AIMemo>> getArchived() async {
    return _logger.measureAsync('getArchived', () => _db.getArchivedMemos());
  }

  @override
  Future<void> save(AIMemo memo) async {
    _logger.debug(
      'Saving memo',
      data: {
        'id': memo.id,
        'title': memo.title,
        'platform': memo.source.platform.name,
      },
    );
    return _logger.measureAsync('save', () => _db.saveMemo(memo));
  }

  @override
  Future<void> saveAll(List<AIMemo> memos) async {
    _logger.info('Bulk saving memos', data: {'count': memos.length});
    return _logger.measureAsync(
      'saveAll(${memos.length})',
      () => _db.saveAllMemos(memos),
    );
  }

  @override
  Future<void> delete(String id) async {
    _logger.info('Deleting memo', data: {'id': id});
    return _logger.measureAsync('delete', () => _db.deleteMemo(id));
  }

  @override
  Future<List<String>> getAllTags() async {
    return _logger.measureAsync('getAllTags', () => _db.getAllTags());
  }

  @override
  Future<void> togglePin(String id) async {
    _logger.debug('Toggling pin', data: {'id': id});
    final memo = await _db.getMemoById(id);
    if (memo != null) {
      await _db.updatePinStatus(id, !memo.isPinned);
    }
  }

  @override
  Future<void> toggleArchive(String id) async {
    _logger.debug('Toggling archive', data: {'id': id});
    final memo = await _db.getMemoById(id);
    if (memo != null) {
      await _db.updateArchiveStatus(id, !memo.isArchived);
    }
  }

  @override
  Future<void> updateTags(String id, List<String> tags) async {
    _logger.debug('Updating tags', data: {'id': id, 'tags': tags});
    final memo = await _db.getMemoById(id);
    if (memo != null) {
      final updated = memo.copyWith(tags: tags);
      await _db.saveMemo(updated);
    }
  }

  @override
  Future<void> updateColor(String id, MemoColor color) async {
    _logger.debug('Updating color', data: {'id': id, 'color': color.name});
    final memo = await _db.getMemoById(id);
    if (memo != null) {
      final updated = memo.copyWith(color: color);
      await _db.saveMemo(updated);
    }
  }

  @override
  Future<bool> existsBySessionId(String sessionId) async {
    return _logger.measureAsync('existsBySessionId', () async {
      final memos = await _db.getAllMemos();
      return memos.any((m) => m.source.sessionId == sessionId);
    });
  }

  @override
  Stream<List<AIMemo>> watchAll() {
    _logger.debug('Subscribing to memo stream');
    return _db.watchAllMemos();
  }
}
