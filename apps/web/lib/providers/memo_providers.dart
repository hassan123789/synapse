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
  _logger.debug('Fetched all memos', data: {
    'count': result.length,
    'durationMs': stopwatch.elapsedMilliseconds,
  });
  return result;
});

/// Pinned memos
final pinnedMemosProvider = FutureProvider.autoDispose<List<AIMemo>>((ref) async {
  final repo = ref.watch(memoRepositoryProvider);
  return repo.getPinned();
});

/// Archived memos
final archivedMemosProvider = FutureProvider.autoDispose<List<AIMemo>>((ref) async {
  final repo = ref.watch(memoRepositoryProvider);
  return repo.getArchived();
});

/// Tags list
final tagsProvider = FutureProvider.autoDispose<List<String>>((ref) async {
  final repo = ref.watch(memoRepositoryProvider);
  return repo.getAllTags();
});

/// Single memo by ID
final memoByIdProvider = FutureProvider.autoDispose.family<AIMemo?, String>((ref, id) async {
  final repo = ref.watch(memoRepositoryProvider);
  return repo.getById(id);
});
