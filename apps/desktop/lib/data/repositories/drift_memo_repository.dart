import 'package:synapse_core/synapse_core.dart';
import '../database/database.dart';

/// Implementation of MemoRepository using drift/SQLite
class DriftMemoRepository implements MemoRepository {
  final SynapseDatabase _db;

  DriftMemoRepository(this._db);

  @override
  Future<List<AIMemo>> getAll() => _db.getAllMemos();

  @override
  Future<List<AIMemo>> getPaginated({
    required int offset,
    required int limit,
    bool pinnedFirst = true,
  }) =>
      _db.getPaginatedMemos(
        offset: offset,
        limit: limit,
        pinnedFirst: pinnedFirst,
      );

  @override
  Future<AIMemo?> getById(String id) => _db.getMemoById(id);

  @override
  Future<List<AIMemo>> search(String query) => _db.searchMemos(query);

  @override
  Future<List<AIMemo>> getByTag(String tag) => _db.getMemosByTag(tag);

  @override
  Future<List<AIMemo>> getPinned() => _db.getPinnedMemos();

  @override
  Future<List<AIMemo>> getArchived() => _db.getArchivedMemos();

  @override
  Future<void> save(AIMemo memo) => _db.saveMemo(memo);

  @override
  Future<void> saveAll(List<AIMemo> memos) => _db.saveAllMemos(memos);

  @override
  Future<void> delete(String id) => _db.deleteMemo(id);

  @override
  Future<void> togglePin(String id) => _db.togglePin(id);

  @override
  Future<void> toggleArchive(String id) => _db.toggleArchive(id);

  @override
  Future<void> updateTags(String id, List<String> tags) =>
      _db.updateTags(id, tags);

  @override
  Future<void> updateColor(String id, MemoColor color) =>
      _db.updateColor(id, color);

  @override
  Future<bool> existsBySessionId(String sessionId) =>
      _db.existsBySessionId(sessionId);

  @override
  Future<List<String>> getAllTags() => _db.getAllTags();

  @override
  Stream<List<AIMemo>> watchAll() => _db.watchAllMemos();
}
