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

/// Database provider - single instance (Web WASM version)
final databaseProvider = Provider<SynapseWebDatabase>((ref) {
  final db = SynapseWebDatabase();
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
/// autoDispose: 画面離脱時にリスナーを解放してメモリリーク防止
/// keepAlive: 一時的な離脱（例：詳細画面遷移）でもキャッシュを保持
final memosStreamProvider = StreamProvider.autoDispose<List<AIMemo>>((ref) {
  // 30秒間キャッシュを保持（頻繁な画面遷移でも再読み込みを防止）
  final link = ref.keepAlive();
  final timer = Timer(const Duration(seconds: 30), link.close);
  ref.onDispose(() => timer.cancel());

  final db = ref.watch(databaseProvider);
  _logger.debug('Subscribing to memos stream');
  return db.watchAllMemos().map((memos) {
    _logger.trace('Memos stream update', data: {'count': memos.length});
    return memos;
  });
});

/// Memos state - refreshable
/// autoDispose: 画面離脱時にメモリ解放
final memosProvider = FutureProvider.autoDispose<List<AIMemo>>((ref) async {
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
final pinnedMemosProvider = FutureProvider.autoDispose<List<AIMemo>>((
  ref,
) async {
  final repo = ref.watch(memoRepositoryProvider);
  return repo.getPinned();
});

/// Archived memos
final archivedMemosProvider = FutureProvider.autoDispose<List<AIMemo>>((
  ref,
) async {
  final repo = ref.watch(memoRepositoryProvider);
  return repo.getArchived();
});

/// Tags list
final tagsProvider = FutureProvider.autoDispose<List<String>>((ref) async {
  final repo = ref.watch(memoRepositoryProvider);
  return repo.getAllTags();
});

/// Single memo by ID
final memoByIdProvider = FutureProvider.autoDispose.family<AIMemo?, String>((
  ref,
  id,
) async {
  final repo = ref.watch(memoRepositoryProvider);
  return repo.getById(id);
});

// ===== 検索機能 =====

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

// ===== Daily Flashback 機能 =====

/// DailyFlashbackService のシングルトン Provider
final dailyFlashbackServiceProvider = Provider<DailyFlashbackService>((ref) {
  return DailyFlashbackService();
});

/// Daily Flashback データ
/// メモリストから自動的にFlashbackアイテムを生成
final dailyFlashbackProvider = FutureProvider.autoDispose<DailyFlashbackData>((
  ref,
) async {
  final memosAsync = ref.watch(memosStreamProvider);
  final flashbackRepo = ref.watch(flashbackCardRepositoryProvider);

  return memosAsync.when(
    loading: () => throw StateError('Loading memos...'),
    error: (e, s) => throw e,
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

      _logger.info(
        'Daily Flashback generated',
        data: {
          'itemCount': items.length,
          'dueCardCount': dueCards.length,
          'memoCount': memos.length,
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

/// Daily Flashback のデータモデル
class DailyFlashbackData {
  final List<FlashbackItem> items;
  final List<AIMemo> memos;
  final DateTime generatedAt;

  const DailyFlashbackData({
    required this.items,
    required this.memos,
    required this.generatedAt,
  });

  /// 今日のFlashbackアイテム数
  int get itemCount => items.length;

  /// 指定したmemoIdのメモを取得
  AIMemo? getMemo(String memoId) {
    try {
      return memos.firstWhere((m) => m.id == memoId);
    } catch (_) {
      return null;
    }
  }
}

/// Flashback セッション状態 Notifier
class FlashbackSessionNotifier extends Notifier<FlashbackSessionState> {
  @override
  FlashbackSessionState build() => const FlashbackSessionState();

  /// カードを評価して次へ進む
  /// FSRSアルゴリズムでカードを更新し、データベースに保存
  Future<void> rateCard(String memoId, ReviewRating rating) async {
    _logger.info(
      'Card rated',
      data: {
        'memoId': memoId,
        'rating': rating.name,
        'currentIndex': state.currentIndex,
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

      _logger.info(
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

  /// セッション完了をマーク
  void markCompleted() {
    state = state.copyWith(isCompleted: true);
  }
}

/// Flashback セッションの状態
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

/// Flashback セッション Provider
final flashbackSessionProvider =
    NotifierProvider<FlashbackSessionNotifier, FlashbackSessionState>(
      FlashbackSessionNotifier.new,
    );

/// 今日のFlashbackアイテム数 Provider（バナー表示用）
final flashbackItemCountProvider = Provider.autoDispose<AsyncValue<int>>((ref) {
  final flashbackAsync = ref.watch(dailyFlashbackProvider);
  return flashbackAsync.whenData((data) => data.itemCount);
});
