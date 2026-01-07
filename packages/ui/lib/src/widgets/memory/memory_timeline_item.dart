import 'package:flutter/material.dart';
import 'package:synapse_core/synapse_core.dart';

import 'package:synapse_ui/src/theme/tokens/tokens.dart';

import 'package:synapse_ui/src/widgets/memory/memory_category_badge.dart';

/// タイムライン表示用のメモリファクトアイテム
///
/// 時系列で事実を表示する際に使用
class MemoryTimelineItem extends StatelessWidget {
  const MemoryTimelineItem({
    required this.fact,
    this.isFirst = false,
    this.isLast = false,
    this.onTap,
    super.key,
  });

  final MemoryFact fact;
  final bool isFirst;
  final bool isLast;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // タイムラインバー
          SizedBox(
            width: 40,
            child: Column(
              children: [
                // 上部の線
                if (!isFirst)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: isDark
                          ? SynapseDarkColors.border
                          : SynapseLightColors.border,
                    ),
                  ),
                // ドット
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _getCategoryColor(fact.category, isDark),
                    border: Border.all(
                      color: isDark
                          ? SynapseDarkColors.surface
                          : SynapseLightColors.surface,
                      width: 2,
                    ),
                  ),
                ),
                // 下部の線
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: isDark
                          ? SynapseDarkColors.border
                          : SynapseLightColors.border,
                    ),
                  ),
              ],
            ),
          ),

          // コンテンツ
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(
                left: 8,
                right: 16,
                bottom: 16,
              ),
              child: Material(
                color: isDark
                    ? SynapseDarkColors.surface
                    : SynapseLightColors.surface,
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  onTap: onTap,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isDark
                            ? SynapseDarkColors.border
                            : SynapseLightColors.border,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ヘッダー: 日付 + カテゴリ
                        Row(
                          children: [
                            Text(
                              _formatDateTime(fact.createdAt),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onSurface.withAlpha(
                                  128,
                                ),
                              ),
                            ),
                            const Spacer(),
                            MemoryCategoryBadge(
                              category: fact.category,
                              size: MemoryCategoryBadgeSize.small,
                            ),
                          ],
                        ),

                        const SizedBox(height: 8),

                        // コンテンツ
                        Text(
                          fact.content,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            height: 1.5,
                          ),
                        ),

                        // フッター: 検証済みバッジ
                        if (fact.isVerified) ...[
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(
                                Icons.verified,
                                size: 14,
                                color: SynapsePrimitiveColors.green500,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '検証済み',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: SynapsePrimitiveColors.green600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getCategoryColor(FactCategory category, bool isDark) {
    switch (category) {
      case FactCategory.preference:
        return isDark
            ? SynapseDarkColors.memoPurple
            : SynapseLightColors.memoPurple;
      case FactCategory.skill:
        return isDark
            ? SynapseDarkColors.memoBlue
            : SynapseLightColors.memoBlue;
      case FactCategory.interest:
        return isDark
            ? SynapseDarkColors.memoGreen
            : SynapseLightColors.memoGreen;
      case FactCategory.goal:
        return isDark
            ? SynapseDarkColors.memoOrange
            : SynapseLightColors.memoOrange;
      case FactCategory.personal:
        return isDark
            ? SynapseDarkColors.memoYellow
            : SynapseLightColors.memoYellow;
      case FactCategory.work:
        return isDark ? SynapseDarkColors.memoRed : SynapseLightColors.memoRed;
      case FactCategory.other:
        return isDark
            ? SynapseDarkColors.surfaceTertiary
            : SynapseLightColors.surfaceTertiary;
    }
  }

  String _formatDateTime(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays == 0) {
      // 今日なら時刻も表示
      final hour = date.hour.toString().padLeft(2, '0');
      final minute = date.minute.toString().padLeft(2, '0');
      return '今日 $hour:$minute';
    } else if (diff.inDays == 1) {
      return '昨日';
    } else if (diff.inDays < 7) {
      return '${diff.inDays}日前';
    } else {
      return '${date.year}/${date.month}/${date.day}';
    }
  }
}

/// タイムラインのヘッダー（日付区切り）
class MemoryTimelineDateHeader extends StatelessWidget {
  const MemoryTimelineDateHeader({
    required this.date,
    this.factsCount,
    super.key,
  });

  final DateTime date;
  final int? factsCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: isDark
                  ? SynapseDarkColors.surfaceSecondary
                  : SynapseLightColors.surfaceSecondary,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.calendar_today,
                  size: 14,
                  color: theme.colorScheme.onSurface.withAlpha(128),
                ),
                const SizedBox(width: 6),
                Text(
                  _formatDateHeader(date),
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: SynapseFontWeight.medium,
                  ),
                ),
                if (factsCount != null) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: SynapsePrimitiveColors.indigo500.withAlpha(20),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '$factsCount件',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: SynapsePrimitiveColors.indigo600,
                        fontWeight: SynapseFontWeight.medium,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Divider(
              color: isDark
                  ? SynapseDarkColors.border
                  : SynapseLightColors.border,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDateHeader(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dateOnly = DateTime(date.year, date.month, date.day);
    final diff = today.difference(dateOnly);

    if (diff.inDays == 0) {
      return '今日';
    } else if (diff.inDays == 1) {
      return '昨日';
    } else if (diff.inDays < 7) {
      const weekdays = ['月', '火', '水', '木', '金', '土', '日'];
      return '${weekdays[date.weekday - 1]}曜日';
    } else if (date.year == now.year) {
      return '${date.month}月${date.day}日';
    } else {
      return '${date.year}年${date.month}月${date.day}日';
    }
  }
}
