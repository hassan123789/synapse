import 'package:flutter/material.dart';
import 'package:synapse_core/synapse_core.dart';

import 'package:synapse_ui/src/theme/tokens/tokens.dart';

import 'package:synapse_ui/src/widgets/memory/memory_category_badge.dart';
import 'package:synapse_ui/src/widgets/memory/memory_fact_chip.dart';

/// メモリコンテキストパネル
///
/// メモ詳細画面やAIチャットに関連メモリ情報を表示する
/// 折りたたみ可能なパネル
class MemoryContextPanel extends StatefulWidget {
  const MemoryContextPanel({
    required this.facts,
    this.title = '関連メモリ',
    this.subtitle,
    this.isExpandedByDefault = false,
    this.onFactTap,
    this.maxVisibleFacts = 5,
    super.key,
  });

  final List<MemoryFact> facts;
  final String title;
  final String? subtitle;
  final bool isExpandedByDefault;
  final void Function(MemoryFact)? onFactTap;
  final int maxVisibleFacts;

  @override
  State<MemoryContextPanel> createState() => _MemoryContextPanelState();
}

class _MemoryContextPanelState extends State<MemoryContextPanel>
    with SingleTickerProviderStateMixin {
  late bool _isExpanded;
  late final AnimationController _controller;
  late final Animation<double> _rotationAnimation;
  late final Animation<double> _expansionAnimation;

  @override
  void initState() {
    super.initState();
    _isExpanded = widget.isExpandedByDefault;

    _controller = AnimationController(
      duration: SynapseDurations.medium,
      vsync: this,
    );

    if (_isExpanded) {
      _controller.value = 1.0;
    }

    _rotationAnimation =
        Tween<double>(
          begin: 0,
          end: 0.5,
        ).animate(
          CurvedAnimation(
            parent: _controller,
            curve: SynapseCurves.standard,
          ),
        );

    _expansionAnimation = CurvedAnimation(
      parent: _controller,
      curve: SynapseCurves.standard,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (widget.facts.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      decoration: BoxDecoration(
        color: isDark
            ? SynapseDarkColors.surfaceSecondary
            : SynapseLightColors.surfaceSecondary,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? SynapseDarkColors.border : SynapseLightColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ヘッダー（タップで展開/折りたたみ）
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: _toggle,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: SynapsePrimitiveColors.indigo500.withAlpha(20),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(
                        Icons.psychology,
                        size: 16,
                        color: SynapsePrimitiveColors.indigo500,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                widget.title,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: SynapseFontWeight.semiBold,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: SynapsePrimitiveColors.indigo500
                                      .withAlpha(20),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  '${widget.facts.length}',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: SynapsePrimitiveColors.indigo600,
                                    fontWeight: SynapseFontWeight.medium,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (widget.subtitle != null)
                            Text(
                              widget.subtitle!,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurface.withAlpha(
                                  128,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    RotationTransition(
                      turns: _rotationAnimation,
                      child: Icon(
                        Icons.keyboard_arrow_down,
                        color: theme.colorScheme.onSurface.withAlpha(128),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // コンテンツ
          SizeTransition(
            sizeFactor: _expansionAnimation,
            axisAlignment: -1,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      // カテゴリ別グループ
                      _buildCategorySummary(theme),
                      const SizedBox(height: 12),
                      // 事実リスト
                      ...widget.facts
                          .take(widget.maxVisibleFacts)
                          .map(
                            (fact) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: MemoryFactChip(
                                fact: fact,
                                onTap: widget.onFactTap != null
                                    ? () => widget.onFactTap!(fact)
                                    : null,
                              ),
                            ),
                          ),
                      // もっと見る
                      if (widget.facts.length > widget.maxVisibleFacts)
                        _buildShowMoreButton(theme),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategorySummary(ThemeData theme) {
    // カテゴリごとにグループ化
    final categoryMap = <FactCategory, int>{};
    for (final fact in widget.facts) {
      categoryMap[fact.category] = (categoryMap[fact.category] ?? 0) + 1;
    }

    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: categoryMap.entries.map((e) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            MemoryCategoryBadge(
              category: e.key,
              size: MemoryCategoryBadgeSize.small,
              showLabel: false,
            ),
            const SizedBox(width: 4),
            Text(
              e.value.toString(),
              style: theme.textTheme.labelSmall?.copyWith(
                fontWeight: SynapseFontWeight.medium,
              ),
            ),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildShowMoreButton(ThemeData theme) {
    final remaining = widget.facts.length - widget.maxVisibleFacts;
    return TextButton.icon(
      onPressed: () {
        // TODO: 全件表示のダイアログまたは画面遷移
      },
      icon: const Icon(Icons.expand_more, size: 18),
      label: Text('他 $remaining 件を表示'),
      style: TextButton.styleFrom(
        foregroundColor: SynapsePrimitiveColors.indigo500,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
    );
  }
}

/// コンパクトなメモリコンテキストバー
///
/// AIチャットの入力欄上部などに表示する
class MemoryContextBar extends StatelessWidget {
  const MemoryContextBar({
    required this.factsCount,
    this.isActive = true,
    this.onTap,
    super.key,
  });

  final int factsCount;
  final bool isActive;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (factsCount == 0) {
      return const SizedBox.shrink();
    }

    return Material(
      color: isActive
          ? (isDark
                ? SynapsePrimitiveColors.indigo900.withAlpha(30)
                : SynapsePrimitiveColors.indigo50)
          : (isDark
                ? SynapseDarkColors.surfaceSecondary
                : SynapseLightColors.surfaceSecondary),
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 8,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.psychology,
                size: 16,
                color: isActive
                    ? SynapsePrimitiveColors.indigo500
                    : theme.colorScheme.onSurface.withAlpha(128),
              ),
              const SizedBox(width: 8),
              Text(
                'メモリ: $factsCount件の関連事実',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: isActive
                      ? SynapsePrimitiveColors.indigo600
                      : theme.colorScheme.onSurface.withAlpha(180),
                  fontWeight: SynapseFontWeight.medium,
                ),
              ),
              if (onTap != null) ...[
                const SizedBox(width: 4),
                Icon(
                  Icons.chevron_right,
                  size: 16,
                  color: isActive
                      ? SynapsePrimitiveColors.indigo500
                      : theme.colorScheme.onSurface.withAlpha(100),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
