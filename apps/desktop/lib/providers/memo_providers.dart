import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:synapse_core/synapse_core.dart';

import '../data/database/database.dart';
import '../data/repositories/drift_memo_repository.dart';
import '../data/repositories/drift_flashback_card_repository.dart';

/// Provider層のLogger
final _logger = Logger('MemoProviders', category: LogCategory.general);

// MemoSortOption と sortMemos は synapse_core から export されています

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

/// Database provider - single instance
final databaseProvider = Provider<SynapseDatabase>((ref) {
  final db = SynapseDatabase();
  ref.onDispose(() => db.close());
  return db;
});

/// Repository provider
final memoRepositoryProvider = Provider<MemoRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return DriftMemoRepository(db);
});

/// FlashbackCard Repository provider
final flashbackCardRepositoryProvider = Provider<FlashbackCardRepository>((
  ref,
) {
  final db = ref.watch(databaseProvider);
  return DriftFlashbackCardRepository(db);
});

/// Watch all memos stream
final memosStreamProvider = StreamProvider<List<AIMemo>>((ref) {
  final db = ref.watch(databaseProvider);
  _logger.debug('Subscribing to memos stream');
  return db.watchAllMemos().map((memos) {
    _logger.trace('Memos stream update', data: {'count': memos.length});
    return memos;
  });
});

/// Memos state - refreshable
final memosProvider = FutureProvider<List<AIMemo>>((ref) async {
  _logger.debug('Fetching all memos');
  final stopwatch = Stopwatch()..start();
  final repo = ref.watch(memoRepositoryProvider);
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
  final repo = ref.watch(memoRepositoryProvider);
  return repo.getPinned();
});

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

/// Filtered memos based on search
final filteredMemosProvider = FutureProvider<List<AIMemo>>((ref) async {
  final query = ref.watch(searchQueryProvider);
  final repo = ref.watch(memoRepositoryProvider);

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
  final repo = ref.watch(memoRepositoryProvider);
  return repo.getAllTags();
});

/// アーカイブ表示フィルター
enum MemoFilterOption {
  active('アクティブ'),
  archived('アーカイブ'),
  all('すべて');

  final String label;
  const MemoFilterOption(this.label);
}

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

/// Memo count
final memoCountProvider = FutureProvider<int>((ref) async {
  final db = ref.watch(databaseProvider);
  return db.getMemoCount();
});

// ===== ソース別フィルター =====

/// ソースフィルターオプション
enum SourceFilterOption {
  all('すべて', null),
  copilot('Copilot', AIPlatform.copilot),
  claudeDesktop('Claude', AIPlatform.claude),
  chatgpt('ChatGPT', AIPlatform.chatgpt);

  final String label;
  final AIPlatform? platform;
  const SourceFilterOption(this.label, this.platform);
}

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

// ===== 日付範囲フィルター =====

/// 日付範囲フィルターオプション
enum DateRangeFilterOption {
  all('すべて'),
  today('今日'),
  thisWeek('今週'),
  thisMonth('今月'),
  last3Months('過去3ヶ月');

  final String label;
  const DateRangeFilterOption(this.label);

  /// フィルター対象の開始日時を取得
  DateTime? get startDate {
    final now = DateTime.now();
    return switch (this) {
      DateRangeFilterOption.all => null,
      DateRangeFilterOption.today => DateTime(now.year, now.month, now.day),
      DateRangeFilterOption.thisWeek => DateTime(
        now.year,
        now.month,
        now.day,
      ).subtract(Duration(days: now.weekday - 1)),
      DateRangeFilterOption.thisMonth => DateTime(now.year, now.month, 1),
      DateRangeFilterOption.last3Months => DateTime(now.year, now.month - 2, 1),
    };
  }
}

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

// ===== 統合フィルタリング関数 =====

/// すべてのフィルターを適用
List<AIMemo> applyAllFilters(
  List<AIMemo> memos, {
  required SourceFilterOption sourceFilter,
  required DateRangeFilterOption dateFilter,
  required MemoFilterOption archiveFilter,
}) {
  var result = memos;

  // ソースフィルター
  if (sourceFilter.platform != null) {
    result = result
        .where((m) => m.source.platform == sourceFilter.platform)
        .toList();
  }

  // 日付範囲フィルター
  final startDate = dateFilter.startDate;
  if (startDate != null) {
    result = result.where((m) => m.updatedAt.isAfter(startDate)).toList();
  }

  // アーカイブフィルター
  result = switch (archiveFilter) {
    MemoFilterOption.active => result.where((m) => !m.isArchived).toList(),
    MemoFilterOption.archived => result.where((m) => m.isArchived).toList(),
    MemoFilterOption.all => result,
  };

  return result;
}

// =============================================================================
// Daily Flashback Providers
// =============================================================================

/// DailyFlashbackService の DI
final dailyFlashbackServiceProvider = Provider<DailyFlashbackService>((ref) {
  return DailyFlashbackService();
});

/// フラッシュバックデータを保持する不変クラス
class DailyFlashbackData {
  final List<FlashbackItem> items;
  final List<AIMemo> memos;
  final DateTime generatedAt;

  const DailyFlashbackData({
    required this.items,
    required this.memos,
    required this.generatedAt,
  });

  int get itemCount => items.length;

  AIMemo? getMemo(String memoId) {
    try {
      return memos.firstWhere((m) => m.id == memoId);
    } catch (_) {
      return null;
    }
  }
}

/// Daily Flashback データを提供する Provider
///
/// memosStreamProvider を watch し、メモが更新されたら
/// 自動的にフラッシュバックアイテムを再生成します。
final dailyFlashbackProvider = FutureProvider.autoDispose<DailyFlashbackData>((
  ref,
) async {
  final memosAsync = ref.watch(memosStreamProvider);
  final flashbackRepo = ref.watch(flashbackCardRepositoryProvider);

  return memosAsync.when(
    loading: () => throw const AsyncLoading<DailyFlashbackData>(),
    error: (e, st) => throw AsyncError<DailyFlashbackData>(e, st),
    data: (memos) async {
      final service = ref.read(dailyFlashbackServiceProvider);
      final pinnedIds = memos.where((m) => m.isPinned).map((m) => m.id).toSet();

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

/// Flashback セッション状態（不変）
class FlashbackSessionState {
  final int currentIndex;
  final Set<String> completedMemoIds;
  final bool isCompleted;

  const FlashbackSessionState({
    this.currentIndex = 0,
    this.completedMemoIds = const {},
    this.isCompleted = false,
  });

  FlashbackSessionState copyWith({
    int? currentIndex,
    Set<String>? completedMemoIds,
    bool? isCompleted,
  }) {
    return FlashbackSessionState(
      currentIndex: currentIndex ?? this.currentIndex,
      completedMemoIds: completedMemoIds ?? this.completedMemoIds,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

/// Flashback セッション管理 Notifier
class FlashbackSessionNotifier extends Notifier<FlashbackSessionState> {
  @override
  FlashbackSessionState build() => const FlashbackSessionState();

  /// カードを評価して次に進む
  /// FSRSアルゴリズムでカードを更新し、データベースに保存
  Future<void> rateCard(String memoId, ReviewRating rating) async {
    _logger.debug(
      'Card rated',
      data: {
        'memoId': memoId,
        'rating': rating.name,
        'index': state.currentIndex,
      },
    );

    // FSRSサービスとリポジトリを取得
    final flashbackRepo = ref.read(flashbackCardRepositoryProvider);

    try {
      // 現在のカードを取得または作成
      final card = await flashbackRepo.getOrCreate(memoId);
      final stateBefore = card.state;

      // FSRSアルゴリズムでカードを更新
      final fsrsService = FlashbackService();
      final updatedCard = fsrsService.reviewCard(card, rating);

      // ReviewLogを作成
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

      // 更新されたカードとログを保存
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
    state = const FlashbackSessionState();
  }

  /// セッションを完了としてマーク
  void markCompleted() {
    state = state.copyWith(isCompleted: true);
  }
}

/// Flashback セッション provider
final flashbackSessionProvider =
    NotifierProvider<FlashbackSessionNotifier, FlashbackSessionState>(
      FlashbackSessionNotifier.new,
    );

/// Flashback アイテム数を提供（バナー表示用）
final flashbackItemCountProvider = Provider.autoDispose<AsyncValue<int>>((ref) {
  final flashbackAsync = ref.watch(dailyFlashbackProvider);
  return flashbackAsync.whenData((data) => data.itemCount);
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

/// 選択されたメモのインデックスを提供
final selectedMemoIndexProvider = Provider<int?>((ref) {
  final selectedMemo = ref.watch(selectedMemoProvider);
  final memosAsync = ref.watch(memosStreamProvider);

  if (selectedMemo == null) return null;

  return memosAsync.whenOrNull(
    data: (memos) => memos.indexWhere((m) => m.id == selectedMemo.id),
  );
});
