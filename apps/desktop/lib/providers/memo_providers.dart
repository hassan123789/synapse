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
