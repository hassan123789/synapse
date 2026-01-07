import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:synapse_core/synapse_core.dart';

import 'tables.dart';

part 'database.g.dart';

@DriftDatabase(
  tables: [
    Memos,
    Tags,
    MemoTags,
    FlashbackCards,
    ReviewLogs,
    // Memory Agent tables
    MemoryFacts,
    MemoryEmbeddings,
    MemoryLinks,
    MemoryEntities,
  ],
)
class SynapseDatabase extends _$SynapseDatabase {
  SynapseDatabase() : super(_openConnection());

  /// Constructor for testing with custom executor
  SynapseDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
    },
    onUpgrade: (Migrator m, int from, int to) async {
      if (from < 2) {
        // Add FlashbackCards and ReviewLogs tables
        await m.createTable(flashbackCards);
        await m.createTable(reviewLogs);
      }
      if (from < 3) {
        // Add AI summary columns to memos using raw SQL
        await customStatement(
          'ALTER TABLE memos ADD COLUMN is_summary_generated INTEGER NOT NULL DEFAULT 0',
        );
        await customStatement(
          'ALTER TABLE memos ADD COLUMN summary_generated_at INTEGER',
        );
      }
      if (from < 4) {
        // Add Memory Agent tables
        await m.createTable(memoryFacts);
        await m.createTable(memoryEmbeddings);
        await m.createTable(memoryLinks);
        await m.createTable(memoryEntities);
      }
    },
  );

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
      isSummaryGenerated: row.isSummaryGenerated,
      summaryGeneratedAt: row.summaryGeneratedAt,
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
      isSummaryGenerated: Value(memo.isSummaryGenerated),
      summaryGeneratedAt: Value(memo.summaryGeneratedAt),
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

  /// Upsert (insert or update) a memo
  Future<void> upsertMemo(AIMemo memo) async {
    await into(memos).insertOnConflictUpdate(_memoToCompanion(memo));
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

  // ===== Flashback Card Operations =====

  /// Get or create a flashback card for a memo
  Future<FlashbackCard> getOrCreateFlashbackCard(String memoId) async {
    final query = select(flashbackCards)..where((t) => t.memoId.equals(memoId));
    final existing = await query.getSingleOrNull();

    if (existing != null) {
      return _flashbackCardFromRow(existing);
    }

    // Create new card
    final card = FlashbackCard.create(memoId: memoId);
    await into(flashbackCards).insert(_flashbackCardToCompanion(card));
    return card;
  }

  /// Get flashback card by memo ID
  Future<FlashbackCard?> getFlashbackCard(String memoId) async {
    final query = select(flashbackCards)..where((t) => t.memoId.equals(memoId));
    final row = await query.getSingleOrNull();
    return row != null ? _flashbackCardFromRow(row) : null;
  }

  /// Get all cards due today or earlier
  Future<List<FlashbackCard>> getDueCards(DateTime today) async {
    final endOfDay = DateTime(today.year, today.month, today.day, 23, 59, 59);
    final query = select(flashbackCards)
      ..where((t) => t.due.isSmallerOrEqualValue(endOfDay))
      ..orderBy([(t) => OrderingTerm.asc(t.due)]);
    final rows = await query.get();
    return rows.map(_flashbackCardFromRow).toList();
  }

  /// Watch all cards due today or earlier (stream)
  Stream<List<FlashbackCard>> watchDueCards(DateTime today) {
    final endOfDay = DateTime(today.year, today.month, today.day, 23, 59, 59);
    final query = select(flashbackCards)
      ..where((t) => t.due.isSmallerOrEqualValue(endOfDay))
      ..orderBy([(t) => OrderingTerm.asc(t.due)]);
    return query.watch().map(
      (rows) => rows.map(_flashbackCardFromRow).toList(),
    );
  }

  /// Get memo IDs of due cards
  Future<Set<String>> getDueCardMemoIds(DateTime today) async {
    final cards = await getDueCards(today);
    return cards.map((c) => c.memoId).toSet();
  }

  /// Save/update a flashback card
  Future<void> saveFlashbackCard(FlashbackCard card) async {
    await into(
      flashbackCards,
    ).insertOnConflictUpdate(_flashbackCardToCompanion(card));
  }

  /// Save review log
  Future<void> saveReviewLog(ReviewLog log) async {
    await into(reviewLogs).insert(
      ReviewLogsCompanion.insert(
        memoId: log.memoId,
        reviewedAt: log.reviewedAt,
        rating: log.rating.value,
        stateBefore: log.stateBefore.name,
        stateAfter: log.stateAfter.name,
        elapsedDays: Value(log.elapsedDays),
        scheduledDays: Value(log.scheduledDays),
        stability: Value(log.stability),
        difficulty: Value(log.difficulty),
      ),
    );
  }

  /// Get review logs for a memo
  Future<List<ReviewLog>> getReviewLogs(String memoId) async {
    final query = select(reviewLogs)
      ..where((t) => t.memoId.equals(memoId))
      ..orderBy([(t) => OrderingTerm.desc(t.reviewedAt)]);
    final rows = await query.get();
    return rows.map(_reviewLogFromRow).toList();
  }

  /// Delete flashback card
  Future<void> deleteFlashbackCard(String memoId) async {
    await (delete(flashbackCards)..where((t) => t.memoId.equals(memoId))).go();
  }

  // ===== Flashback Helpers =====

  FlashbackCard _flashbackCardFromRow(FlashbackCardEntry row) {
    return FlashbackCard(
      memoId: row.memoId,
      due: row.due,
      stability: row.stability,
      difficulty: row.difficulty,
      elapsedDays: row.elapsedDays,
      scheduledDays: row.scheduledDays,
      reps: row.reps,
      lapses: row.lapses,
      state: CardState.values.firstWhere(
        (s) => s.name == row.state,
        orElse: () => CardState.newCard,
      ),
      lastReview: row.lastReview,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }

  FlashbackCardsCompanion _flashbackCardToCompanion(FlashbackCard card) {
    return FlashbackCardsCompanion(
      memoId: Value(card.memoId),
      due: Value(card.due),
      stability: Value(card.stability),
      difficulty: Value(card.difficulty),
      elapsedDays: Value(card.elapsedDays),
      scheduledDays: Value(card.scheduledDays),
      reps: Value(card.reps),
      lapses: Value(card.lapses),
      state: Value(card.state.name),
      lastReview: Value(card.lastReview),
      createdAt: Value(card.createdAt),
      updatedAt: Value(card.updatedAt),
    );
  }

  ReviewLog _reviewLogFromRow(ReviewLogEntry row) {
    return ReviewLog(
      memoId: row.memoId,
      reviewedAt: row.reviewedAt,
      rating: ReviewRating.values.firstWhere(
        (r) => r.value == row.rating,
        orElse: () => ReviewRating.good,
      ),
      stateBefore: CardState.values.firstWhere(
        (s) => s.name == row.stateBefore,
        orElse: () => CardState.newCard,
      ),
      stateAfter: CardState.values.firstWhere(
        (s) => s.name == row.stateAfter,
        orElse: () => CardState.newCard,
      ),
      elapsedDays: row.elapsedDays,
      scheduledDays: row.scheduledDays,
      stability: row.stability,
      difficulty: row.difficulty,
    );
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationSupportDirectory();
    final file = File(p.join(dbFolder.path, 'synapse.db'));
    return NativeDatabase.createInBackground(file);
  });
}
