import 'package:flutter/material.dart';
import 'package:synapse_core/synapse_core.dart';
import 'package:synapse_ui/synapse_ui.dart';

/// 共通ホームスクリーン - AppShell + SynapseSidebar 構造
///
/// Desktop/Web で共通のナビゲーション構造を提供:
/// - Collapsible Sidebar
/// - Command Palette (⌘K)
/// - 統合ヘッダー
///
/// 使用例:
/// ```dart
/// SharedHomeScreen(
///   selectedDestination: homeDestination,
///   onDestinationChanged: (dest) => ref.read(homeDestinationProvider.notifier).set(dest),
///   sidebarExpanded: sidebarExpanded,
///   onSidebarExpandedChanged: (expanded) => ref.read(sidebarExpandedProvider.notifier).set(expanded),
///   titleBar: const TitleBar(), // Desktop only
///   commandPaletteConfig: CommandPaletteConfig(...), // optional
///   contentBuilder: (destination) => switch (destination) { ... },
///   onSettingsTap: () => Navigator.push(...),
/// )
/// ```
class SharedHomeScreen extends StatelessWidget {
  const SharedHomeScreen({
    required this.selectedDestination,
    required this.onDestinationChanged,
    required this.contentBuilder,
    super.key,
    this.sidebarExpanded = true,
    this.onSidebarExpandedChanged,
    this.titleBar,
    this.commandPaletteConfig,
    this.onSettingsTap,
    this.onImportTap,
    this.sidebarHeader,
    this.sidebarFooter,
    this.includeTodayTab = true,
  });

  /// 現在選択中の目的地
  final HomeDestination selectedDestination;

  /// 目的地変更コールバック
  final ValueChanged<HomeDestination> onDestinationChanged;

  /// サイドバー展開状態
  final bool sidebarExpanded;

  /// サイドバー展開状態変更コールバック
  final ValueChanged<bool>? onSidebarExpandedChanged;

  /// カスタムタイトルバー (Windows用など)
  final Widget? titleBar;

  /// Command Palette 設定
  final CommandPaletteConfig? commandPaletteConfig;

  /// コンテンツビルダー
  final Widget Function(HomeDestination destination) contentBuilder;

  /// 設定画面へ遷移
  final VoidCallback? onSettingsTap;

  /// インポート画面へ遷移
  final VoidCallback? onImportTap;

  /// サイドバーヘッダー
  final Widget? sidebarHeader;

  /// サイドバーフッター
  final Widget? sidebarFooter;

  /// Today タブを含めるか（Desktop: true, Web: false にできる）
  final bool includeTodayTab;

  /// サイドバーアイテムを取得
  List<SidebarItem> get _sidebarItems {
    return [
      if (includeTodayTab)
        SidebarItem(
          icon: Icons.wb_sunny_outlined,
          selectedIcon: Icons.wb_sunny,
          label: t.navigation.today,
        ),
      SidebarItem(
        icon: Icons.folder_outlined,
        selectedIcon: Icons.folder,
        label: t.navigation.all,
      ),
      SidebarItem(
        icon: Icons.replay_outlined,
        selectedIcon: Icons.replay_circle_filled,
        label: t.navigation.flashback,
      ),
      SidebarItem(
        icon: Icons.explore_outlined,
        selectedIcon: Icons.explore,
        label: t.navigation.discover,
      ),
      const SidebarItem(
        icon: Icons.psychology_outlined,
        selectedIcon: Icons.psychology,
        label: 'Memory',
      ),
    ];
  }

  /// 利用可能な目的地リスト
  List<HomeDestination> get _availableDestinations {
    return [
      if (includeTodayTab) HomeDestination.today,
      HomeDestination.all,
      HomeDestination.flashback,
      HomeDestination.discover,
      HomeDestination.memory,
    ];
  }

  int get _selectedIndex {
    final index = _availableDestinations.indexOf(selectedDestination);
    return index >= 0 ? index : 0;
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      titleBar: titleBar,
      initialSidebarExpanded: sidebarExpanded,
      onSidebarExpandedChanged: onSidebarExpandedChanged,
      commandPaletteConfig: commandPaletteConfig,
      sidebar: SynapseSidebar(
        selectedIndex: _selectedIndex,
        onItemSelected: (index) {
          if (index < _availableDestinations.length) {
            onDestinationChanged(_availableDestinations[index]);
          }
        },
        items: _sidebarItems,
        secondaryItems: [
          if (onImportTap != null)
            SidebarItem(
              icon: Icons.upload_file_outlined,
              selectedIcon: Icons.upload_file,
              label: t.actions.import,
            ),
          if (onSettingsTap != null)
            SidebarItem(
              icon: Icons.settings_outlined,
              selectedIcon: Icons.settings,
              label: t.navigation.settings,
            ),
        ],
        onSecondaryItemSelected: (index) {
          if (onImportTap != null && index == 0) {
            onImportTap?.call();
          } else if (onSettingsTap != null) {
            final settingsIndex = onImportTap != null ? 1 : 0;
            if (index == settingsIndex) {
              onSettingsTap?.call();
            }
          }
        },
        header: sidebarHeader,
        footer: sidebarFooter,
      ),
      child: contentBuilder(selectedDestination),
    );
  }
}
