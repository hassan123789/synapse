import 'package:flutter/material.dart';
import 'package:synapse_core/synapse_core.dart';

import 'package:synapse_ui/src/theme/tokens/tokens.dart';
import 'package:synapse_ui/src/widgets/memory/memory_category_badge.dart';

/// メモリ統計を表示するカードウィジェット
///
/// ダッシュボードやサイドパネルに統計情報を表示
class MemoryStatisticsCard extends StatelessWidget {
  const MemoryStatisticsCard({
    required this.totalFacts,
    required this.totalLinks,
    required this.totalEntities,
    this.factsByCategory,
    this.verifiedFacts,
    this.showCategoryBreakdown = true,
    this.onTap,
    super.key,
  });

  /// MemoryStatistics モデルから構築するファクトリコンストラクタ
  factory MemoryStatisticsCard.fromStatistics({
    required MemoryStatistics statistics,
    bool showCategoryBreakdown = true,
    VoidCallback? onTap,
    Key? key,
  }) {
    return MemoryStatisticsCard(
      key: key,
      totalFacts: statistics.totalFacts,
      totalLinks: statistics.totalLinks,
      totalEntities: statistics.totalEntities,
      factsByCategory: statistics.factsByCategory,
      verifiedFacts: statistics.verifiedFacts,
      showCategoryBreakdown: showCategoryBreakdown,
      onTap: onTap,
    );
  }

  final int totalFacts;
  final int totalLinks;
  final int totalEntities;
  final Map<FactCategory, int>? factsByCategory;
  final int? verifiedFacts;
  final bool showCategoryBreakdown;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Material(
      color: isDark ? SynapseDarkColors.surface : SynapseLightColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark
                  ? SynapseDarkColors.border
                  : SynapseLightColors.border,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ヘッダー
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: SynapsePrimitiveColors.indigo500.withAlpha(20),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.psychology,
                      color: SynapsePrimitiveColors.indigo500,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'メモリ統計',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: SynapseFontWeight.semiBold,
                      ),
                    ),
                  ),
                  if (onTap != null)
                    Icon(
                      Icons.chevron_right,
                      color: theme.colorScheme.onSurface.withAlpha(100),
                    ),
                ],
              ),

              const SizedBox(height: 16),

              // 統計グリッド
              Row(
                children: [
                  Expanded(
                    child: _StatItem(
                      icon: Icons.lightbulb_outline,
                      label: '事実',
                      value: totalFacts,
                      color: SynapsePrimitiveColors.amber500,
                    ),
                  ),
                  Expanded(
                    child: _StatItem(
                      icon: Icons.link,
                      label: 'リンク',
                      value: totalLinks,
                      color: SynapsePrimitiveColors.teal500,
                    ),
                  ),
                  Expanded(
                    child: _StatItem(
                      icon: Icons.person_outline,
                      label: 'エンティティ',
                      value: totalEntities,
                      color: SynapsePrimitiveColors.violet500,
                    ),
                  ),
                ],
              ),

              // 検証済み事実
              if (verifiedFacts != null) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(
                      Icons.verified,
                      size: 14,
                      color: SynapsePrimitiveColors.green500,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '$verifiedFacts件の検証済み事実',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: SynapsePrimitiveColors.green600,
                      ),
                    ),
                  ],
                ),
              ],

              // カテゴリ内訳
              if (showCategoryBreakdown &&
                  factsByCategory != null &&
                  factsByCategory!.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Divider(height: 1),
                const SizedBox(height: 12),
                Text(
                  'カテゴリ別',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: SynapseFontWeight.medium,
                    color: theme.colorScheme.onSurface.withAlpha(128),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: factsByCategory!.entries
                      .where((e) => e.value > 0)
                      .map(
                        (e) => _CategoryStat(
                          category: e.key,
                          count: e.value,
                        ),
                      )
                      .toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// 統計アイテム
class _StatItem extends StatelessWidget {
  const _StatItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withAlpha(20),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(height: 6),
        Text(
          value.toString(),
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: SynapseFontWeight.bold,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface.withAlpha(128),
          ),
        ),
      ],
    );
  }
}

/// カテゴリ別統計
class _CategoryStat extends StatelessWidget {
  const _CategoryStat({required this.category, required this.count});

  final FactCategory category;
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        MemoryCategoryBadge(
          category: category,
          size: MemoryCategoryBadgeSize.small,
          showLabel: false,
        ),
        const SizedBox(width: 4),
        Text(
          count.toString(),
          style: theme.textTheme.bodySmall?.copyWith(
            fontWeight: SynapseFontWeight.medium,
          ),
        ),
      ],
    );
  }
}

/// ミニ統計バッジ（メモカード内表示用）
class MemoryStatsBadge extends StatelessWidget {
  const MemoryStatsBadge({
    required this.factsCount,
    this.linksCount,
    super.key,
  });

  final int factsCount;
  final int? linksCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (factsCount == 0 && (linksCount ?? 0) == 0) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: isDark
            ? SynapsePrimitiveColors.indigo900.withAlpha(50)
            : SynapsePrimitiveColors.indigo50,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.psychology,
            size: 12,
            color: SynapsePrimitiveColors.indigo500,
          ),
          const SizedBox(width: 4),
          Text(
            factsCount.toString(),
            style: theme.textTheme.labelSmall?.copyWith(
              color: SynapsePrimitiveColors.indigo600,
              fontWeight: SynapseFontWeight.medium,
            ),
          ),
          if (linksCount != null && linksCount! > 0) ...[
            const SizedBox(width: 6),
            const Icon(
              Icons.link,
              size: 10,
              color: SynapsePrimitiveColors.indigo400,
            ),
            const SizedBox(width: 2),
            Text(
              linksCount.toString(),
              style: theme.textTheme.labelSmall?.copyWith(
                color: SynapsePrimitiveColors.indigo500,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
