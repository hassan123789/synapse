import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:synapse_core/synapse_core.dart';
import 'package:synapse_ui/synapse_ui.dart' as shared;

import '../data/database/database.dart';
import '../data/repositories/drift_flashback_card_repository.dart';
import '../data/repositories/drift_memo_repository.dart';
import '../data/repositories/drift_memory_embedding_repository.dart';
import '../data/repositories/drift_memory_entity_repository.dart';
import '../data/repositories/drift_memory_fact_repository.dart';
import '../data/repositories/drift_memory_link_repository.dart';

// =============================================================================
// Re-export shared types from synapse_core
// =============================================================================
export 'package:synapse_core/synapse_core.dart'
    show DailyFlashbackData, FlashbackSessionState;

// =============================================================================
// Re-export ALL shared providers from synapse_ui
// =============================================================================
export 'package:synapse_ui/synapse_ui.dart'
    show
        // Filter/Sort/Search
        sortOptionProvider,
        SortOptionNotifier,
        searchQueryProvider,
        SearchQueryNotifier,
        filterOptionProvider,
        FilterOptionNotifier,
        sourceFilterProvider,
        SourceFilterNotifier,
        dateRangeFilterProvider,
        DateRangeFilterNotifier,
        selectedMemoProvider,
        SelectedMemoNotifier,
        // Memo Providers (shared)
        memosProvider,
        memosStreamProvider,
        pinnedMemosProvider,
        archivedMemosProvider,
        filteredMemosProvider,
        allTagsProvider,
        memoCountProvider,
        // Flashback Providers (shared)
        FlashbackSessionNotifier,
        flashbackSessionProvider,
        dailyFlashbackServiceProvider,
        dailyFlashbackProvider,
        flashbackItemCountProvider,
        // AI Providers
        aiConfigProvider,
        AIConfigState,
        AIConfigNotifier,
        summarizationServiceProvider,
        memoryExtractionServiceProvider,
        memoryEmbeddingServiceProvider,
        memoryAgentServiceProvider,
        memoryStatisticsProvider,
        relatedFactsProvider,
        unsummarizedMemoCountProvider,
        batchSummarizationProgressProvider,
        BatchSummarizationProgressNotifier,
        batchSummarizationProvider,
        BatchSummarizationNotifier,
        // Import Providers
        claudeParserProvider,
        chatGPTParserProvider,
        claudeImportProgressProvider,
        chatGPTImportProgressProvider,
        claudeImportNotifierProvider,
        ClaudeImportNotifier,
        chatGPTImportNotifierProvider,
        ChatGPTImportNotifier,
        claudeMemoCountProvider,
        chatGPTMemoCountProvider,
        totalMemoCountProvider;

// =============================================================================
// Platform-Specific Providers (Web WASM)
// =============================================================================

/// Database provider - single instance (Web WASM SQLite)
final databaseProvider = Provider<SynapseWebDatabase>((ref) {
  final db = SynapseWebDatabase();
  ref.onDispose(() => db.close());
  return db;
});

/// Repository provider (internal use)
final memoRepositoryProvider = Provider<MemoRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return DriftMemoRepository(db);
});

/// FlashbackCard Repository provider (internal use)
final flashbackCardRepositoryProvider = Provider<FlashbackCardRepository>((
  ref,
) {
  final db = ref.watch(databaseProvider);
  return DriftFlashbackCardRepository(db);
});

// =============================================================================
// Memory Agent Repository Providers
// =============================================================================

/// MemoryFact Repository provider
final memoryFactRepositoryProvider = Provider<MemoryFactRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return DriftMemoryFactRepository(db);
});

/// MemoryEmbedding Repository provider
final memoryEmbeddingRepositoryProvider = Provider<MemoryEmbeddingRepository>((
  ref,
) {
  final db = ref.watch(databaseProvider);
  return DriftMemoryEmbeddingRepository(db);
});

/// MemoryLink Repository provider
final memoryLinkRepositoryProvider = Provider<MemoryLinkRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return DriftMemoryLinkRepository(db);
});

/// MemoryEntity Repository provider
final memoryEntityRepositoryProvider = Provider<MemoryEntityRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return DriftMemoryEntityRepository(db);
});

// =============================================================================
// Adapters for Shared Providers
// =============================================================================

/// Adapter to connect SynapseWebDatabase to the shared AIDatabaseInterface
class _WebDatabaseAdapter implements shared.AIDatabaseInterface {
  _WebDatabaseAdapter(this._db);
  final SynapseWebDatabase _db;

  @override
  Future<List<AIMemo>> getAllMemos() => _db.getAllMemos();

  @override
  Future<void> upsertMemo(AIMemo memo) => _db.saveMemo(memo);
}

/// Adapter to connect DriftMemoRepository to the shared MemoRepositoryInterface
class _WebMemoRepoAdapter implements shared.MemoRepositoryInterface {
  _WebMemoRepoAdapter(this._repo, this._db);
  final DriftMemoRepository _repo;
  final SynapseWebDatabase _db;

  @override
  Future<List<AIMemo>> getAll() => _repo.getAll();

  @override
  Future<List<AIMemo>> getPinned() => _repo.getPinned();

  @override
  Future<List<AIMemo>> getArchived() => _repo.getArchived();

  @override
  Future<List<AIMemo>> search(String query) => _repo.search(query);

  @override
  Future<List<String>> getAllTags() => _repo.getAllTags();

  @override
  Future<int> getMemoCount() async {
    final memos = await _db.getAllMemos();
    return memos.length;
  }

  @override
  Stream<List<AIMemo>> watchAll() => _db.watchAllMemos();
}

/// Adapter to connect DriftFlashbackCardRepository to the shared interface
class _WebFlashbackRepoAdapter implements shared.FlashbackRepositoryInterface {
  _WebFlashbackRepoAdapter(this._repo);
  final DriftFlashbackCardRepository _repo;

  @override
  Future<Set<String>> getDueMemoIds(DateTime now) => _repo.getDueMemoIds(now);

  @override
  Future<FlashbackCard> getOrCreate(String memoId) => _repo.getOrCreate(memoId);

  @override
  Future<void> save(FlashbackCard card) => _repo.save(card);

  @override
  Future<void> saveReviewLog(ReviewLog log) => _repo.saveReviewLog(log);
}

// =============================================================================
// Provider Overrides (for ProviderScope)
// =============================================================================

/// Override for aiDatabaseProvider
final aiDatabaseProviderOverride = shared.aiDatabaseProvider.overrideWith((
  ref,
) {
  final db = ref.watch(databaseProvider);
  return _WebDatabaseAdapter(db);
});

/// Override for memoRepoProvider
final memoRepoProviderOverride = shared.memoRepoProvider.overrideWith((ref) {
  final repo = ref.watch(memoRepositoryProvider);
  final db = ref.watch(databaseProvider);
  return _WebMemoRepoAdapter(repo as DriftMemoRepository, db);
});

/// Override for flashbackRepoProvider
final flashbackRepoProviderOverride = shared.flashbackRepoProvider.overrideWith(
  (ref) {
    final repo = ref.watch(flashbackCardRepositoryProvider);
    return _WebFlashbackRepoAdapter(repo as DriftFlashbackCardRepository);
  },
);

// =============================================================================
// Memory Repository Overrides
// =============================================================================

/// Override for memoryFactRepoProvider
final memoryFactRepoProviderOverride = shared.memoryFactRepoProvider
    .overrideWith((ref) {
      return ref.watch(memoryFactRepositoryProvider);
    });

/// Override for memoryEmbeddingRepoProvider
final memoryEmbeddingRepoProviderOverride = shared.memoryEmbeddingRepoProvider
    .overrideWith((ref) {
      return ref.watch(memoryEmbeddingRepositoryProvider);
    });

/// Override for memoryLinkRepoProvider
final memoryLinkRepoProviderOverride = shared.memoryLinkRepoProvider
    .overrideWith((ref) {
      return ref.watch(memoryLinkRepositoryProvider);
    });

/// Override for memoryEntityRepoProvider
final memoryEntityRepoProviderOverride = shared.memoryEntityRepoProvider
    .overrideWith((ref) {
      return ref.watch(memoryEntityRepositoryProvider);
    });

/// 選択されたメモのインデックスを提供
final selectedMemoIndexProvider = Provider<int?>((ref) {
  final selectedMemo = ref.watch(shared.selectedMemoProvider);
  final memosAsync = ref.watch(shared.memosStreamProvider);

  if (selectedMemo == null) return null;

  return memosAsync.whenOrNull(
    data: (memos) => memos.indexWhere((m) => m.id == selectedMemo.id),
  );
});
