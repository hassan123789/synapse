import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift/wasm.dart';
import 'package:synapse_core/synapse_core.dart';

import 'tables.dart';

part 'database.g.dart';

@DriftDatabase(tables: [Memos, Tags, MemoTags])
class SynapseWebDatabase extends _$SynapseWebDatabase {
  SynapseWebDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  // ===== Memo Operations =====

  /// Get all memos ordered by pinned first, then by updatedAt
  Future<List<AIMemo>> getAllMemos() async {
    final query = select(memos)
      ..orderBy([
        (t) => OrderingTerm.desc(t.isPinned),
        (t) => OrderingTerm.desc(t.updatedAt),
      ]);
    final rows = await query.get();
    return rows.map(_memoFromRow).toList();
  }

  /// Get a single memo by ID
  Future<AIMemo?> getMemoById(String id) async {
    final query = select(memos)..where((t) => t.id.equals(id));
    final row = await query.getSingleOrNull();
    return row != null ? _memoFromRow(row) : null;
  }

  /// Get pinned memos
  Future<List<AIMemo>> getPinnedMemos() async {
    final query = select(memos)
      ..where((t) => t.isPinned.equals(true))
      ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]);
    final rows = await query.get();
    return rows.map(_memoFromRow).toList();
  }

  /// Get archived memos
  Future<List<AIMemo>> getArchivedMemos() async {
    final query = select(memos)
      ..where((t) => t.isArchived.equals(true))
      ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]);
    final rows = await query.get();
    return rows.map(_memoFromRow).toList();
  }

  /// Search memos by query
  Future<List<AIMemo>> searchMemos(String query) async {
    final searchPattern = '%$query%';
    final q = select(memos)
      ..where(
        (t) => t.title.like(searchPattern) | t.messagesJson.like(searchPattern),
      )
      ..orderBy([
        (t) => OrderingTerm.desc(t.isPinned),
        (t) => OrderingTerm.desc(t.updatedAt),
      ]);
    final rows = await q.get();
    return rows.map(_memoFromRow).toList();
  }

  /// Get memos by tag
  Future<List<AIMemo>> getMemosByTag(String tagName) async {
    final tagQuery = select(tags)..where((t) => t.name.equals(tagName));
    final tag = await tagQuery.getSingleOrNull();
    if (tag == null) return [];

    final memoIdsQuery = select(memoTags)..where((t) => t.tagId.equals(tag.id));
    final memoTagRows = await memoIdsQuery.get();
    final memoIds = memoTagRows.map((t) => t.memoId).toList();

    if (memoIds.isEmpty) return [];

    final memosQuery = select(memos)
      ..where((t) => t.id.isIn(memoIds))
      ..orderBy([
        (t) => OrderingTerm.desc(t.isPinned),
        (t) => OrderingTerm.desc(t.updatedAt),
      ]);
    final rows = await memosQuery.get();
    return rows.map(_memoFromRow).toList();
  }

  /// Save or update a memo
  Future<void> saveMemo(AIMemo memo) async {
    await into(memos).insertOnConflictUpdate(_memoToCompanion(memo));
    await _syncTags(memo);
  }

  /// Save multiple memos in a batch (optimized tag sync)
  Future<void> saveAllMemos(List<AIMemo> memoList) async {
    await transaction(() async {
      // Insert all memos in batch
      await batch((batch) {
        batch.insertAllOnConflictUpdate(
          memos,
          memoList.map(_memoToCompanion).toList(),
        );
      });

      // Collect all unique tags and memo associations
      final allTags = <String>{};
      final memoTagAssociations = <String, List<String>>{};
      for (final memo in memoList) {
        allTags.addAll(memo.tags);
        memoTagAssociations[memo.id] = memo.tags;
      }

      // Delete existing associations for all memos in one query
      final memoIds = memoList.map((m) => m.id).toList();
      await (delete(memoTags)..where((t) => t.memoId.isIn(memoIds))).go();

      // Get or create tags in batch
      final tagIdMap = <String, int>{};
      for (final tagName in allTags) {
        final existingTag = await (select(
          tags,
        )..where((t) => t.name.equals(tagName))).getSingleOrNull();
        if (existingTag != null) {
          tagIdMap[tagName] = existingTag.id;
        } else {
          final id = await into(tags).insert(
            TagsCompanion.insert(name: tagName, usageCount: const Value(1)),
          );
          tagIdMap[tagName] = id;
        }
      }

      // Insert all memo-tag associations in batch
      await batch((batch) {
        for (final entry in memoTagAssociations.entries) {
          final memoId = entry.key;
          for (final tagName in entry.value) {
            final tagId = tagIdMap[tagName];
            if (tagId != null) {
              batch.insert(
                memoTags,
                MemoTagsCompanion.insert(memoId: memoId, tagId: tagId),
              );
            }
          }
        }
      });
    });
  }

  /// Delete a memo
  Future<void> deleteMemo(String id) async {
    // Delete tag associations
    await (delete(memoTags)..where((t) => t.memoId.equals(id))).go();
    // Delete memo
    await (delete(memos)..where((t) => t.id.equals(id))).go();
  }

  /// Update pin status
  Future<void> updatePinStatus(String id, bool isPinned) async {
    await (update(memos)..where((t) => t.id.equals(id))).write(
      MemosCompanion(isPinned: Value(isPinned)),
    );
  }

  /// Update archive status
  Future<void> updateArchiveStatus(String id, bool isArchived) async {
    await (update(memos)..where((t) => t.id.equals(id))).write(
      MemosCompanion(isArchived: Value(isArchived)),
    );
  }

  /// Watch all memos stream
  Stream<List<AIMemo>> watchAllMemos() {
    final query = select(memos)
      ..orderBy([
        (t) => OrderingTerm.desc(t.isPinned),
        (t) => OrderingTerm.desc(t.updatedAt),
      ]);
    return query.watch().map((rows) => rows.map(_memoFromRow).toList());
  }

  // ===== Tag Operations =====

  /// Get all tags
  Future<List<String>> getAllTags() async {
    final query = select(tags)
      ..orderBy([(t) => OrderingTerm.desc(t.usageCount)]);
    final rows = await query.get();
    return rows.map((t) => t.name).toList();
  }

  // ===== Private Helpers =====

  Future<void> _syncTags(AIMemo memo) async {
    // Delete existing associations
    await (delete(memoTags)..where((t) => t.memoId.equals(memo.id))).go();

    // Insert new associations
    for (final tagName in memo.tags) {
      // Get or create tag
      final existingTag = await (select(
        tags,
      )..where((t) => t.name.equals(tagName))).getSingleOrNull();
      int tagId;
      if (existingTag != null) {
        tagId = existingTag.id;
        await (update(tags)..where((t) => t.id.equals(tagId))).write(
          TagsCompanion(usageCount: Value(existingTag.usageCount + 1)),
        );
      } else {
        tagId = await into(tags).insert(
          TagsCompanion.insert(name: tagName, usageCount: const Value(1)),
        );
      }
      await into(
        memoTags,
      ).insert(MemoTagsCompanion.insert(memoId: memo.id, tagId: tagId));
    }
  }

  AIMemo _memoFromRow(Memo row) {
    final messagesJson = jsonDecode(row.messagesJson) as List;
    final messages = messagesJson
        .map((m) => Message.fromJson(m as Map<String, dynamic>))
        .toList();
    final tagsJson = jsonDecode(row.tagsJson) as List;

    return AIMemo(
      id: row.id,
      title: row.title,
      messages: messages,
      summary: row.summary,
      source: AISource(
        platform: AIPlatform.values.firstWhere(
          (p) => p.name == row.platform,
          orElse: () => AIPlatform.copilot,
        ),
        client: AIClient.values.firstWhere(
          (c) => c.name == row.client,
          orElse: () => AIClient.browser,
        ),
        sessionId: row.sessionId,
        model: row.model,
        workspacePath: row.workspacePath,
      ),
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
      capturedAt: row.capturedAt,
      tags: tagsJson.cast<String>(),
      color: MemoColor.values.firstWhere(
        (c) => c.name == row.color,
        orElse: () => MemoColor.none,
      ),
      isPinned: row.isPinned,
      isArchived: row.isArchived,
      syncStatus: SyncStatus.values.firstWhere(
        (s) => s.name == row.syncStatus,
        orElse: () => SyncStatus.local,
      ),
    );
  }

  MemosCompanion _memoToCompanion(AIMemo memo) {
    return MemosCompanion.insert(
      id: memo.id,
      title: memo.title,
      messagesJson: jsonEncode(memo.messages.map((m) => m.toJson()).toList()),
      summary: Value(memo.summary),
      platform: memo.source.platform.name,
      client: memo.source.client.name,
      sessionId: Value(memo.source.sessionId),
      model: Value(memo.source.model),
      workspacePath: Value(memo.source.workspacePath),
      createdAt: memo.createdAt,
      updatedAt: memo.updatedAt,
      capturedAt: memo.capturedAt,
      tagsJson: Value(jsonEncode(memo.tags)),
      color: Value(memo.color.name),
      isPinned: Value(memo.isPinned),
      isArchived: Value(memo.isArchived),
      syncStatus: Value(memo.syncStatus.name),
    );
  }
}

/// Open WASM-based connection for web
QueryExecutor _openConnection() {
  return DatabaseConnection.delayed(
    Future(() async {
      final result = await WasmDatabase.open(
        databaseName: 'synapse_db',
        sqlite3Uri: Uri.parse('sqlite3.wasm'),
        driftWorkerUri: Uri.parse('drift_worker.js'),
      );

      if (result.missingFeatures.isNotEmpty) {
        Logger.db('Database').warning(
          'Missing web features',
          data: {'features': result.missingFeatures.toString()},
        );
      }

      return result.resolvedExecutor;
    }),
  );
}
