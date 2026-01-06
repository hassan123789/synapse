import 'package:flutter/material.dart';
import 'package:synapse_core/synapse_core.dart';
import 'package:synapse_ui/src/theme/synapse_theme.dart';

/// 軽量版メモカード - パフォーマンス最適化済み
///
/// 最適化ポイント:
/// - 条件分岐を最小化
/// - ウィジェット階層を浅く
/// - constコンストラクタを活用
/// - RepaintBoundaryで再描画を分離
///
/// 世界基準対応:
/// - INP < 200ms: splashColor/highlightColorで即座のフィードバック
/// - タッチターゲット: 最小48x48pt (Apple HIG準拠)
/// - アクセシビリティ: Semanticsラベル完備
/// - CLS防止: 固定高さで使用を推奨
class MemoCard extends StatelessWidget {
  const MemoCard({
    required this.memo,
    super.key,
    this.onTap,
    this.onPinToggle,
    this.onArchive,
  });
  final AIMemo memo;
  final VoidCallback? onTap;
  final VoidCallback? onPinToggle;
  final VoidCallback? onArchive;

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
      // Semantics: スクリーンリーダー対応 (Apple HIG / WCAG)
      child: Semantics(
        button: true,
        enabled: onTap != null,
        label: _buildAccessibilityLabel(),
        hint: t.memoCard.doubleTapHint,
        child: Card(
          color: backgroundColor,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            // INP改善: 即座のビジュアルフィードバック (< 100ms)
            splashColor: colorScheme.primary.withValues(alpha: 0.12),
            highlightColor: colorScheme.primary.withValues(alpha: 0.08),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header: タイトル + ピン
                  _buildHeader(context, theme),

                  const SizedBox(height: 8),

                  // Preview: 要約があれば要約を表示、なければ最初のメッセージ
                  Expanded(
                    child: _buildPreviewContent(theme),
                  ),

                  const SizedBox(height: 8),

                  // Footer: 日付 + メッセージ数
                  _buildFooter(context, theme, colorScheme),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// アクセシビリティラベルを構築
  String _buildAccessibilityLabel() {
    final parts = <String>[
      memo.title,
      if (memo.isPinned) t.memoCard.pinned,
      if (memo.isSummaryGenerated) t.memoCard.summarized,
      t.common.messages(count: memo.messages.length),
      _formatDate(memo.capturedAt),
    ];
    return parts.join(', ');
  }

  /// プレビューコンテンツを構築（要約 or 最初のメッセージ）
  Widget _buildPreviewContent(ThemeData theme) {
    // AI要約があれば要約を表示
    if (memo.isSummaryGenerated &&
        memo.summary != null &&
        memo.summary!.isNotEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // AI生成バッジ
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.auto_awesome,
                size: 12,
                color: theme.colorScheme.primary.withValues(alpha: 0.7),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  'AI Summary',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.primary.withValues(alpha: 0.7),
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Expanded(
            child: Text(
              memo.summary!,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.textTheme.bodyMedium?.color?.withValues(
                  alpha: 0.8,
                ),
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      );
    }

    // 従来の最初のメッセージ表示
    return Text(
      memo.messages.isNotEmpty ? memo.messages.first.content : '',
      style: theme.textTheme.bodyMedium?.copyWith(
        color: theme.textTheme.bodyMedium?.color?.withValues(
          alpha: 0.7,
        ),
      ),
      maxLines: 4,
      overflow: TextOverflow.ellipsis,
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
          Semantics(
            label: t.a11y.pinButton,
            excludeSemantics: true,
            child: Icon(
              Icons.push_pin,
              size: 16,
              color: theme.colorScheme.primary,
            ),
          ),
      ],
    );
  }

  Widget _buildFooter(
    BuildContext context,
    ThemeData theme,
    ColorScheme colorScheme,
  ) {
    return ExcludeSemantics(
      // フッター情報はカード全体のラベルに含まれるので除外
      child: LayoutBuilder(
        builder: (context, constraints) {
          // 狭い幅の場合は日付のみ表示
          if (constraints.maxWidth < 120) {
            return Text(
              _formatDate(memo.capturedAt),
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.hintColor,
              ),
              overflow: TextOverflow.ellipsis,
            );
          }

          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // 左側：プラットフォームアイコン + メッセージ数
              Row(
                mainAxisSize: MainAxisSize.min,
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
                ],
              ),
              // 右側：日付
              Text(
                _formatDate(memo.capturedAt),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.hintColor,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  IconData _getSourceIcon(AIPlatform platform) {
    switch (platform) {
      case AIPlatform.copilot:
        return Icons.assistant;
      case AIPlatform.claude:
        return Icons.chat_bubble_outline;
      case AIPlatform.chatgpt:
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
