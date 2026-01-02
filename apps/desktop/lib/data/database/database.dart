import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:synapse_core/synapse_core.dart';

import 'tables.dart';

part 'database.g.dart';

@DriftDatabase(tables: [Memos, Tags, MemoTags])
class SynapseDatabase extends _$SynapseDatabase {
  SynapseDatabase() : super(_openConnection());

  /// Constructor for testing with custom executor
  SynapseDatabase.forTesting(super.e);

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

  /// Get paginated memos
  Future<List<AIMemo>> getPaginatedMemos({
    required int offset,
    required int limit,
    bool pinnedFirst = true,
  }) async {
    final query = select(memos)
      ..orderBy([
        if (pinnedFirst) (t) => OrderingTerm.desc(t.isPinned),
        (t) => OrderingTerm.desc(t.updatedAt),
      ])
      ..limit(limit, offset: offset);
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

  /// Search memos by query (FTS on title and messages)
  Future<List<AIMemo>> searchMemos(String query) async {
    final searchPattern = '%$query%';
    final q = select(memos)
      ..where(
        (t) => t.title.like(searchPattern) | t.messagesJson.like(searchPattern),
      )
      ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]);
    final rows = await q.get();
    return rows.map(_memoFromRow).toList();
  }

  /// Get memos by tag
  Future<List<AIMemo>> getMemosByTag(String tag) async {
    final searchPattern = '%"$tag"%';
    final query = select(memos)
      ..where((t) => t.tagsJson.like(searchPattern))
      ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]);
    final rows = await query.get();
    return rows.map(_memoFromRow).toList();
  }

  /// Check if memo exists by session ID
  Future<bool> existsBySessionId(String sessionId) async {
    final query = select(memos)..where((t) => t.sessionId.equals(sessionId));
    final row = await query.getSingleOrNull();
    return row != null;
  }

  /// Insert or update a memo
  Future<void> saveMemo(AIMemo memo) async {
    await into(memos).insertOnConflictUpdate(_memoToCompanion(memo));
  }

  /// Save multiple memos
  Future<void> saveAllMemos(List<AIMemo> memoList) async {
    await batch((batch) {
      batch.insertAllOnConflictUpdate(
        memos,
        memoList.map(_memoToCompanion).toList(),
      );
    });
  }

  /// Delete a memo
  Future<void> deleteMemo(String id) async {
    await (delete(memos)..where((t) => t.id.equals(id))).go();
  }

  /// Toggle pin status
  Future<void> togglePin(String id) async {
    await transaction(() async {
      final memo = await getMemoById(id);
      if (memo != null) {
        await (update(memos)..where((t) => t.id.equals(id))).write(
          MemosCompanion(
            isPinned: Value(!memo.isPinned),
            updatedAt: Value(DateTime.now()),
          ),
        );
      }
    });
  }

  /// Toggle archive status
  Future<void> toggleArchive(String id) async {
    await transaction(() async {
      final memo = await getMemoById(id);
      if (memo != null) {
        await (update(memos)..where((t) => t.id.equals(id))).write(
          MemosCompanion(
            isArchived: Value(!memo.isArchived),
            updatedAt: Value(DateTime.now()),
          ),
        );
      }
    });
  }

  /// Update tags
  Future<void> updateTags(String id, List<String> tagsList) async {
    await (update(memos)..where((t) => t.id.equals(id))).write(
      MemosCompanion(
        tagsJson: Value(jsonEncode(tagsList)),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  /// Update color
  Future<void> updateColor(String id, MemoColor color) async {
    await (update(memos)..where((t) => t.id.equals(id))).write(
      MemosCompanion(
        color: Value(color.name),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  /// Get all unique tags with counts
  Future<List<String>> getAllTags() async {
    final rows = await select(memos).get();
    final tagCounts = <String, int>{};

    for (final row in rows) {
      final tagsList = (jsonDecode(row.tagsJson) as List).cast<String>();
      for (final tag in tagsList) {
        tagCounts[tag] = (tagCounts[tag] ?? 0) + 1;
      }
    }

    // Sort by count descending
    final sortedTags = tagCounts.keys.toList()
      ..sort((a, b) => tagCounts[b]!.compareTo(tagCounts[a]!));

    return sortedTags;
  }

  /// Watch all memos as a stream
  Stream<List<AIMemo>> watchAllMemos() {
    final query = select(memos)
      ..orderBy([
        (t) => OrderingTerm.desc(t.isPinned),
        (t) => OrderingTerm.desc(t.updatedAt),
      ]);
    return query.watch().map((rows) => rows.map(_memoFromRow).toList());
  }

  /// Get memo count
  Future<int> getMemoCount() async {
    final countExp = memos.id.count();
    final query = selectOnly(memos)..addColumns([countExp]);
    final result = await query.getSingle();
    return result.read(countExp) ?? 0;
  }

  // ===== Helpers =====

  AIMemo _memoFromRow(Memo row) {
    final messagesJson = jsonDecode(row.messagesJson) as List;
    final messages = messagesJson.map((m) {
      final map = m as Map<String, dynamic>;
      return Message(
        role: MessageRole.values.firstWhere(
          (r) => r.name == map['role'],
          orElse: () => MessageRole.user,
        ),
        content: map['content'] as String,
        timestamp: map['timestamp'] != null
            ? DateTime.parse(map['timestamp'] as String)
            : null,
        model: map['model'] as String?,
      );
    }).toList();

    final tagsJson = jsonDecode(row.tagsJson) as List;

    return AIMemo(
      id: row.id,
      title: row.title,
      source: AISource(
        platform: AIPlatform.values.firstWhere(
          (p) => p.name == row.platform,
          orElse: () => AIPlatform.other,
        ),
        client: AIClient.values.firstWhere(
          (c) => c.name == row.client,
          orElse: () => AIClient.other,
        ),
        sessionId: row.sessionId,
        model: row.model,
        workspacePath: row.workspacePath,
      ),
      messages: messages,
      summary: row.summary,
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
    final messagesJson = memo.messages
        .map(
          (m) => {
            'role': m.role.name,
            'content': m.content,
            'timestamp': m.timestamp?.toIso8601String(),
            'model': m.model,
          },
        )
        .toList();

    return MemosCompanion(
      id: Value(memo.id),
      title: Value(memo.title),
      messagesJson: Value(jsonEncode(messagesJson)),
      summary: Value(memo.summary),
      platform: Value(memo.source.platform.name),
      client: Value(memo.source.client.name),
      sessionId: Value(memo.source.sessionId),
      model: Value(memo.source.model),
      workspacePath: Value(memo.source.workspacePath),
      createdAt: Value(memo.createdAt),
      updatedAt: Value(memo.updatedAt),
      capturedAt: Value(memo.capturedAt),
      tagsJson: Value(jsonEncode(memo.tags)),
      color: Value(memo.color.name),
      isPinned: Value(memo.isPinned),
      isArchived: Value(memo.isArchived),
      syncStatus: Value(memo.syncStatus.name),
    );
  }

  /// Delete all memos from database
  Future<int> deleteAllMemos() async {
    return await delete(memos).go();
  }

  /// Get database file path
  static Future<String> getDatabasePath() async {
    final dbFolder = await getApplicationSupportDirectory();
    return p.join(dbFolder.path, 'synapse.db');
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationSupportDirectory();
    final file = File(p.join(dbFolder.path, 'synapse.db'));
    return NativeDatabase.createInBackground(file);
  });
}
