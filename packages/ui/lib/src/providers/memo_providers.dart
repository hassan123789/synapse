import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:synapse_core/synapse_core.dart';

/// Provider層のLogger
const _logger = Logger('MemoProviders');

// =============================================================================
// Abstract Interfaces for Platform-Specific Providers
// =============================================================================

/// Abstract interface for memo repository operations
/// Each app provides its own implementation via override.
abstract class MemoRepositoryInterface {
  Future<List<AIMemo>> getAll();
  Future<List<AIMemo>> getPinned();
  Future<List<AIMemo>> getArchived();
  Future<List<AIMemo>> search(String query);
  Future<List<String>> getAllTags();
  Future<int> getMemoCount();
  Stream<List<AIMemo>> watchAll();
}

/// Abstract interface for flashback card repository operations
/// Each app provides its own implementation via override.
abstract class FlashbackRepositoryInterface {
  Future<Set<String>> getDueMemoIds(DateTime now);
  Future<FlashbackCard> getOrCreate(String memoId);
  Future<void> save(FlashbackCard card);
  Future<void> saveReviewLog(ReviewLog log);
}

/// Provider for memo repository - must be overridden by each app
final memoRepoProvider = Provider<MemoRepositoryInterface>((ref) {
  throw UnimplementedError(
    'memoRepoProvider must be overridden in app-level ProviderScope',
  );
});

/// Provider for flashback card repository - must be overridden by each app
final flashbackRepoProvider = Provider<FlashbackRepositoryInterface>((ref) {
  throw UnimplementedError(
    'flashbackRepoProvider must be overridden in app-level ProviderScope',
  );
});

// =============================================================================
// Sort Provider
// =============================================================================

/// ソートオプション Notifier
class SortOptionNotifier extends Notifier<MemoSortOption> {
  @override
  MemoSortOption build() => MemoSortOption.updatedDesc;

  void set(MemoSortOption option) => state = option;
}

/// ソートオプション provider
final sortOptionProvider = NotifierProvider<SortOptionNotifier, MemoSortOption>(
  SortOptionNotifier.new,
);

// =============================================================================
// Search Provider
// =============================================================================

/// 検索クエリ Notifier - debounce 付き
class SearchQueryNotifier extends Notifier<String> {
  Timer? _debounceTimer;

  @override
  String build() => '';

  /// 🚀 debounce 付きで検索クエリを設定（300ms）
  void set(String query) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      state = query;
    });
  }

  /// 即座に設定（debounce なし）
  void setImmediate(String query) {
    _debounceTimer?.cancel();
    state = query;
  }

  void clear() {
    _debounceTimer?.cancel();
    state = '';
  }
}

/// Search query state
final searchQueryProvider = NotifierProvider<SearchQueryNotifier, String>(
  SearchQueryNotifier.new,
);

// =============================================================================
// Filter Providers
// =============================================================================

/// フィルターオプション Notifier
class FilterOptionNotifier extends Notifier<MemoFilterOption> {
  @override
  MemoFilterOption build() => MemoFilterOption.active;

  void set(MemoFilterOption option) => state = option;
}

/// フィルターオプション provider
final filterOptionProvider =
    NotifierProvider<FilterOptionNotifier, MemoFilterOption>(
      FilterOptionNotifier.new,
    );

/// ソースフィルター Notifier
class SourceFilterNotifier extends Notifier<SourceFilterOption> {
  @override
  SourceFilterOption build() => SourceFilterOption.all;

  void set(SourceFilterOption option) => state = option;
}

/// ソースフィルター provider
final sourceFilterProvider =
    NotifierProvider<SourceFilterNotifier, SourceFilterOption>(
      SourceFilterNotifier.new,
    );

/// 日付範囲フィルター Notifier
class DateRangeFilterNotifier extends Notifier<DateRangeFilterOption> {
  @override
  DateRangeFilterOption build() => DateRangeFilterOption.all;

  void set(DateRangeFilterOption option) => state = option;
}

/// 日付範囲フィルター provider
final dateRangeFilterProvider =
    NotifierProvider<DateRangeFilterNotifier, DateRangeFilterOption>(
      DateRangeFilterNotifier.new,
    );

// =============================================================================
// Flashback Session Provider (with FSRS)
// =============================================================================

/// Flashback セッション管理 Notifier（FSRSカード保存付き）
///
/// Desktop/Web で共通の実装。flashbackRepoProvider を通じて
/// プラットフォーム固有のリポジトリにアクセスします。
class FlashbackSessionNotifier extends Notifier<FlashbackSessionState> {
  @override
  FlashbackSessionState build() => const FlashbackSessionState();

  /// カードを評価して次に進む（FSRSアルゴリズムでカード更新）
  Future<void> rateCard(String memoId, ReviewRating rating) async {
    _logger.debug(
      'Card rated',
      data: {
        'memoId': memoId,
        'rating': rating.name,
        'index': state.currentIndex,
      },
    );

    final flashbackRepo = ref.read(flashbackRepoProvider);

    try {
      final card = await flashbackRepo.getOrCreate(memoId);
      final stateBefore = card.state;

      final fsrsService = FlashbackService();
      final updatedCard = fsrsService.reviewCard(card, rating);

      final reviewLog = ReviewLog(
        memoId: memoId,
        reviewedAt: DateTime.now(),
        rating: rating,
        stateBefore: stateBefore,
        stateAfter: updatedCard.state,
        elapsedDays: updatedCard.elapsedDays,
        scheduledDays: updatedCard.scheduledDays,
        stability: updatedCard.stability,
        difficulty: updatedCard.difficulty,
      );

      await flashbackRepo.save(updatedCard);
      await flashbackRepo.saveReviewLog(reviewLog);

      _logger.debug(
        'Card updated via FSRS',
        data: {
          'memoId': memoId,
          'newState': updatedCard.state.name,
          'newDue': updatedCard.due.toIso8601String(),
          'stability': updatedCard.stability.toStringAsFixed(2),
        },
      );
    } catch (e, st) {
      _logger.error('Failed to save flashback card', error: e, stackTrace: st);
    }

    // 状態を更新
    state = state.copyWith(
      currentIndex: state.currentIndex + 1,
      completedMemoIds: {...state.completedMemoIds, memoId},
    );
  }

  /// セッションをリセット
  void reset() {
    _logger.info('Flashback session reset');
    state = const FlashbackSessionState();
  }

  /// セッションを完了としてマーク
  void markCompleted() {
    state = state.copyWith(isCompleted: true);
  }
}

/// Flashback セッション provider（FSRS対応）
final flashbackSessionProvider =
    NotifierProvider<FlashbackSessionNotifier, FlashbackSessionState>(
      FlashbackSessionNotifier.new,
    );

// =============================================================================
// Daily Flashback Providers
// =============================================================================

/// DailyFlashbackService の DI
final dailyFlashbackServiceProvider = Provider<DailyFlashbackService>((ref) {
  return DailyFlashbackService();
});

/// Memos Stream provider - uses abstract repository
final memosStreamProvider = StreamProvider<List<AIMemo>>((ref) {
  final repo = ref.watch(memoRepoProvider);
  _logger.debug('Subscribing to memos stream');
  return repo.watchAll().map((memos) {
    _logger.trace('Memos stream update', data: {'count': memos.length});
    return memos;
  });
});

/// Daily Flashback データを提供する Provider
final FutureProvider<DailyFlashbackData> dailyFlashbackProvider =
    FutureProvider.autoDispose<DailyFlashbackData>((
      ref,
    ) async {
      final memosAsync = ref.watch(memosStreamProvider);
      final flashbackRepo = ref.watch(flashbackRepoProvider);

      return memosAsync.when(
        loading: () => throw StateError('Memos are still loading'),
        error: (e, st) => throw Exception('Failed to load memos: $e'),
        data: (memos) async {
          final service = ref.read(dailyFlashbackServiceProvider);
          final pinnedIds = memos
              .where((m) => m.isPinned)
              .map((m) => m.id)
              .toSet();

          // FSRSカードをデータベースから取得
          final dueCards = await flashbackRepo.getDueMemoIds(DateTime.now());

          final items = service.generateDailyFlashback(
            memos: memos,
            dueCards: dueCards,
            pinnedMemoIds: pinnedIds,
          );

          _logger.debug(
            'Daily Flashback generated',
            data: {
              'itemCount': items.length,
              'dueCardCount': dueCards.length,
              'types': items.map((i) => i.type.name).toList(),
            },
          );

          return DailyFlashbackData(
            items: items,
            memos: memos,
            generatedAt: DateTime.now(),
          );
        },
      );
    });

/// Flashback アイテム数を提供（バナー表示用）
final Provider<AsyncValue<int>> flashbackItemCountProvider =
    Provider.autoDispose<AsyncValue<int>>((ref) {
      final flashbackAsync = ref.watch(dailyFlashbackProvider);
      return flashbackAsync.whenData(
        (DailyFlashbackData data) => data.itemCount,
      );
    });

// =============================================================================
// Memo Providers (using abstract repository)
// =============================================================================

/// All memos - refreshable
final memosProvider = FutureProvider<List<AIMemo>>((ref) async {
  _logger.debug('Fetching all memos');
  final stopwatch = Stopwatch()..start();
  final repo = ref.watch(memoRepoProvider);
  final result = await repo.getAll();
  stopwatch.stop();
  _logger.debug(
    'Fetched all memos',
    data: {'count': result.length, 'durationMs': stopwatch.elapsedMilliseconds},
  );
  return result;
});

/// Pinned memos
final pinnedMemosProvider = FutureProvider<List<AIMemo>>((ref) async {
  final repo = ref.watch(memoRepoProvider);
  return repo.getPinned();
});

/// Archived memos
final archivedMemosProvider = FutureProvider<List<AIMemo>>((ref) async {
  final repo = ref.watch(memoRepoProvider);
  return repo.getArchived();
});

/// Filtered memos based on search
final filteredMemosProvider = FutureProvider<List<AIMemo>>((ref) async {
  final query = ref.watch(searchQueryProvider);
  final repo = ref.watch(memoRepoProvider);

  if (query.isEmpty) {
    return repo.getAll();
  }

  _logger.debug('Searching memos in DB', data: {'query': query});
  final stopwatch = Stopwatch()..start();
  final results = await repo.search(query);
  stopwatch.stop();
  _logger.debug(
    'Search completed',
    data: {
      'query': query,
      'resultCount': results.length,
      'durationMs': stopwatch.elapsedMilliseconds,
    },
  );
  return results;
});

/// All tags
final allTagsProvider = FutureProvider<List<String>>((ref) async {
  final repo = ref.watch(memoRepoProvider);
  return repo.getAllTags();
});

/// Memo count
final memoCountProvider = FutureProvider<int>((ref) async {
  final repo = ref.watch(memoRepoProvider);
  return repo.getMemoCount();
});

// =============================================================================
// Selected Memo Provider (3-column layout)
// =============================================================================

/// 選択されたメモを管理する Notifier（3カラムレイアウト用）
class SelectedMemoNotifier extends Notifier<AIMemo?> {
  @override
  AIMemo? build() => null;

  /// メモを選択
  void select(AIMemo memo) => state = memo;

  /// 選択を解除
  void clear() => state = null;

  /// メモを更新（詳細パネルでの編集後）
  void update(AIMemo memo) {
    if (state?.id == memo.id) {
      state = memo;
    }
  }
}

/// 選択されたメモ provider
final selectedMemoProvider = NotifierProvider<SelectedMemoNotifier, AIMemo?>(
  SelectedMemoNotifier.new,
);
