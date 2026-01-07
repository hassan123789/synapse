import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:synapse_core/synapse_core.dart';
import 'package:synapse_ui/synapse_ui.dart';
import 'package:window_manager/window_manager.dart';

import '../settings/settings_screen.dart';
import '../today/today_screen.dart';
import '../memo_detail/memo_detail_screen.dart';
import '../../providers/memo_providers.dart';
import 'views/all_memos_view.dart';
import 'views/discover_view.dart';
import 'views/flashback_view.dart';
import 'widgets/title_bar.dart';

/// UI層のLogger
final _logger = Logger.ui('HomeScreen');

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
    final builder = CommandActionsBuilder(
      onNavigateTo: _onDestinationChanged,
      onSettingsTap: _navigateToSettings,
      setSourceFilter: (option) =>
          ref.read(sourceFilterProvider.notifier).set(option),
      setDateRangeFilter: (option) =>
          ref.read(dateRangeFilterProvider.notifier).set(option),
      setArchiveFilter: (option) =>
          ref.read(filterOptionProvider.notifier).set(option),
      setSortOption: (option) =>
          ref.read(sortOptionProvider.notifier).set(option),
    );
    return builder.build();
  }

  /// 検索用のメモ一覧を構築
  Future<List<CommandSearchResult>> _searchMemos(String query) async {
    final memosAsync = ref.read(memosStreamProvider);
    final memos = memosAsync.value ?? [];
    return searchMemosForPalette(memos, query);
  }

  @override
  Widget build(BuildContext context) {
    final selectedDestination = ref.watch(homeDestinationProvider);
    final sidebarExpanded = ref.watch(sidebarExpandedProvider);

    return SharedHomeScreen(
      selectedDestination: selectedDestination,
      onDestinationChanged: _onDestinationChanged,
      sidebarExpanded: sidebarExpanded,
      onSidebarExpandedChanged: (expanded) {
        ref.read(sidebarExpandedProvider.notifier).set(expanded: expanded);
      },
      titleBar: const TitleBar(),
      commandPaletteConfig: CommandPaletteConfig(
        actions: _buildCommandActions(),
        onSearch: _searchMemos,
        placeholder: 'メモを検索、アクションを実行...',
      ),
      onSettingsTap: _navigateToSettings,
      contentBuilder: _buildContent,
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
      HomeDestination.memory => MemoryView(
        onSourceMemoTap: (memoId) async {
          _logger.debug(
            'Navigating to source memo from Memory',
            data: {'memoId': memoId},
          );
          final repo = ref.read(memoRepositoryProvider);
          final memo = await repo.getById(memoId);
          if (memo != null && mounted) {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => MemoDetailScreen(memo: memo)),
            );
          }
        },
      ),
    };
  }
}
