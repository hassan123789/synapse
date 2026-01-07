import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:synapse_core/synapse_core.dart';

import 'package:synapse_ui/src/providers/memo_providers.dart';

/// 並べ替えドロップダウン
///
/// メモリストの並べ替え順を選択するUI
class SortDropdown extends ConsumerWidget {
  const SortDropdown({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentSort = ref.watch(sortOptionProvider);

    return Semantics(
      label: '並べ替え: ${currentSort.label}',
      hint: 'タップして並べ替え順を変更',
      child: Row(
        children: [
          ExcludeSemantics(
            child: Icon(
              Icons.sort,
              size: 18,
              color: Theme.of(context).hintColor,
            ),
          ),
          const SizedBox(width: 8),
          ExcludeSemantics(
            child: Text(
              '並べ替え:',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).hintColor,
              ),
            ),
          ),
          const SizedBox(width: 8),
          DropdownButton<MemoSortOption>(
            value: currentSort,
            underline: const SizedBox.shrink(),
            isDense: true,
            borderRadius: BorderRadius.circular(8),
            items: MemoSortOption.values.map((option) {
              return DropdownMenuItem(
                value: option,
                child: Text(
                  option.label,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                ref.read(sortOptionProvider.notifier).set(value);
              }
            },
          ),
        ],
      ),
    );
  }
}
