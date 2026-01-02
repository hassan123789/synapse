import 'package:flutter/material.dart';
import 'package:synapse_core/synapse_core.dart';
import '../theme/synapse_theme.dart';

/// 軽量版メモカード - パフォーマンス最適化済み
///
/// 最適化ポイント:
/// - 条件分岐を最小化
/// - ウィジェット階層を浅く
/// - constコンストラクタを活用
/// - RepaintBoundaryで再描画を分離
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
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final colorName = memo.color.name;
    final backgroundColor = colorName == 'none'
        ? theme.cardTheme.color
        : SynapseTheme.getMemoColor(colorName);

    // RepaintBoundary: 個別のカードの再描画を分離
    return RepaintBoundary(
      child: Card(
        color: backgroundColor,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header: タイトル + ピン
                _buildHeader(context, theme),

                const SizedBox(height: 8),

                // Preview: 最初のメッセージ
                Expanded(
                  child: Text(
                    memo.messages.isNotEmpty
                        ? memo.messages.first.content
                        : '',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.7),
                    ),
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),

                const SizedBox(height: 8),

                // Footer: 日付 + メッセージ数
                _buildFooter(context, theme, colorScheme),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, ThemeData theme) {
    return Row(
      children: [
        Expanded(
          child: Text(
            memo.title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (memo.isPinned)
          Icon(
            Icons.push_pin,
            size: 16,
            color: theme.colorScheme.primary,
          ),
      ],
    );
  }

  Widget _buildFooter(BuildContext context, ThemeData theme, ColorScheme colorScheme) {
    return Row(
      children: [
        Icon(
          _getSourceIcon(memo.source.platform),
          size: 14,
          color: theme.hintColor,
        ),
        const SizedBox(width: 4),
        Icon(
          Icons.chat_bubble_outline,
          size: 12,
          color: theme.hintColor,
        ),
        const SizedBox(width: 2),
        Text(
          '${memo.messages.length}',
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.hintColor,
          ),
        ),
        const Spacer(),
        Text(
          _formatDate(memo.capturedAt),
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.hintColor,
          ),
        ),
      ],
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
      return '${diff.inDays}d';
    } else {
      return '${date.month}/${date.day}';
    }
  }
}
