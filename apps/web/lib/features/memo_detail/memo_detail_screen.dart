import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:synapse_core/synapse_core.dart';
import 'package:synapse_ui/synapse_ui.dart';

import '../../providers/memo_providers.dart';

/// Web版メモ詳細画面
///
/// SharedMemoDetailScreen をラップし、Web固有機能を追加:
/// - 削除ボタン
/// - タグ編集
class MemoDetailScreen extends ConsumerWidget {
  final AIMemo memo;

  const MemoDetailScreen({super.key, required this.memo});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 関連ファクトを取得
    final relatedFactsAsync = ref.watch(relatedFactsProvider(memo.id));

    return SharedMemoDetailScreen(
      memo: memo,
      allowTagEdit: true,
      showDeleteButton: true,
      relatedFacts: relatedFactsAsync.value ?? [],
      onFactTap: (fact) {
        // Memory Settings画面へ遷移
        Navigator.of(context).pop();
        ref.read(homeDestinationProvider.notifier).set(HomeDestination.memory);
      },
      onColorChanged: (m, color) async {
        final repo = ref.read(memoRepositoryProvider);
        await repo.updateColor(m.id, color);
        ref.invalidate(memosStreamProvider);
      },
      onToggleArchive: (m) async {
        final repo = ref.read(memoRepositoryProvider);
        await repo.toggleArchive(m.id);
        ref.invalidate(memosStreamProvider);
      },
      onTagsChanged: (m, tags) async {
        final repo = ref.read(memoRepositoryProvider);
        await repo.updateTags(m.id, tags);
        ref.invalidate(memosStreamProvider);
      },
      onDelete: (m) async {
        final repo = ref.read(memoRepositoryProvider);
        await repo.delete(m.id);
        ref.invalidate(memosStreamProvider);
      },
    );
  }
}
