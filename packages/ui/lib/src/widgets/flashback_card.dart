import 'package:flutter/material.dart';
import 'package:synapse_core/synapse_core.dart';

/// Flashback カードウィジェット
///
/// Daily Flashback で使用するスワイプ可能なカード
/// Tinder風のインタラクションを提供
class FlashbackCardWidget extends StatelessWidget {
  const FlashbackCardWidget({
    required this.memo,
    required this.type,
    super.key,
    this.label,
    this.onRating,
    this.onTap,
  });

  /// 表示するメモ
  final AIMemo memo;

  /// Flashback タイプ
  final FlashbackType type;

  /// ラベル（例: "1年前の今日"）
  final String? label;

  /// 復習評価コールバック
  final void Function(ReviewRating rating)? onRating;

  /// タップ時コールバック（詳細表示）
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ヘッダー: タイプラベル
              _buildHeader(theme, colorScheme),

              const SizedBox(height: 12),

              // タイトル
              Text(
                memo.title,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),

              const SizedBox(height: 8),

              // サマリーまたは最初のメッセージ
              Expanded(
                child: Text(
                  memo.summary ??
                      (memo.messages.isNotEmpty
                          ? memo.messages.first.content
                          : ''),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.textTheme.bodyMedium?.color?.withValues(
                      alpha: 0.7,
                    ),
                  ),
                  overflow: TextOverflow.fade,
                ),
              ),

              const SizedBox(height: 12),

              // フッター: 日付 + ソース
              _buildFooter(theme),

              // 評価ボタン（FSRS用）
              if (type == FlashbackType.spacedRepetition && onRating != null)
                _buildRatingButtons(colorScheme),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme, ColorScheme colorScheme) {
    final (icon, color, text) = _getTypeInfo(colorScheme);

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 4),
              Text(
                label ?? text,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const Spacer(),
        Icon(
          _getSourceIcon(memo.source.platform),
          size: 16,
          color: theme.hintColor,
        ),
      ],
    );
  }

  (IconData, Color, String) _getTypeInfo(ColorScheme colorScheme) {
    switch (type) {
      case FlashbackType.spacedRepetition:
        return (Icons.psychology, colorScheme.primary, t.flashback.review);
      case FlashbackType.serendipity:
        return (
          Icons.auto_awesome,
          colorScheme.tertiary,
          t.flashback.rediscovery,
        );
      case FlashbackType.timeCapsule:
        return (Icons.history, colorScheme.secondary, t.flashback.timeCapsule);
      case FlashbackType.relatedDiscovery:
        return (Icons.link, colorScheme.primary, t.flashback.related);
    }
  }

  Widget _buildFooter(ThemeData theme) {
    return Row(
      children: [
        Icon(Icons.calendar_today, size: 12, color: theme.hintColor),
        const SizedBox(width: 4),
        Text(
          _formatDate(memo.capturedAt),
          style: theme.textTheme.labelSmall?.copyWith(color: theme.hintColor),
        ),
        const Spacer(),
        Icon(Icons.chat_bubble_outline, size: 12, color: theme.hintColor),
        const SizedBox(width: 4),
        Text(
          '${memo.messages.length}',
          style: theme.textTheme.labelSmall?.copyWith(color: theme.hintColor),
        ),
      ],
    );
  }

  Widget _buildRatingButtons(ColorScheme colorScheme) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Wrap(
        alignment: WrapAlignment.spaceEvenly,
        spacing: 8,
        runSpacing: 8,
        children: [
          _RatingButton(
            icon: Icons.close,
            label: t.flashback.forgot,
            color: colorScheme.error,
            onTap: () => onRating?.call(ReviewRating.again),
          ),
          _RatingButton(
            icon: Icons.thumb_down_outlined,
            label: t.flashback.hard,
            color: colorScheme.tertiary,
            onTap: () => onRating?.call(ReviewRating.hard),
          ),
          _RatingButton(
            icon: Icons.thumb_up_outlined,
            label: t.flashback.remember,
            color: colorScheme.primary,
            onTap: () => onRating?.call(ReviewRating.good),
          ),
          _RatingButton(
            icon: Icons.check,
            label: t.flashback.easy,
            color: colorScheme.secondary,
            onTap: () => onRating?.call(ReviewRating.easy),
          ),
        ],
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
    return '${date.year}/${date.month}/${date.day}';
  }
}

class _RatingButton extends StatelessWidget {
  const _RatingButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  color: color,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
