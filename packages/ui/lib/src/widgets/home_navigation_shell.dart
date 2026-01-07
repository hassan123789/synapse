import 'package:flutter/material.dart';
import 'package:synapse_core/synapse_core.dart';

/// ホームナビゲーションの目的地
enum HomeDestination {
  /// 今日のダッシュボード
  today,

  /// すべてのメモ
  all,

  /// フラッシュバック（復習）
  flashback,

  /// 発見
  discover,

  /// メモリ設定（Knowledge Management）
  memory,
}

/// ホームナビゲーション設定
class HomeNavigationItem {
  const HomeNavigationItem({
    required this.destination,
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });
  final HomeDestination destination;
  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

/// Get default navigation items with localized labels
List<HomeNavigationItem> getDefaultHomeNavigationItems() => [
  HomeNavigationItem(
    destination: HomeDestination.today,
    icon: Icons.wb_sunny_outlined,
    selectedIcon: Icons.wb_sunny,
    label: t.navigation.today,
  ),
  HomeNavigationItem(
    destination: HomeDestination.all,
    icon: Icons.home_outlined,
    selectedIcon: Icons.home,
    label: t.navigation.all,
  ),
  HomeNavigationItem(
    destination: HomeDestination.flashback,
    icon: Icons.replay_outlined,
    selectedIcon: Icons.replay_circle_filled,
    label: t.navigation.flashback,
  ),
  HomeNavigationItem(
    destination: HomeDestination.discover,
    icon: Icons.explore_outlined,
    selectedIcon: Icons.explore,
    label: t.navigation.discover,
  ),
  const HomeNavigationItem(
    destination: HomeDestination.memory,
    icon: Icons.psychology_outlined,
    selectedIcon: Icons.psychology,
    label: 'Memory',
  ),
];

/// デフォルトのナビゲーションアイテム (deprecated: use getDefaultHomeNavigationItems())
@Deprecated('Use getDefaultHomeNavigationItems() for localized labels')
const kDefaultHomeNavigationItems = [
  HomeNavigationItem(
    destination: HomeDestination.today,
    icon: Icons.wb_sunny_outlined,
    selectedIcon: Icons.wb_sunny,
    label: 'Today',
  ),
  HomeNavigationItem(
    destination: HomeDestination.all,
    icon: Icons.home_outlined,
    selectedIcon: Icons.home,
    label: 'All',
  ),
  HomeNavigationItem(
    destination: HomeDestination.flashback,
    icon: Icons.replay_outlined,
    selectedIcon: Icons.replay_circle_filled,
    label: 'Flashback',
  ),
  HomeNavigationItem(
    destination: HomeDestination.discover,
    icon: Icons.explore_outlined,
    selectedIcon: Icons.explore,
    label: 'Discover',
  ),
];

/// レスポンシブホームナビゲーションシェル
///
/// デスクトップ: NavigationRail（左サイドバー）
/// モバイル/Web狭い: BottomNavigationBar
class HomeNavigationShell extends StatelessWidget {
  const HomeNavigationShell({
    required this.selectedDestination,
    required this.onDestinationChanged,
    required this.contentBuilder,
    super.key,
    List<HomeNavigationItem>? items,
    this.railBreakpoint = 600,
    this.appBar,
  }) : _items = items;

  /// 現在選択中の目的地
  final HomeDestination selectedDestination;

  /// 目的地変更コールバック
  final ValueChanged<HomeDestination> onDestinationChanged;

  /// ナビゲーションアイテム（nullの場合は getDefaultHomeNavigationItems() を使用）
  final List<HomeNavigationItem>? _items;

  /// ナビゲーションアイテム
  List<HomeNavigationItem> get items =>
      _items ?? getDefaultHomeNavigationItems();

  /// コンテンツビルダー
  final Widget Function(HomeDestination destination) contentBuilder;

  /// NavigationRailを使用する最小幅
  final double railBreakpoint;

  /// カスタムAppBar（オプション）
  final PreferredSizeWidget? appBar;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final useRail = constraints.maxWidth >= railBreakpoint;

        if (useRail) {
          return _buildRailLayout(context);
        } else {
          return _buildBottomNavLayout(context);
        }
      },
    );
  }

  Widget _buildRailLayout(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: appBar,
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: items.indexWhere(
              (i) => i.destination == selectedDestination,
            ),
            onDestinationSelected: (index) {
              onDestinationChanged(items[index].destination);
            },
            labelType: NavigationRailLabelType.all,
            backgroundColor: colorScheme.surface,
            destinations: items
                .map(
                  (item) => NavigationRailDestination(
                    icon: Icon(item.icon),
                    selectedIcon: Icon(item.selectedIcon),
                    label: Text(item.label),
                  ),
                )
                .toList(),
          ),
          const VerticalDivider(thickness: 1, width: 1),
          Expanded(child: contentBuilder(selectedDestination)),
        ],
      ),
    );
  }

  Widget _buildBottomNavLayout(BuildContext context) {
    return Scaffold(
      appBar: appBar,
      body: contentBuilder(selectedDestination),
      bottomNavigationBar: NavigationBar(
        selectedIndex: items.indexWhere(
          (i) => i.destination == selectedDestination,
        ),
        onDestinationSelected: (index) {
          onDestinationChanged(items[index].destination);
        },
        destinations: items
            .map(
              (item) => NavigationDestination(
                icon: Icon(item.icon),
                selectedIcon: Icon(item.selectedIcon),
                label: item.label,
              ),
            )
            .toList(),
      ),
    );
  }
}
