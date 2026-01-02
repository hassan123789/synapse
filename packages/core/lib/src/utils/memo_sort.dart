import 'package:synapse_core/src/models/ai_memo.dart';

/// ソートオプション
enum MemoSortOption {
  updatedDesc('更新日（新しい順）'),
  updatedAsc('更新日（古い順）'),
  createdDesc('作成日（新しい順）'),
  createdAsc('作成日（古い順）'),
  messageCountDesc('メッセージ数（多い順）'),
  messageCountAsc('メッセージ数（少ない順）'),
  titleAsc('タイトル（A-Z）'),
  titleDesc('タイトル（Z-A）')
  ;

  final String label;
  const MemoSortOption(this.label);
}

/// ソート済みメモリストを返す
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
      sorted.sort(
        (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
      );
    case MemoSortOption.titleDesc:
      sorted.sort(
        (a, b) => b.title.toLowerCase().compareTo(a.title.toLowerCase()),
      );
  }
  return sorted;
}
