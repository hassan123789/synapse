import 'package:synapse_core/l10n/strings.g.dart';
import 'package:synapse_core/src/models/ai_memo.dart';

/// ソートオプション
enum MemoSortOption {
  updatedDesc,
  updatedAsc,
  createdDesc,
  createdAsc,
  messageCountDesc,
  messageCountAsc,
  titleAsc,
  titleDesc,
  ;

  /// Get localized label for this sort option
  String get label {
    return switch (this) {
      MemoSortOption.updatedDesc => t.sort.updatedDesc,
      MemoSortOption.updatedAsc => t.sort.updatedAsc,
      MemoSortOption.createdDesc => t.sort.createdDesc,
      MemoSortOption.createdAsc => t.sort.createdAsc,
      MemoSortOption.messageCountDesc => t.sort.messageCountDesc,
      MemoSortOption.messageCountAsc => t.sort.messageCountAsc,
      MemoSortOption.titleAsc => t.sort.titleAsc,
      MemoSortOption.titleDesc => t.sort.titleDesc,
    };
  }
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
