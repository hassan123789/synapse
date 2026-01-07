import 'package:flutter/material.dart';
import 'package:synapse_core/synapse_core.dart';

import 'package:synapse_ui/src/theme/tokens/tokens.dart';

import 'package:synapse_ui/src/widgets/memory/memory_category_badge.dart';

/// MemoryFact をチップとして表示するウィジェット
///
/// タップでファクト詳細を表示、長押しで編集メニューを表示
class MemoryFactChip extends StatelessWidget {
  const MemoryFactChip({
    required this.fact,
    this.onTap,
    this.onLongPress,
    this.showCategory = true,
    this.showConfidence = false,
    this.isSelected = false,
    this.maxLines = 2,
    super.key,
  });

  final MemoryFact fact;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool showCategory;
  final bool showConfidence;
  final bool isSelected;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final baseColor = isDark
        ? SynapseDarkColors.surface
        : SynapseLightColors.surface;
    final selectedColor = isDark
        ? SynapsePrimitiveColors.indigo900
        : SynapsePrimitiveColors.indigo50;
    final borderColor = isSelected
        ? (isDark
              ? SynapsePrimitiveColors.indigo400
              : SynapsePrimitiveColors.indigo500)
        : (isDark ? SynapseDarkColors.border : SynapseLightColors.border);

    return Material(
      color: isSelected ? selectedColor : baseColor,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: borderColor,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // ヘッダー: カテゴリ + 確信度
              if (showCategory || showConfidence)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      if (showCategory)
                        MemoryCategoryBadge(
                          category: fact.category,
                          size: MemoryCategoryBadgeSize.small,
                        ),
                      if (showCategory && showConfidence) const Spacer(),
                      if (showConfidence)
                        _ConfidenceIndicator(
                          confidence: fact.confidence,
                        ),
                    ],
                  ),
                ),

              // コンテンツ
              Text(
                fact.content,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: SynapseFontWeight.regular,
                  height: 1.4,
                ),
                maxLines: maxLines,
                overflow: TextOverflow.ellipsis,
              ),

              // フッター: 日付 + ソース
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  children: [
                    Icon(
                      Icons.access_time,
                      size: 12,
                      color: theme.colorScheme.onSurface.withAlpha(128),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _formatDate(fact.createdAt),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withAlpha(128),
                      ),
                    ),
                    if (fact.isVerified) ...[
                      const Spacer(),
                      const Icon(
                        Icons.verified,
                        size: 14,
                        color: SynapsePrimitiveColors.green500,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays == 0) {
      return '今日';
    } else if (diff.inDays == 1) {
      return '昨日';
    } else if (diff.inDays < 7) {
      return '${diff.inDays}日前';
    } else if (diff.inDays < 30) {
      return '${(diff.inDays / 7).floor()}週間前';
    } else {
      return '${date.month}/${date.day}';
    }
  }
}

/// 確信度インジケーター
class _ConfidenceIndicator extends StatelessWidget {
  const _ConfidenceIndicator({required this.confidence});

  final double confidence;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final percentage = (confidence * 100).round();

    final color = confidence >= 0.8
        ? SynapsePrimitiveColors.green500
        : confidence >= 0.5
        ? SynapsePrimitiveColors.amber500
        : SynapsePrimitiveColors.red500;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 40,
          height: 4,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(2),
            color: theme.colorScheme.surfaceContainerHighest,
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: confidence.clamp(0.0, 1.0),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2),
                color: color,
              ),
            ),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          '$percentage%',
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurface.withAlpha(128),
          ),
        ),
      ],
    );
  }
}
