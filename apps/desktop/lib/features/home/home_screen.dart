import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:synapse_core/synapse_core.dart';
import 'package:synapse_ui/synapse_ui.dart';
import 'package:window_manager/window_manager.dart';

import '../settings/settings_screen.dart';
import '../today/today_screen.dart';
import '../../providers/memo_providers.dart';
import 'views/all_memos_view.dart';
import 'views/discover_view.dart';
import 'views/flashback_view.dart';
import 'widgets/title_bar.dart';

/// UI層のLogger
final _logger = Logger.ui('HomeScreen');

/// ナビゲーション先の状態を管理する Notifier
class HomeDestinationNotifier extends Notifier<HomeDestination> {
  @override
  HomeDestination build() => HomeDestination.today;

  void set(HomeDestination destination) => state = destination;
}

/// 現在選択中のナビゲーション目的地
final homeDestinationProvider =
    NotifierProvider<HomeDestinationNotifier, HomeDestination>(
      HomeDestinationNotifier.new,
    );

/// サイドバー展開状態を管理する Notifier
class SidebarExpandedNotifier extends Notifier<bool> {
  @override
  bool build() => true;

  void toggle() => state = !state;

  void set(bool expanded) => state = expanded;
}

/// サイドバー展開状態
final sidebarExpandedProvider = NotifierProvider<SidebarExpandedNotifier, bool>(
  SidebarExpandedNotifier.new,
);

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> with WindowListener {
  @override
  void initState() {
    super.initState();
    windowManager.addListener(this);
    _setupWindowManager();
  }

  Future<void> _setupWindowManager() async {
    await windowManager.setPreventClose(true);
  }

  @override
  void onWindowClose() async {
    await windowManager.hide();
  }

  @override
  void dispose() {
    windowManager.removeListener(this);
    super.dispose();
  }

  void _onDestinationChanged(HomeDestination destination) {
    _logger.info('Navigation changed', data: {'destination': destination.name});
    ref.read(homeDestinationProvider.notifier).set(destination);
  }

  void _navigateToSettings() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const SettingsScreen()));
  }

  /// Command Palette のアクションを構築
  List<CommandAction> _buildCommandActions() {
    return [
      // ナビゲーション
      CommandAction(
        icon: Icons.wb_sunny,
        title: 'Today',
        subtitle: 'ダッシュボードを表示',
        shortcut: '⌘0',
        category: 'ナビゲーション',
        onExecute: () => _onDestinationChanged(HomeDestination.today),
      ),
      CommandAction(
        icon: Icons.home,
        title: 'すべてのメモを表示',
        subtitle: 'ホーム画面に戻る',
        shortcut: '⌘1',
        category: 'ナビゲーション',
        onExecute: () => _onDestinationChanged(HomeDestination.all),
      ),
      CommandAction(
        icon: Icons.replay_circle_filled,
        title: 'フラッシュバックを開始',
        subtitle: '今日の復習セッション',
        shortcut: '⌘2',
        category: 'ナビゲーション',
        onExecute: () => _onDestinationChanged(HomeDestination.flashback),
      ),
      CommandAction(
        icon: Icons.explore,
        title: '発見を表示',
        subtitle: 'セマンティック検索',
        shortcut: '⌘3',
        category: 'ナビゲーション',
        onExecute: () => _onDestinationChanged(HomeDestination.discover),
      ),
      CommandAction(
        icon: Icons.settings,
        title: '設定を開く',
        subtitle: 'アプリの設定を変更',
        shortcut: '⌘,',
        category: 'ナビゲーション',
        onExecute: _navigateToSettings,
      ),

      // フィルター - ソース
      CommandAction(
        icon: Icons.assistant,
        title: 'Copilot のメモのみ表示',
        subtitle: 'ソースでフィルター',
        category: 'フィルター',
        onExecute: () {
          ref
              .read(sourceFilterProvider.notifier)
              .set(SourceFilterOption.copilot);
          _onDestinationChanged(HomeDestination.all);
        },
      ),
      CommandAction(
        icon: Icons.chat_bubble_outline,
        title: 'Claude のメモのみ表示',
        subtitle: 'ソースでフィルター',
        category: 'フィルター',
        onExecute: () {
          ref
              .read(sourceFilterProvider.notifier)
              .set(SourceFilterOption.claudeDesktop);
          _onDestinationChanged(HomeDestination.all);
        },
      ),
      CommandAction(
        icon: Icons.smart_toy,
        title: 'ChatGPT のメモのみ表示',
        subtitle: 'ソースでフィルター',
        category: 'フィルター',
        onExecute: () {
          ref
              .read(sourceFilterProvider.notifier)
              .set(SourceFilterOption.chatgpt);
          _onDestinationChanged(HomeDestination.all);
        },
      ),
      CommandAction(
        icon: Icons.all_inclusive,
        title: 'すべてのソースを表示',
        subtitle: 'フィルターをリセット',
        category: 'フィルター',
        onExecute: () {
          ref.read(sourceFilterProvider.notifier).set(SourceFilterOption.all);
        },
      ),

      // フィルター - 期間
      CommandAction(
        icon: Icons.today,
        title: '今日のメモのみ表示',
        subtitle: '期間でフィルター',
        category: 'フィルター',
        onExecute: () {
          ref
              .read(dateRangeFilterProvider.notifier)
              .set(DateRangeFilterOption.today);
          _onDestinationChanged(HomeDestination.all);
        },
      ),
      CommandAction(
        icon: Icons.date_range,
        title: '今週のメモのみ表示',
        subtitle: '期間でフィルター',
        category: 'フィルター',
        onExecute: () {
          ref
              .read(dateRangeFilterProvider.notifier)
              .set(DateRangeFilterOption.thisWeek);
          _onDestinationChanged(HomeDestination.all);
        },
      ),
      CommandAction(
        icon: Icons.calendar_month,
        title: '今月のメモのみ表示',
        subtitle: '期間でフィルター',
        category: 'フィルター',
        onExecute: () {
          ref
              .read(dateRangeFilterProvider.notifier)
              .set(DateRangeFilterOption.thisMonth);
          _onDestinationChanged(HomeDestination.all);
        },
      ),
      CommandAction(
        icon: Icons.all_inbox,
        title: 'すべての期間を表示',
        subtitle: 'フィルターをリセット',
        category: 'フィルター',
        onExecute: () {
          ref
              .read(dateRangeFilterProvider.notifier)
              .set(DateRangeFilterOption.all);
        },
      ),

      // フィルター - 表示
      CommandAction(
        icon: Icons.inbox,
        title: 'アクティブなメモのみ表示',
        subtitle: 'アーカイブを除外',
        category: 'フィルター',
        onExecute: () {
          ref.read(filterOptionProvider.notifier).set(MemoFilterOption.active);
        },
      ),
      CommandAction(
        icon: Icons.archive,
        title: 'アーカイブを表示',
        subtitle: 'アーカイブされたメモのみ',
        category: 'フィルター',
        onExecute: () {
          ref
              .read(filterOptionProvider.notifier)
              .set(MemoFilterOption.archived);
          _onDestinationChanged(HomeDestination.all);
        },
      ),

      // ソート
      CommandAction(
        icon: Icons.sort,
        title: '更新日時で並べ替え（新しい順）',
        subtitle: 'ソート順を変更',
        category: 'ソート',
        onExecute: () {
          ref.read(sortOptionProvider.notifier).set(MemoSortOption.updatedDesc);
        },
      ),
      CommandAction(
        icon: Icons.sort,
        title: '作成日時で並べ替え（新しい順）',
        subtitle: 'ソート順を変更',
        category: 'ソート',
        onExecute: () {
          ref.read(sortOptionProvider.notifier).set(MemoSortOption.createdDesc);
        },
      ),
      CommandAction(
        icon: Icons.sort_by_alpha,
        title: 'タイトルで並べ替え（A-Z）',
        subtitle: 'ソート順を変更',
        category: 'ソート',
        onExecute: () {
          ref.read(sortOptionProvider.notifier).set(MemoSortOption.titleAsc);
        },
      ),
    ];
  }

  /// 検索用のメモ一覧を構築
  Future<List<CommandSearchResult>> _searchMemos(String query) async {
    final memosAsync = ref.read(memosStreamProvider);
    final memos = memosAsync.value ?? [];
    if (query.isEmpty) return [];

    final lowerQuery = query.toLowerCase();
    final results = memos
        .where(
          (memo) =>
              memo.title.toLowerCase().contains(lowerQuery) ||
              (memo.summary?.toLowerCase().contains(lowerQuery) ?? false),
        )
        .take(8)
        .map(
          (memo) => CommandSearchResult(
            icon: Icons.article,
            title: memo.title,
            subtitle: memo.summary ?? 'メモを表示',
            type: memo.source.platform.name,
            data: memo.id,
          ),
        )
        .toList();

    return results;
  }

  @override
  Widget build(BuildContext context) {
    final selectedDestination = ref.watch(homeDestinationProvider);
    final sidebarExpanded = ref.watch(sidebarExpandedProvider);

    // 選択インデックスを計算
    final selectedIndex = HomeDestination.values.indexOf(selectedDestination);

    return AppShell(
      // Windows用タイトルバー
      titleBar: const TitleBar(),

      // サイドバー設定
      initialSidebarExpanded: sidebarExpanded,
      onSidebarExpandedChanged: (expanded) {
        ref.read(sidebarExpandedProvider.notifier).set(expanded);
      },

      // Collapsible Sidebar
      sidebar: SynapseSidebar(
        selectedIndex: selectedIndex,
        onItemSelected: (index) {
          _onDestinationChanged(HomeDestination.values[index]);
        },
        items: const [
          SidebarItem(
            icon: Icons.wb_sunny_outlined,
            selectedIcon: Icons.wb_sunny,
            label: 'Today',
          ),
          SidebarItem(
            icon: Icons.folder_outlined,
            selectedIcon: Icons.folder,
            label: 'すべて',
          ),
          SidebarItem(
            icon: Icons.replay_outlined,
            selectedIcon: Icons.replay_circle_filled,
            label: 'フラッシュバック',
          ),
          SidebarItem(
            icon: Icons.explore_outlined,
            selectedIcon: Icons.explore,
            label: '発見',
          ),
        ],
        secondaryItems: const [
          SidebarItem(
            icon: Icons.settings_outlined,
            selectedIcon: Icons.settings,
            label: '設定',
          ),
        ],
        onSecondaryItemSelected: (index) {
          if (index == 0) {
            _navigateToSettings();
          }
        },
      ),

      // Command Palette 設定
      commandPaletteConfig: CommandPaletteConfig(
        actions: _buildCommandActions(),
        onSearch: _searchMemos,
        placeholder: 'メモを検索、アクションを実行...',
      ),

      // メインコンテンツ
      child: _buildContent(selectedDestination),
    );
  }

  Widget _buildContent(HomeDestination destination) {
    return switch (destination) {
      HomeDestination.today => const TodayScreen(),
      HomeDestination.all => AllMemosView(
        showFlashbackBanner: false,
        onFlashbackTap: () {
          _onDestinationChanged(HomeDestination.flashback);
        },
      ),
      HomeDestination.flashback => const FlashbackView(),
      HomeDestination.discover => const DiscoverView(),
    };
  }
}
