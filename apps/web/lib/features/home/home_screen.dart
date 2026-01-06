import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:synapse_core/synapse_core.dart';
import 'package:synapse_ui/synapse_ui.dart';

import '../../core/page_transitions.dart';
import '../../providers/memo_providers.dart';
import '../settings/settings_screen.dart';
import '../import/file_import_screen.dart';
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

class _HomeScreenState extends ConsumerState<HomeScreen> {
  void _openSettings() {
    Navigator.push(context, SlideUpPageRoute(page: const SettingsScreen()));
  }

  void _openImport() {
    Navigator.push(context, SlideUpPageRoute(page: const FileImportScreen()));
  }

  void _onDestinationChanged(HomeDestination destination) {
    _logger.info('Navigation changed', data: {'destination': destination.name});
    ref.read(homeDestinationProvider.notifier).set(destination);
  }

  @override
  Widget build(BuildContext context) {
    final selectedDestination = ref.watch(homeDestinationProvider);

    return CallbackShortcuts(
      bindings: {
        // 設定を開く
        const SingleActivator(LogicalKeyboardKey.comma, control: true):
            _openSettings,
        // インポートを開く
        const SingleActivator(LogicalKeyboardKey.keyI, control: true):
            _openImport,
        // 更新
        const SingleActivator(LogicalKeyboardKey.keyR, control: true): () =>
            ref.invalidate(memosStreamProvider),
      },
      child: Focus(
        autofocus: true,
        child: LayoutBuilder(
          builder: (context, constraints) {
            // 768px以上でNavigationRail、それ以下でBottomNavigation
            final useRail = constraints.maxWidth >= 768;

            if (useRail) {
              return _buildRailLayout(context, selectedDestination);
            } else {
              return _buildBottomNavLayout(context, selectedDestination);
            }
          },
        ),
      ),
    );
  }

  Widget _buildRailLayout(BuildContext context, HomeDestination selected) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Semantics(header: true, child: const Text('Synapse')),
        actions: [
          Semantics(
            button: true,
            label: 'インポート (Ctrl+I)',
            child: IconButton(
              icon: const Icon(Icons.upload_file),
              onPressed: _openImport,
              tooltip: 'インポート (Ctrl+I)',
            ),
          ),
          Semantics(
            button: true,
            label: '更新 (Ctrl+R)',
            child: IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () => ref.invalidate(memosStreamProvider),
              tooltip: '更新 (Ctrl+R)',
            ),
          ),
          Semantics(
            button: true,
            label: '設定 (Ctrl+,)',
            child: IconButton(
              icon: const Icon(Icons.settings),
              onPressed: _openSettings,
              tooltip: '設定 (Ctrl+,)',
            ),
          ),
        ],
      ),
      body: Row(
        children: [
          NavigationRail(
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
          ),
          const VerticalDivider(thickness: 1, width: 1),
          Expanded(child: _buildContent(selected)),
        ],
      ),
    );
  }

  Widget _buildBottomNavLayout(BuildContext context, HomeDestination selected) {
    return Scaffold(
      appBar: AppBar(
        title: Semantics(header: true, child: const Text('Synapse')),
        actions: [
          Semantics(
            button: true,
            label: 'インポート',
            child: IconButton(
              icon: const Icon(Icons.upload_file),
              onPressed: _openImport,
              tooltip: 'インポート',
            ),
          ),
          Semantics(
            button: true,
            label: '設定',
            child: IconButton(
              icon: const Icon(Icons.settings),
              onPressed: _openSettings,
              tooltip: '設定',
            ),
          ),
        ],
      ),
      body: _buildContent(selected),
      bottomNavigationBar: NavigationBar(
        selectedIndex: HomeDestination.values.indexOf(selected),
        onDestinationSelected: (index) {
          _onDestinationChanged(HomeDestination.values[index]);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'すべて',
          ),
          NavigationDestination(
            icon: Icon(Icons.replay_outlined),
            selectedIcon: Icon(Icons.replay_circle_filled),
            label: '復習',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: '発見',
          ),
        ],
      ),
    );
  }

  Widget _buildContent(HomeDestination destination) {
    return switch (destination) {
      HomeDestination.today => AllMemosView(
        showFlashbackBanner: true,
        onFlashbackTap: () {
          _onDestinationChanged(HomeDestination.flashback);
        },
      ),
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
