import 'package:flutter/material.dart';
import 'package:synapse_core/synapse_core.dart';
import '../theme/synapse_theme.dart';

/// A card displaying an AI memo in Keep-style grid
class MemoCard extends StatelessWidget {
  final AIMemo memo;
  final VoidCallback? onTap;
  final VoidCallback? onPinToggle;
  final VoidCallback? onArchive;

  const MemoCard({
    super.key,
    required this.memo,
    this.onTap,
    this.onPinToggle,
    this.onArchive,
  });

  @override
  Widget build(BuildContext context) {
    final colorName = memo.color.name;
    final backgroundColor = colorName == 'none'
        ? Theme.of(context).cardTheme.color
        : SynapseTheme.getMemoColor(colorName);

    return Card(
      color: backgroundColor,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with title and pin
              Row(
                children: [
                  Expanded(
                    child: Text(
                      memo.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (memo.isPinned)
                    IconButton(
                      icon: const Icon(Icons.push_pin, size: 18),
                      onPressed: onPinToggle,
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                ],
              ),
              const SizedBox(height: 8),

              // Preview of first message
              if (memo.messages.isNotEmpty)
                Text(
                  memo.messages.first.content,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.color
                            ?.withValues(alpha: 0.7),
                      ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              const Spacer(),

              // Tags
              if (memo.tags.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: memo.tags.take(3).map((tag) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '#$tag',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    );
                  }).toList(),
                ),
              ],

              // Footer with source and date
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    _getSourceIcon(memo.source.platform),
                    size: 14,
                    color: Theme.of(context).hintColor,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _formatDate(memo.capturedAt),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Theme.of(context).hintColor,
                        ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getSourceIcon(AIPlatform platform) {
    switch (platform) {
      case AIPlatform.copilot:
        return Icons.assistant;
      case AIPlatform.claudeDesktop:
      case AIPlatform.claudeWeb:
        return Icons.chat_bubble_outline;
      case AIPlatform.chatgptWeb:
        return Icons.smart_toy_outlined;
      case AIPlatform.gemini:
        return Icons.auto_awesome;
      case AIPlatform.other:
        return Icons.chat;
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays == 0) {
      return 'Today';
    } else if (diff.inDays == 1) {
      return 'Yesterday';
    } else if (diff.inDays < 7) {
      return '${diff.inDays} days ago';
    } else {
      return '${date.month}/${date.day}';
    }
  }
}
