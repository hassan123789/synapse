import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:synapse_core/synapse_core.dart';

import 'package:synapse_ui/src/providers/memo_providers.dart';

/// ソースフィルタードロップダウン
///
/// AI プラットフォーム別にメモを絞り込むUI
class SourceFilterDropdown extends ConsumerWidget {
  const SourceFilterDropdown({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentFilter = ref.watch(sourceFilterProvider);

    return Semantics(
      label: 'ソースフィルター: ${currentFilter.label}',
      hint: 'タップしてソース別に絞り込み',
      child: Row(
        children: [
          ExcludeSemantics(
            child: Icon(
              Icons.source,
              size: 18,
              color: Theme.of(context).hintColor,
            ),
          ),
          const SizedBox(width: 8),
          ExcludeSemantics(
            child: Text(
              'ソース:',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).hintColor,
              ),
            ),
          ),
          const SizedBox(width: 8),
          DropdownButton<SourceFilterOption>(
            value: currentFilter,
            underline: const SizedBox.shrink(),
            isDense: true,
            borderRadius: BorderRadius.circular(8),
            items: SourceFilterOption.values.map((option) {
              return DropdownMenuItem(
                value: option,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ExcludeSemantics(
                      child: Icon(
                        _getSourceIcon(option),
                        size: 16,
                        color: _getSourceColor(option),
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
                ref.read(sourceFilterProvider.notifier).set(value);
              }
            },
          ),
        ],
      ),
    );
  }

  IconData _getSourceIcon(SourceFilterOption option) {
    return switch (option) {
      SourceFilterOption.all => Icons.all_inclusive,
      SourceFilterOption.copilot => Icons.assistant,
      SourceFilterOption.claudeDesktop => Icons.chat_bubble_outline,
      SourceFilterOption.chatgpt => Icons.smart_toy,
    };
  }

  Color _getSourceColor(SourceFilterOption option) {
    return switch (option) {
      SourceFilterOption.all => Colors.grey,
      SourceFilterOption.copilot => Colors.blue,
      SourceFilterOption.claudeDesktop => Colors.orange,
      SourceFilterOption.chatgpt => Colors.teal,
    };
  }
}
