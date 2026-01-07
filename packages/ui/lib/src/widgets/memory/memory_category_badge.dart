import 'package:flutter/material.dart';
import 'package:synapse_core/synapse_core.dart';
import 'package:synapse_ui/src/theme/tokens/tokens.dart';

/// FactCategory を表示するバッジウィジェット
///
/// カテゴリに応じた色とアイコンを表示
class MemoryCategoryBadge extends StatelessWidget {
  const MemoryCategoryBadge({
    required this.category,
    this.size = MemoryCategoryBadgeSize.medium,
    this.showLabel = true,
    super.key,
  });

  final FactCategory category;
  final MemoryCategoryBadgeSize size;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final colors = _getCategoryColors(category, context);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: size.horizontalPadding,
        vertical: size.verticalPadding,
      ),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(size.borderRadius),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            colors.icon,
            size: size.iconSize,
            color: colors.foreground,
          ),
          if (showLabel) ...[
            SizedBox(width: size.spacing),
            Text(
              _getCategoryLabel(category),
              style: TextStyle(
                fontSize: size.fontSize,
                fontWeight: SynapseFontWeight.medium,
                color: colors.foreground,
              ),
            ),
          ],
        ],
      ),
    );
  }

  _CategoryColors _getCategoryColors(FactCategory category, BuildContext ctx) {
    final isDark = Theme.of(ctx).brightness == Brightness.dark;

    switch (category) {
      case FactCategory.preference:
        return _CategoryColors(
          background: isDark
              ? SynapseDarkColors.memoPurple.withAlpha(30)
              : SynapseLightColors.memoPurple.withAlpha(30),
          foreground: isDark
              ? SynapseDarkColors.memoPurple
              : SynapseLightColors.memoPurple,
          border: isDark
              ? SynapseDarkColors.memoPurple.withAlpha(80)
              : SynapseLightColors.memoPurple.withAlpha(80),
          icon: Icons.favorite_outline,
        );
      case FactCategory.skill:
        return _CategoryColors(
          background: isDark
              ? SynapseDarkColors.memoBlue.withAlpha(30)
              : SynapseLightColors.memoBlue.withAlpha(30),
          foreground: isDark
              ? SynapseDarkColors.memoBlue
              : SynapseLightColors.memoBlue,
          border: isDark
              ? SynapseDarkColors.memoBlue.withAlpha(80)
              : SynapseLightColors.memoBlue.withAlpha(80),
          icon: Icons.psychology_outlined,
        );
      case FactCategory.interest:
        return _CategoryColors(
          background: isDark
              ? SynapseDarkColors.memoGreen.withAlpha(30)
              : SynapseLightColors.memoGreen.withAlpha(30),
          foreground: isDark
              ? SynapseDarkColors.memoGreen
              : SynapseLightColors.memoGreen,
          border: isDark
              ? SynapseDarkColors.memoGreen.withAlpha(80)
              : SynapseLightColors.memoGreen.withAlpha(80),
          icon: Icons.interests_outlined,
        );
      case FactCategory.personal:
        return _CategoryColors(
          background: isDark
              ? SynapseDarkColors.memoBlue.withAlpha(30)
              : SynapseLightColors.memoBlue.withAlpha(30),
          foreground: isDark
              ? SynapseDarkColors.memoBlue
              : SynapseLightColors.memoBlue,
          border: isDark
              ? SynapseDarkColors.memoBlue.withAlpha(80)
              : SynapseLightColors.memoBlue.withAlpha(80),
          icon: Icons.person_outline,
        );
      case FactCategory.work:
        return _CategoryColors(
          background: isDark
              ? SynapseDarkColors.memoRed.withAlpha(30)
              : SynapseLightColors.memoRed.withAlpha(30),
          foreground: isDark
              ? SynapseDarkColors.memoRed
              : SynapseLightColors.memoRed,
          border: isDark
              ? SynapseDarkColors.memoRed.withAlpha(80)
              : SynapseLightColors.memoRed.withAlpha(80),
          icon: Icons.work_outline,
        );
      case FactCategory.other:
        return _CategoryColors(
          background: isDark
              ? SynapseDarkColors.surfaceSecondary
              : SynapseLightColors.surfaceSecondary,
          foreground: isDark
              ? SynapseDarkColors.textSecondary
              : SynapseLightColors.textSecondary,
          border: isDark ? SynapseDarkColors.border : SynapseLightColors.border,
          icon: Icons.more_horiz,
        );
      case FactCategory.goal:
        return _CategoryColors(
          background: isDark
              ? SynapseDarkColors.memoOrange.withAlpha(30)
              : SynapseLightColors.memoOrange.withAlpha(30),
          foreground: isDark
              ? SynapseDarkColors.memoOrange
              : SynapseLightColors.memoOrange,
          border: isDark
              ? SynapseDarkColors.memoOrange.withAlpha(80)
              : SynapseLightColors.memoOrange.withAlpha(80),
          icon: Icons.flag_outlined,
        );
    }
  }

  String _getCategoryLabel(FactCategory category) => category.displayName;
}

/// カテゴリバッジのサイズ
enum MemoryCategoryBadgeSize {
  small(
    iconSize: 12,
    fontSize: 10,
    horizontalPadding: 6,
    verticalPadding: 2,
    spacing: 3,
    borderRadius: 4,
  ),
  medium(
    iconSize: 14,
    fontSize: 12,
    horizontalPadding: 8,
    verticalPadding: 4,
    spacing: 4,
    borderRadius: 6,
  ),
  large(
    iconSize: 18,
    fontSize: 14,
    horizontalPadding: 12,
    verticalPadding: 6,
    spacing: 6,
    borderRadius: 8,
  )
  ;

  const MemoryCategoryBadgeSize({
    required this.iconSize,
    required this.fontSize,
    required this.horizontalPadding,
    required this.verticalPadding,
    required this.spacing,
    required this.borderRadius,
  });

  final double iconSize;
  final double fontSize;
  final double horizontalPadding;
  final double verticalPadding;
  final double spacing;
  final double borderRadius;
}

class _CategoryColors {
  const _CategoryColors({
    required this.background,
    required this.foreground,
    required this.border,
    required this.icon,
  });

  final Color background;
  final Color foreground;
  final Color border;
  final IconData icon;
}
