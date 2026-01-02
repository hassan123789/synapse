import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:synapse_core/synapse_core.dart';
import 'package:synapse_ui/synapse_ui.dart';
import 'package:window_manager/window_manager.dart';

import 'widgets/title_bar.dart';
import 'views/all_memos_view.dart';
import 'views/flashback_view.dart';
import 'views/discover_view.dart';

/// UI層のLogger
final _logger = Logger.ui('HomeScreen');

/// ナビゲーション先の状態を管理する Notifier
class HomeDestinationNotifier extends Notifier<HomeDestination> {
  @override
  HomeDestination build() => HomeDestination.all;

  void set(HomeDestination destination) => state = destination;
}

/// 現在選択中のナビゲーション目的地
final homeDestinationProvider =
    NotifierProvider<HomeDestinationNotifier, HomeDestination>(
      HomeDestinationNotifier.new,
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

  @override
  Widget build(BuildContext context) {
    final selectedDestination = ref.watch(homeDestinationProvider);

    return Scaffold(
      body: Column(
        children: [
          // Custom title bar (Desktop専用)
          const TitleBar(),

          // Main content with navigation
          Expanded(
            child: Row(
              children: [
                // Navigation Rail
                _buildNavigationRail(context, selectedDestination),
                const VerticalDivider(thickness: 1, width: 1),

                // Content
                Expanded(child: _buildContent(selectedDestination)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationRail(BuildContext context, HomeDestination selected) {
    final colorScheme = Theme.of(context).colorScheme;

    return NavigationRail(
      selectedIndex: HomeDestination.values.indexOf(selected),
      onDestinationSelected: (index) {
        _onDestinationChanged(HomeDestination.values[index]);
      },
      labelType: NavigationRailLabelType.all,
      backgroundColor: colorScheme.surface,
      destinations: const [
        NavigationRailDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home),
          label: Text('すべて'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.replay_outlined),
          selectedIcon: Icon(Icons.replay_circle_filled),
          label: Text('復習'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.explore_outlined),
          selectedIcon: Icon(Icons.explore),
          label: Text('発見'),
        ),
      ],
    );
  }

  Widget _buildContent(HomeDestination destination) {
    return switch (destination) {
      HomeDestination.all => AllMemosView(
        showFlashbackBanner: true,
        onFlashbackTap: () {
          _onDestinationChanged(HomeDestination.flashback);
        },
      ),
      HomeDestination.flashback => const FlashbackView(),
      HomeDestination.discover => const DiscoverView(),
    };
  }
}
