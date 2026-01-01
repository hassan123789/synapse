import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:synapse_core/synapse_core.dart';

import '../data/database/database.dart';
import '../data/repositories/drift_memo_repository.dart';

/// Provider層のLogger
final _logger = Logger('MemoProviders', category: LogCategory.general);

/// ソートオプション
enum MemoSortOption {
  updatedDesc('更新日（新しい順）'),
  updatedAsc('更新日（古い順）'),
  createdDesc('作成日（新しい順）'),
  createdAsc('作成日（古い順）'),
  messageCountDesc('メッセージ数（多い順）'),
  messageCountAsc('メッセージ数（少ない順）'),
  titleAsc('タイトル（A-Z）'),
  titleDesc('タイトル（Z-A）');

  final String label;
  const MemoSortOption(this.label);
}

/// ソートオプション Notifier
class SortOptionNotifier extends Notifier<MemoSortOption> {
  @override
  MemoSortOption build() => MemoSortOption.updatedDesc;

  void set(MemoSortOption option) => state = option;
}

/// ソートオプション provider
final sortOptionProvider =
    NotifierProvider<SortOptionNotifier, MemoSortOption>(SortOptionNotifier.new);

/// ソート済みメモリスト
List<AIMemo> sortMemos(List<AIMemo> memos, MemoSortOption option) {
  final sorted = [...memos];
  switch (option) {
    case MemoSortOption.updatedDesc:
      sorted.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    case MemoSortOption.updatedAsc:
      sorted.sort((a, b) => a.updatedAt.compareTo(b.updatedAt));
    case MemoSortOption.createdDesc:
      sorted.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    case MemoSortOption.createdAsc:
      sorted.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    case MemoSortOption.messageCountDesc:
      sorted.sort((a, b) => b.messages.length.compareTo(a.messages.length));
    case MemoSortOption.messageCountAsc:
      sorted.sort((a, b) => a.messages.length.compareTo(b.messages.length));
    case MemoSortOption.titleAsc:
      sorted.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
    case MemoSortOption.titleDesc:
      sorted.sort((a, b) => b.title.toLowerCase().compareTo(a.title.toLowerCase()));
  }
  return sorted;
}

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
  _logger.debug('Fetched all memos', data: {
    'count': result.length,
    'durationMs': stopwatch.elapsedMilliseconds,
  });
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
final searchQueryProvider =
    NotifierProvider<SearchQueryNotifier, String>(SearchQueryNotifier.new);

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
  _logger.debug('Search completed', data: {
    'query': query,
    'resultCount': results.length,
    'durationMs': stopwatch.elapsedMilliseconds,
  });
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
    NotifierProvider<FilterOptionNotifier, MemoFilterOption>(FilterOptionNotifier.new);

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
  claudeDesktop('Claude', AIPlatform.claudeDesktop),
  chatgpt('ChatGPT', AIPlatform.chatgptWeb);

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
        SourceFilterNotifier.new);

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
      DateRangeFilterOption.thisWeek =>
        DateTime(now.year, now.month, now.day).subtract(
          Duration(days: now.weekday - 1),
        ),
      DateRangeFilterOption.thisMonth => DateTime(now.year, now.month, 1),
      DateRangeFilterOption.last3Months =>
        DateTime(now.year, now.month - 2, 1),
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
        DateRangeFilterNotifier.new);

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
