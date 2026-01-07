import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:synapse_core/synapse_core.dart';

import 'package:synapse_ui/src/providers/memo_providers.dart';

/// 日付範囲フィルタードロップダウン
///
/// 期間でメモを絞り込むUI
class DateRangeFilterDropdown extends ConsumerWidget {
  const DateRangeFilterDropdown({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentFilter = ref.watch(dateRangeFilterProvider);

    return Semantics(
      label: '期間フィルター: ${currentFilter.label}',
      hint: 'タップして期間で絞り込み',
      child: Row(
        children: [
          ExcludeSemantics(
            child: Icon(
              Icons.calendar_today,
              size: 18,
              color: Theme.of(context).hintColor,
            ),
          ),
          const SizedBox(width: 8),
          ExcludeSemantics(
            child: Text(
              '期間:',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).hintColor,
              ),
            ),
          ),
          const SizedBox(width: 8),
          DropdownButton<DateRangeFilterOption>(
            value: currentFilter,
            underline: const SizedBox.shrink(),
            isDense: true,
            borderRadius: BorderRadius.circular(8),
            items: DateRangeFilterOption.values.map((option) {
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
                ref.read(dateRangeFilterProvider.notifier).set(value);
              }
            },
          ),
        ],
      ),
    );
  }
}
