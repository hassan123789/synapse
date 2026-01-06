import 'package:flutter/material.dart';

import 'package:synapse_ui/src/theme/tokens/spacing.dart';

/// サイドバー定数
abstract final class SynapseSidebarConstants {
  /// 展開時の幅
  static const double expandedWidth = 240;

  /// 折りたたみ時の幅
  static const double collapsedWidth = 64;

  /// アイテムの高さ
  static const double itemHeight = 40;

  /// アイコンサイズ
  static const double iconSize = 20;
}

/// Collapsible Sidebar - Linear/Notion スタイル
///
/// 世界基準 2025:
/// - 240px 展開、64px 折りたたみ
/// - アイコン + ラベル
/// - Primary / Secondary ナビゲーション分離
/// - アニメーション付き
class SynapseSidebar extends StatelessWidget {
  /// ナビゲーション先のリスト
  final List<SidebarItem> items;

  /// セカンダリアクション (Settings, Import など)
  final List<SidebarItem> secondaryItems;

  /// 現在選択中のインデックス
  final int selectedIndex;

  /// 選択変更時のコールバック
  final ValueChanged<int>? onItemSelected;

  /// セカンダリアイテム選択時のコールバック
  final ValueChanged<int>? onSecondaryItemSelected;

  /// 展開状態
  final bool expanded;

  /// トグルコールバック
  final VoidCallback? onToggle;

  /// ヘッダーウィジェット (ロゴなど)
  final Widget? header;

  /// フッターウィジェット
  final Widget? footer;

  const SynapseSidebar({
    required this.items,
    super.key,
    this.secondaryItems = const [],
    this.selectedIndex = 0,
    this.onItemSelected,
    this.onSecondaryItemSelected,
    this.expanded = true,
    this.onToggle,
    this.header,
    this.footer,
  });

  /// 展開状態とトグルコールバックを変更したコピーを作成
  SynapseSidebar copyWith({
    bool? expanded,
    VoidCallback? onToggle,
  }) {
    return SynapseSidebar(
      items: items,
      secondaryItems: secondaryItems,
      selectedIndex: selectedIndex,
      onItemSelected: onItemSelected,
      onSecondaryItemSelected: onSecondaryItemSelected,
      expanded: expanded ?? this.expanded,
      onToggle: onToggle ?? this.onToggle,
      header: header,
      footer: footer,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ColoredBox(
      color: colorScheme.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          if (header != null)
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: expanded ? SynapseSpacing.lg : SynapseSpacing.sm,
                vertical: SynapseSpacing.md,
              ),
              child: header,
            ),

          // Primary Navigation
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(
                horizontal: SynapseSpacing.sm,
                vertical: SynapseSpacing.sm,
              ),
              children: [
                // Primary Items
                ...items.asMap().entries.map((entry) {
                  final index = entry.key;
                  final item = entry.value;
                  final isSelected = index == selectedIndex;

                  return _SidebarItemTile(
                    item: item,
                    expanded: expanded,
                    isSelected: isSelected,
                    onTap: () => onItemSelected?.call(index),
                  );
                }),

                // Divider between primary and secondary
                if (secondaryItems.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: SynapseSpacing.md,
                    ),
                    child: Divider(
                      height: 1,
                      color: colorScheme.outlineVariant,
                    ),
                  ),

                  // Secondary Items
                  ...secondaryItems.asMap().entries.map((entry) {
                    final index = entry.key;
                    final item = entry.value;

                    return _SidebarItemTile(
                      item: item,
                      expanded: expanded,
                      isSelected: false,
                      onTap: () => onSecondaryItemSelected?.call(index),
                    );
                  }),
                ],
              ],
            ),
          ),

          // Footer with collapse toggle
          Padding(
            padding: const EdgeInsets.all(SynapseSpacing.sm),
            child: Column(
              children: [
                ?footer,

                // Collapse Toggle
                _CollapseToggle(
                  expanded: expanded,
                  onToggle: onToggle,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// サイドバーアイテム
class SidebarItem {
  /// アイコン (未選択時)
  final IconData icon;

  /// アイコン (選択時)
  final IconData? selectedIcon;

  /// ラベル
  final String label;

  /// バッジ (通知数など)
  final int? badge;

  /// サブタイトル
  final String? subtitle;

  const SidebarItem({
    required this.icon,
    required this.label,
    this.selectedIcon,
    this.badge,
    this.subtitle,
  });
}

/// サイドバーアイテムタイル
class _SidebarItemTile extends StatefulWidget {
  final SidebarItem item;
  final bool expanded;
  final bool isSelected;
  final VoidCallback? onTap;

  const _SidebarItemTile({
    required this.item,
    required this.expanded,
    required this.isSelected,
    this.onTap,
  });

  @override
  State<_SidebarItemTile> createState() => _SidebarItemTileState();
}

class _SidebarItemTileState extends State<_SidebarItemTile> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final iconColor = widget.isSelected
        ? colorScheme.primary
        : _isHovered
        ? colorScheme.onSurface
        : colorScheme.onSurfaceVariant;

    final textColor = widget.isSelected
        ? colorScheme.primary
        : _isHovered
        ? colorScheme.onSurface
        : colorScheme.onSurfaceVariant;

    final backgroundColor = widget.isSelected
        ? colorScheme.primaryContainer.withValues(alpha: 0.5)
        : _isHovered
        ? colorScheme.surfaceContainerHighest
        : Colors.transparent;

    return Semantics(
      label: widget.item.label,
      selected: widget.isSelected,
      button: true,
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            height: SynapseSidebarConstants.itemHeight,
            margin: const EdgeInsets.only(bottom: SynapseSpacing.xxs),
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: widget.expanded
                ? _buildExpandedContent(iconColor, textColor, textTheme)
                : _buildCollapsedContent(iconColor),
          ),
        ),
      ),
    );
  }

  Widget _buildExpandedContent(
    Color iconColor,
    Color textColor,
    TextTheme textTheme,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: SynapseSpacing.md),
      child: Row(
        children: [
          Icon(
            widget.isSelected
                ? (widget.item.selectedIcon ?? widget.item.icon)
                : widget.item.icon,
            size: SynapseSidebarConstants.iconSize,
            color: iconColor,
          ),
          const SizedBox(width: SynapseSpacing.md),
          Expanded(
            child: Text(
              widget.item.label,
              style: textTheme.bodyMedium?.copyWith(
                color: textColor,
                fontWeight: widget.isSelected
                    ? FontWeight.w600
                    : FontWeight.normal,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (widget.item.badge != null && widget.item.badge! > 0)
            _Badge(count: widget.item.badge!),
        ],
      ),
    );
  }

  Widget _buildCollapsedContent(Color iconColor) {
    return Tooltip(
      message: widget.item.label,
      preferBelow: false,
      child: Center(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Icon(
              widget.isSelected
                  ? (widget.item.selectedIcon ?? widget.item.icon)
                  : widget.item.icon,
              size: SynapseSidebarConstants.iconSize,
              color: iconColor,
            ),
            if (widget.item.badge != null && widget.item.badge! > 0)
              Positioned(
                top: -4,
                right: -8,
                child: _Badge(count: widget.item.badge!, small: true),
              ),
          ],
        ),
      ),
    );
  }
}

/// バッジウィジェット
class _Badge extends StatelessWidget {
  final int count;
  final bool small;

  const _Badge({
    required this.count,
    this.small = false,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final displayCount = count > 99 ? '99+' : count.toString();
    final size = small ? 16.0 : 20.0;
    final fontSize = small ? 10.0 : 11.0;

    return Container(
      constraints: BoxConstraints(
        minWidth: size,
        minHeight: size,
      ),
      padding: EdgeInsets.symmetric(horizontal: small ? 4 : 6),
      decoration: BoxDecoration(
        color: colorScheme.error,
        borderRadius: BorderRadius.circular(size / 2),
      ),
      child: Center(
        child: Text(
          displayCount,
          style: TextStyle(
            color: colorScheme.onError,
            fontSize: fontSize,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

/// 折りたたみトグルボタン
class _CollapseToggle extends StatelessWidget {
  final bool expanded;
  final VoidCallback? onToggle;

  const _CollapseToggle({
    required this.expanded,
    this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Semantics(
      label: expanded ? 'サイドバーを折りたたむ' : 'サイドバーを展開する',
      button: true,
      child: Tooltip(
        message: expanded ? 'サイドバーを折りたたむ (Ctrl+B)' : 'サイドバーを展開する (Ctrl+B)',
        child: InkWell(
          onTap: onToggle,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            height: SynapseSidebarConstants.itemHeight,
            padding: const EdgeInsets.symmetric(horizontal: SynapseSpacing.md),
            child: Row(
              mainAxisAlignment: expanded
                  ? MainAxisAlignment.start
                  : MainAxisAlignment.center,
              children: [
                AnimatedRotation(
                  turns: expanded ? 0 : 0.5,
                  duration: const Duration(milliseconds: 200),
                  child: Icon(
                    Icons.keyboard_double_arrow_left,
                    size: SynapseSidebarConstants.iconSize,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                if (expanded) ...[
                  const SizedBox(width: SynapseSpacing.md),
                  Text(
                    '折りたたむ',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
