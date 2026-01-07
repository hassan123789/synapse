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

  // ===== Memory Fact Operations =====

  /// Get all memory facts
  Future<List<MemoryFact>> getAllMemoryFacts() async {
    final query = select(memoryFacts)
      ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]);
    final rows = await query.get();
    return rows.map(_memoryFactFromRow).toList();
  }

  /// Get memory fact by ID
  Future<MemoryFact?> getMemoryFactById(String id) async {
    final query = select(memoryFacts)..where((t) => t.id.equals(id));
    final row = await query.getSingleOrNull();
    return row != null ? _memoryFactFromRow(row) : null;
  }

  /// Get memory facts by category
  Future<List<MemoryFact>> getMemoryFactsByCategory(
    FactCategory category,
  ) async {
    final query = select(memoryFacts)
      ..where((t) => t.category.equals(category.name))
      ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]);
    final rows = await query.get();
    return rows.map(_memoryFactFromRow).toList();
  }

  /// Get memory facts by source memo ID
  Future<List<MemoryFact>> getMemoryFactsBySourceMemoId(String memoId) async {
    final query = select(memoryFacts)
      ..where((t) => t.sourceMemoryId.equals(memoId))
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
    final rows = await query.get();
    return rows.map(_memoryFactFromRow).toList();
  }

  /// Get verified memory facts
  Future<List<MemoryFact>> getVerifiedMemoryFacts() async {
    final query = select(memoryFacts)
      ..where((t) => t.isVerified.equals(true))
      ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]);
    final rows = await query.get();
    return rows.map(_memoryFactFromRow).toList();
  }

  /// Get active (non-archived) memory facts
  Future<List<MemoryFact>> getActiveMemoryFacts() async {
    final query = select(memoryFacts)
      ..where((t) => t.isArchived.equals(false))
      ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]);
    final rows = await query.get();
    return rows.map(_memoryFactFromRow).toList();
  }

  /// Search memory facts by content
  Future<List<MemoryFact>> searchMemoryFacts(String query) async {
    final searchPattern = '%$query%';
    final q = select(memoryFacts)
      ..where((t) => t.content.like(searchPattern))
      ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]);
    final rows = await q.get();
    return rows.map(_memoryFactFromRow).toList();
  }

  /// Save memory fact
  Future<void> saveMemoryFact(MemoryFact fact) async {
    await into(
      memoryFacts,
    ).insertOnConflictUpdate(_memoryFactToCompanion(fact));
  }

  /// Save multiple memory facts
  Future<void> saveAllMemoryFacts(List<MemoryFact> facts) async {
    await batch((batch) {
      batch.insertAllOnConflictUpdate(
        memoryFacts,
        facts.map(_memoryFactToCompanion).toList(),
      );
    });
  }

  /// Delete memory fact
  Future<void> deleteMemoryFact(String id) async {
    await (delete(memoryFacts)..where((t) => t.id.equals(id))).go();
  }

  /// Update verified status
  Future<void> updateMemoryFactVerified(
    String id, {
    required bool isVerified,
  }) async {
    await (update(memoryFacts)..where((t) => t.id.equals(id))).write(
      MemoryFactsCompanion(
        isVerified: Value(isVerified),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  /// Update archived status
  Future<void> updateMemoryFactArchived(
    String id, {
    required bool isArchived,
  }) async {
    await (update(memoryFacts)..where((t) => t.id.equals(id))).write(
      MemoryFactsCompanion(
        isArchived: Value(isArchived),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  /// Update importance score
  Future<void> updateMemoryFactImportanceScore(String id, double score) async {
    await (update(memoryFacts)..where((t) => t.id.equals(id))).write(
      MemoryFactsCompanion(
        importanceScore: Value(score),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  /// Update last accessed time
  Future<void> touchMemoryFactLastAccessed(String id) async {
    await (update(memoryFacts)..where((t) => t.id.equals(id))).write(
      MemoryFactsCompanion(lastAccessedAt: Value(DateTime.now())),
    );
  }

  /// Get memory fact count
  Future<int> getMemoryFactCount() async {
    final countExp = memoryFacts.id.count();
    final query = selectOnly(memoryFacts)..addColumns([countExp]);
    final result = await query.getSingle();
    return result.read(countExp) ?? 0;
  }

  /// Get count by category
  Future<Map<FactCategory, int>> getMemoryFactCountByCategory() async {
    final rows = await select(memoryFacts).get();
    final counts = <FactCategory, int>{};
    for (final row in rows) {
      final category = FactCategory.values.firstWhere(
        (c) => c.name == row.category,
        orElse: () => FactCategory.other,
      );
      counts[category] = (counts[category] ?? 0) + 1;
    }
    return counts;
  }

  /// Watch all memory facts
  Stream<List<MemoryFact>> watchAllMemoryFacts() {
    final query = select(memoryFacts)
      ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]);
    return query.watch().map((rows) => rows.map(_memoryFactFromRow).toList());
  }

  /// Watch memory facts by category
  Stream<List<MemoryFact>> watchMemoryFactsByCategory(FactCategory category) {
    final query = select(memoryFacts)
      ..where((t) => t.category.equals(category.name))
      ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]);
    return query.watch().map((rows) => rows.map(_memoryFactFromRow).toList());
  }

  // ===== Memory Fact Helpers =====

  MemoryFact _memoryFactFromRow(MemoryFactEntry row) {
    return MemoryFact(
      id: row.id,
      content: row.content,
      category: FactCategory.values.firstWhere(
        (c) => c.name == row.category,
        orElse: () => FactCategory.other,
      ),
      confidence: row.confidence,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
      sourceMemoryId: row.sourceMemoryId,
      sourceText: row.sourceText,
      isVerified: row.isVerified,
      importanceScore: row.importanceScore,
      lastAccessedAt: row.lastAccessedAt,
      isSensitive: row.isSensitive,
      isArchived: row.isArchived,
    );
  }

  MemoryFactsCompanion _memoryFactToCompanion(MemoryFact fact) {
    return MemoryFactsCompanion(
      id: Value(fact.id),
      content: Value(fact.content),
      category: Value(fact.category.name),
      confidence: Value(fact.confidence),
      createdAt: Value(fact.createdAt),
      updatedAt: Value(fact.updatedAt),
      sourceMemoryId: Value(fact.sourceMemoryId),
      sourceText: Value(fact.sourceText),
      isVerified: Value(fact.isVerified),
      importanceScore: Value(fact.importanceScore),
      lastAccessedAt: Value(fact.lastAccessedAt),
      isSensitive: Value(fact.isSensitive),
      isArchived: Value(fact.isArchived),
    );
  }

  // ===== Memory Embedding Operations =====

  /// Get embedding by ID
  Future<MemoryEmbedding?> getMemoryEmbeddingById(String id) async {
    final query = select(memoryEmbeddings)..where((t) => t.id.equals(id));
    final row = await query.getSingleOrNull();
    return row != null ? _memoryEmbeddingFromRow(row) : null;
  }

  /// Get embedding by memo ID
  Future<MemoryEmbedding?> getMemoryEmbeddingByMemoryId(String memoryId) async {
    final query = select(memoryEmbeddings)
      ..where((t) => t.memoryId.equals(memoryId));
    final row = await query.getSingleOrNull();
    return row != null ? _memoryEmbeddingFromRow(row) : null;
  }

  /// Get all embeddings
  Future<List<MemoryEmbedding>> getAllMemoryEmbeddings() async {
    final rows = await select(memoryEmbeddings).get();
    return rows.map(_memoryEmbeddingFromRow).toList();
  }

  /// Save embedding
  Future<void> saveMemoryEmbedding(MemoryEmbedding embedding) async {
    await into(
      memoryEmbeddings,
    ).insertOnConflictUpdate(_memoryEmbeddingToCompanion(embedding));
  }

  /// Save multiple embeddings
  Future<void> saveAllMemoryEmbeddings(List<MemoryEmbedding> embeddings) async {
    await batch((batch) {
      batch.insertAllOnConflictUpdate(
        memoryEmbeddings,
        embeddings.map(_memoryEmbeddingToCompanion).toList(),
      );
    });
  }

  /// Delete embedding
  Future<void> deleteMemoryEmbedding(String id) async {
    await (delete(memoryEmbeddings)..where((t) => t.id.equals(id))).go();
  }

  /// Delete embedding by memo ID
  Future<void> deleteMemoryEmbeddingByMemoryId(String memoryId) async {
    await (delete(
      memoryEmbeddings,
    )..where((t) => t.memoryId.equals(memoryId))).go();
  }

  /// Get missing memory IDs (memos without embeddings)
  Future<List<String>> getMissingEmbeddingMemoryIds(
    List<String> memoryIds,
  ) async {
    final existingQuery = select(memoryEmbeddings)
      ..where((t) => t.memoryId.isIn(memoryIds));
    final existing = await existingQuery.get();
    final existingIds = existing.map((e) => e.memoryId).toSet();
    return memoryIds.where((id) => !existingIds.contains(id)).toList();
  }

  /// Get embedding count
  Future<int> getMemoryEmbeddingCount() async {
    final countExp = memoryEmbeddings.id.count();
    final query = selectOnly(memoryEmbeddings)..addColumns([countExp]);
    final result = await query.getSingle();
    return result.read(countExp) ?? 0;
  }

  // ===== Memory Embedding Helpers =====

  MemoryEmbedding _memoryEmbeddingFromRow(MemoryEmbeddingEntry row) {
    final vector = (jsonDecode(row.vectorJson) as List)
        .map((e) => (e as num).toDouble())
        .toList();
    return MemoryEmbedding(
      id: row.id,
      memoryId: row.memoryId,
      sourceText: row.sourceText,
      vector: vector,
      dimensions: row.dimensions,
      model: row.model,
      createdAt: row.createdAt,
    );
  }

  MemoryEmbeddingsCompanion _memoryEmbeddingToCompanion(
    MemoryEmbedding embedding,
  ) {
    return MemoryEmbeddingsCompanion(
      id: Value(embedding.id),
      memoryId: Value(embedding.memoryId),
      sourceText: Value(embedding.sourceText),
      vectorJson: Value(jsonEncode(embedding.vector)),
      dimensions: Value(embedding.dimensions),
      model: Value(embedding.model),
      createdAt: Value(embedding.createdAt),
    );
  }

  // ===== Memory Link Operations =====

  /// Get link by ID
  Future<MemoryLink?> getMemoryLinkById(String id) async {
    final query = select(memoryLinks)..where((t) => t.id.equals(id));
    final row = await query.getSingleOrNull();
    return row != null ? _memoryLinkFromRow(row) : null;
  }

  /// Get outbound links from a memo
  Future<List<MemoryLink>> getOutboundMemoryLinks(String memoryId) async {
    final query = select(memoryLinks)
      ..where((t) => t.sourceMemoryId.equals(memoryId))
      ..orderBy([(t) => OrderingTerm.desc(t.strength)]);
    final rows = await query.get();
    return rows.map(_memoryLinkFromRow).toList();
  }

  /// Get inbound links to a memo
  Future<List<MemoryLink>> getInboundMemoryLinks(String memoryId) async {
    final query = select(memoryLinks)
      ..where((t) => t.targetMemoryId.equals(memoryId))
      ..orderBy([(t) => OrderingTerm.desc(t.strength)]);
    final rows = await query.get();
    return rows.map(_memoryLinkFromRow).toList();
  }

  /// Get all links for a memo (both directions)
  Future<List<MemoryLink>> getAllMemoryLinksForMemo(String memoryId) async {
    final query = select(memoryLinks)
      ..where(
        (t) =>
            t.sourceMemoryId.equals(memoryId) |
            t.targetMemoryId.equals(memoryId),
      )
      ..orderBy([(t) => OrderingTerm.desc(t.strength)]);
    final rows = await query.get();
    return rows.map(_memoryLinkFromRow).toList();
  }

  /// Get link between two memos
  Future<MemoryLink?> getMemoryLinkBetween(
    String sourceMemoryId,
    String targetMemoryId,
  ) async {
    final query = select(memoryLinks)
      ..where(
        (t) =>
            t.sourceMemoryId.equals(sourceMemoryId) &
            t.targetMemoryId.equals(targetMemoryId),
      );
    final row = await query.getSingleOrNull();
    return row != null ? _memoryLinkFromRow(row) : null;
  }

  /// Get links by relation type
  Future<List<MemoryLink>> getMemoryLinksByRelationType(
    LinkRelationType relationType,
  ) async {
    final query = select(memoryLinks)
      ..where((t) => t.relationType.equals(relationType.name))
      ..orderBy([(t) => OrderingTerm.desc(t.strength)]);
    final rows = await query.get();
    return rows.map(_memoryLinkFromRow).toList();
  }

  /// Get strong links (above threshold)
  Future<List<MemoryLink>> getStrongMemoryLinks({
    double minStrength = 0.7,
  }) async {
    final query = select(memoryLinks)
      ..where((t) => t.strength.isBiggerOrEqualValue(minStrength))
      ..orderBy([(t) => OrderingTerm.desc(t.strength)]);
    final rows = await query.get();
    return rows.map(_memoryLinkFromRow).toList();
  }

  /// Get contradicting links
  Future<List<MemoryLink>> getContradictingMemoryLinks() async {
    return getMemoryLinksByRelationType(LinkRelationType.contradicts);
  }

  /// Save link
  Future<void> saveMemoryLink(MemoryLink link) async {
    await into(
      memoryLinks,
    ).insertOnConflictUpdate(_memoryLinkToCompanion(link));
  }

  /// Save multiple links
  Future<void> saveAllMemoryLinks(List<MemoryLink> links) async {
    await batch((batch) {
      batch.insertAllOnConflictUpdate(
        memoryLinks,
        links.map(_memoryLinkToCompanion).toList(),
      );
    });
  }

  /// Delete link
  Future<void> deleteMemoryLink(String id) async {
    await (delete(memoryLinks)..where((t) => t.id.equals(id))).go();
  }

  /// Delete all links for a memo
  Future<int> deleteMemoryLinksByMemoryId(String memoryId) async {
    return await (delete(memoryLinks)..where(
          (t) =>
              t.sourceMemoryId.equals(memoryId) |
              t.targetMemoryId.equals(memoryId),
        ))
        .go();
  }

  /// Update link strength
  Future<void> updateMemoryLinkStrength(String id, double strength) async {
    await (update(memoryLinks)..where((t) => t.id.equals(id))).write(
      MemoryLinksCompanion(strength: Value(strength)),
    );
  }

  /// Get link count
  Future<int> getMemoryLinkCount() async {
    final countExp = memoryLinks.id.count();
    final query = selectOnly(memoryLinks)..addColumns([countExp]);
    final result = await query.getSingle();
    return result.read(countExp) ?? 0;
  }

  // ===== Memory Link Helpers =====

  MemoryLink _memoryLinkFromRow(MemoryLinkEntry row) {
    final sharedEntities = (jsonDecode(row.sharedEntitiesJson) as List)
        .cast<String>();
    return MemoryLink(
      id: row.id,
      sourceMemoryId: row.sourceMemoryId,
      targetMemoryId: row.targetMemoryId,
      relationType: LinkRelationType.values.firstWhere(
        (r) => r.name == row.relationType,
        orElse: () => LinkRelationType.relatedTopic,
      ),
      strength: row.strength,
      createdAt: row.createdAt,
      sharedEntities: sharedEntities.isEmpty ? null : sharedEntities,
      isAutoGenerated: row.isAutoGenerated,
    );
  }

  MemoryLinksCompanion _memoryLinkToCompanion(MemoryLink link) {
    return MemoryLinksCompanion(
      id: Value(link.id),
      sourceMemoryId: Value(link.sourceMemoryId),
      targetMemoryId: Value(link.targetMemoryId),
      relationType: Value(link.relationType.name),
      strength: Value(link.strength),
      createdAt: Value(link.createdAt),
      sharedEntitiesJson: Value(jsonEncode(link.sharedEntities ?? [])),
      isAutoGenerated: Value(link.isAutoGenerated),
    );
  }

  // ===== Memory Entity Operations =====

  /// Get all entities
  Future<List<MemoryEntity>> getAllMemoryEntities() async {
    final query = select(memoryEntities)
      ..orderBy([(t) => OrderingTerm.desc(t.mentionCount)]);
    final rows = await query.get();
    return rows.map(_memoryEntityFromRow).toList();
  }

  /// Get entity by ID
  Future<MemoryEntity?> getMemoryEntityById(String id) async {
    final query = select(memoryEntities)..where((t) => t.id.equals(id));
    final row = await query.getSingleOrNull();
    return row != null ? _memoryEntityFromRow(row) : null;
  }

  /// Get entity by name and type
  Future<MemoryEntity?> getMemoryEntityByName(
    String name,
    EntityType type,
  ) async {
    final normalizedName = name.toLowerCase().trim();
    final query = select(memoryEntities)
      ..where(
        (t) =>
            t.normalizedName.equals(normalizedName) &
            t.entityType.equals(type.name),
      );
    final row = await query.getSingleOrNull();
    return row != null ? _memoryEntityFromRow(row) : null;
  }

  /// Get entities by type
  Future<List<MemoryEntity>> getMemoryEntitiesByType(EntityType type) async {
    final query = select(memoryEntities)
      ..where((t) => t.entityType.equals(type.name))
      ..orderBy([(t) => OrderingTerm.desc(t.mentionCount)]);
    final rows = await query.get();
    return rows.map(_memoryEntityFromRow).toList();
  }

  /// Get entities by memo ID
  Future<List<MemoryEntity>> getMemoryEntitiesByMemoryId(
    String memoryId,
  ) async {
    final searchPattern = '%"$memoryId"%';
    final query = select(memoryEntities)
      ..where((t) => t.memoryIdsJson.like(searchPattern))
      ..orderBy([(t) => OrderingTerm.desc(t.mentionCount)]);
    final rows = await query.get();
    return rows.map(_memoryEntityFromRow).toList();
  }

  /// Search entities by name
  Future<List<MemoryEntity>> searchMemoryEntities(String query) async {
    final searchPattern = '%${query.toLowerCase()}%';
    final q = select(memoryEntities)
      ..where((t) => t.normalizedName.like(searchPattern))
      ..orderBy([(t) => OrderingTerm.desc(t.mentionCount)]);
    final rows = await q.get();
    return rows.map(_memoryEntityFromRow).toList();
  }

  /// Get most mentioned entities
  Future<List<MemoryEntity>> getMostMentionedEntities({int limit = 10}) async {
    final query = select(memoryEntities)
      ..orderBy([(t) => OrderingTerm.desc(t.mentionCount)])
      ..limit(limit);
    final rows = await query.get();
    return rows.map(_memoryEntityFromRow).toList();
  }

  /// Get recently mentioned entities
  Future<List<MemoryEntity>> getRecentlyMentionedEntities({
    int limit = 10,
    Duration? within,
  }) async {
    var query = select(memoryEntities)
      ..orderBy([(t) => OrderingTerm.desc(t.lastSeenAt)])
      ..limit(limit);
    if (within != null) {
      final cutoff = DateTime.now().subtract(within);
      query = query..where((t) => t.lastSeenAt.isBiggerOrEqualValue(cutoff));
    }
    final rows = await query.get();
    return rows.map(_memoryEntityFromRow).toList();
  }

  /// Save entity
  Future<void> saveMemoryEntity(MemoryEntity entity) async {
    await into(
      memoryEntities,
    ).insertOnConflictUpdate(_memoryEntityToCompanion(entity));
  }

  /// Save multiple entities
  Future<void> saveAllMemoryEntities(List<MemoryEntity> entities) async {
    await batch((batch) {
      batch.insertAllOnConflictUpdate(
        memoryEntities,
        entities.map(_memoryEntityToCompanion).toList(),
      );
    });
  }

  /// Delete entity
  Future<void> deleteMemoryEntity(String id) async {
    await (delete(memoryEntities)..where((t) => t.id.equals(id))).go();
  }

  /// Add memo ID to entity
  Future<void> addMemoryIdToEntity(String entityId, String memoryId) async {
    final entity = await getMemoryEntityById(entityId);
    if (entity != null) {
      final updatedIds = {...entity.memoryIds, memoryId}.toList();
      await (update(memoryEntities)..where((t) => t.id.equals(entityId))).write(
        MemoryEntitiesCompanion(
          memoryIdsJson: Value(jsonEncode(updatedIds)),
          mentionCount: Value(entity.mentionCount + 1),
          lastSeenAt: Value(DateTime.now()),
        ),
      );
    }
  }

  /// Increment mention count
  Future<void> incrementEntityMentionCount(String entityId) async {
    final entity = await getMemoryEntityById(entityId);
    if (entity != null) {
      await (update(memoryEntities)..where((t) => t.id.equals(entityId))).write(
        MemoryEntitiesCompanion(
          mentionCount: Value(entity.mentionCount + 1),
          lastSeenAt: Value(DateTime.now()),
        ),
      );
    }
  }

  /// Get entity count
  Future<int> getMemoryEntityCount() async {
    final countExp = memoryEntities.id.count();
    final query = selectOnly(memoryEntities)..addColumns([countExp]);
    final result = await query.getSingle();
    return result.read(countExp) ?? 0;
  }

  /// Delete unused entities (no memo associations)
  Future<int> deleteUnusedMemoryEntities() async {
    return await (delete(
      memoryEntities,
    )..where((t) => t.memoryIdsJson.equals('[]'))).go();
  }

  /// Watch all entities
  Stream<List<MemoryEntity>> watchAllMemoryEntities() {
    final query = select(memoryEntities)
      ..orderBy([(t) => OrderingTerm.desc(t.mentionCount)]);
    return query.watch().map((rows) => rows.map(_memoryEntityFromRow).toList());
  }

  // ===== Memory Entity Helpers =====

  MemoryEntity _memoryEntityFromRow(MemoryEntityEntry row) {
    final memoryIds = (jsonDecode(row.memoryIdsJson) as List).cast<String>();
    return MemoryEntity(
      id: row.id,
      name: row.name,
      type: EntityType.values.firstWhere(
        (t) => t.name == row.entityType,
        orElse: () => EntityType.other,
      ),
      memoryIds: memoryIds,
      firstSeenAt: row.firstSeenAt,
      lastSeenAt: row.lastSeenAt,
      mentionCount: row.mentionCount,
    );
  }

  MemoryEntitiesCompanion _memoryEntityToCompanion(MemoryEntity entity) {
    return MemoryEntitiesCompanion(
      id: Value(entity.id),
      name: Value(entity.name),
      normalizedName: Value(entity.name.toLowerCase().trim()),
      entityType: Value(entity.type.name),
      memoryIdsJson: Value(jsonEncode(entity.memoryIds)),
      mentionCount: Value(entity.mentionCount),
      firstSeenAt: Value(entity.firstSeenAt),
      lastSeenAt: Value(entity.lastSeenAt),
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
