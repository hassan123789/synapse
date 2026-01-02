import 'package:synapse_core/src/models/ai_memo.dart';

/// Abstract repository for AI memos
abstract class MemoRepository {
  /// Get all memos
  Future<List<AIMemo>> getAll();

  /// Get memos with pagination
  Future<List<AIMemo>> getPaginated({
    required int offset,
    required int limit,
    bool pinnedFirst = true,
  });

  /// Get a single memo by ID
  Future<AIMemo?> getById(String id);

  /// Search memos by query
  Future<List<AIMemo>> search(String query);

  /// Get memos by tag
  Future<List<AIMemo>> getByTag(String tag);

  /// Get pinned memos
  Future<List<AIMemo>> getPinned();

  /// Get archived memos
  Future<List<AIMemo>> getArchived();

  /// Save a memo (insert or update)
  Future<void> save(AIMemo memo);

  /// Save multiple memos
  Future<void> saveAll(List<AIMemo> memos);

  /// Delete a memo by ID
  Future<void> delete(String id);

  /// Toggle pin status
  Future<void> togglePin(String id);

  /// Toggle archive status
  Future<void> toggleArchive(String id);

  /// Update tags for a memo
  Future<void> updateTags(String id, List<String> tags);

  /// Update color for a memo
  Future<void> updateColor(String id, MemoColor color);

  /// Check if a memo exists by session ID
  Future<bool> existsBySessionId(String sessionId);

  /// Get all unique tags
  Future<List<String>> getAllTags();

  /// Watch for memo changes (returns a stream)
  Stream<List<AIMemo>> watchAll();
}
