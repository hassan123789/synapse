import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:synapse_core/synapse_core.dart';

import 'package:synapse_ui/src/providers/memo_providers.dart';

/// 表示フィルタードロップダウン（アクティブ/アーカイブ/すべて）
///
/// メモの表示状態を切り替えるUI
class FilterDropdown extends ConsumerWidget {
  const FilterDropdown({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentFilter = ref.watch(filterOptionProvider);

    return Semantics(
      label: '表示フィルター: ${currentFilter.label}',
      hint: 'タップして表示するメモの種類を変更',
      child: Row(
        children: [
          ExcludeSemantics(
            child: Icon(
              Icons.filter_list,
              size: 18,
              color: Theme.of(context).hintColor,
            ),
          ),
          const SizedBox(width: 8),
          ExcludeSemantics(
            child: Text(
              '表示:',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).hintColor,
              ),
            ),
          ),
          const SizedBox(width: 8),
          DropdownButton<MemoFilterOption>(
            value: currentFilter,
            underline: const SizedBox.shrink(),
            isDense: true,
            borderRadius: BorderRadius.circular(8),
            items: MemoFilterOption.values.map((option) {
              return DropdownMenuItem(
                value: option,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ExcludeSemantics(
                      child: Icon(
                        _getFilterIcon(option),
                        size: 16,
                        color: Theme.of(context).hintColor,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      option.label,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                ref.read(filterOptionProvider.notifier).set(value);
              }
            },
          ),
        ],
      ),
    );
  }

  IconData _getFilterIcon(MemoFilterOption option) {
    return switch (option) {
      MemoFilterOption.active => Icons.inbox,
      MemoFilterOption.archived => Icons.archive,
      MemoFilterOption.all => Icons.all_inbox,
    };
  }
}
