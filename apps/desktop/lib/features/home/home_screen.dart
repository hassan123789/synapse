import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:synapse_core/synapse_core.dart';
import 'package:synapse_ui/synapse_ui.dart';
import 'package:window_manager/window_manager.dart';

import '../../providers/memo_providers.dart';
import '../../providers/watcher_providers.dart';
import '../settings/settings_screen.dart';
import 'widgets/title_bar.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> with WindowListener {
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    windowManager.addListener(this);
    _setupWindowManager();
  }

  Future<void> _setupWindowManager() async {
    // Enable prevent close to handle close event
    await windowManager.setPreventClose(true);
  }

  @override
  void onWindowClose() async {
    // Hide to tray instead of closing
    await windowManager.hide();
  }

  void _openSettings() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const SettingsScreen()),
    );
  }

  @override
  void dispose() {
    windowManager.removeListener(this);
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _focusSearch() {
    _searchFocusNode.requestFocus();
  }

  void _onSearchChanged(String query) {
    ref.read(searchQueryProvider.notifier).state = query;
  }

  Future<void> _togglePin(AIMemo memo) async {
    final repo = ref.read(memoRepositoryProvider);
    await repo.togglePin(memo.id);
    ref.invalidate(memosStreamProvider);
  }

  @override
  Widget build(BuildContext context) {
    final memosAsync = ref.watch(memosStreamProvider);
    final watcherState = ref.watch(watcherStateProvider);
    final searchQuery = ref.watch(searchQueryProvider);

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyK, control: true): _focusSearch,
        const SingleActivator(LogicalKeyboardKey.slash): _focusSearch,
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          body: Column(
            children: [
              // Custom title bar
              const TitleBar(),

              // Main content
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),

                      // Search bar with status
                      Row(
                        children: [
                          Expanded(
                            child: SynapseSearchBar(
                              controller: _searchController,
                              onChanged: _onSearchChanged,
                              onClear: () => _onSearchChanged(''),
                            ),
                          ),
                          const SizedBox(width: 12),
                          _WatcherStatusBadge(state: watcherState),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // Content
                      Expanded(
                        child: memosAsync.when(
                          loading: () => const Center(
                            child: CircularProgressIndicator(),
                          ),
                          error: (error, stack) => Center(
                            child: Text('Error: $error'),
                          ),
                          data: (allMemos) {
                            // Filter by search query
                            final memos = searchQuery.isEmpty
                                ? allMemos
                                : allMemos.where((m) =>
                                    m.title.toLowerCase().contains(searchQuery.toLowerCase()) ||
                                    m.messages.any((msg) =>
                                        msg.content.toLowerCase().contains(searchQuery.toLowerCase()))).toList();

                            if (memos.isEmpty) {
                              return const EmptyMemoState();
                            }

                            final pinnedMemos = memos.where((m) => m.isPinned && !m.isArchived).toList();
                            final recentMemos = memos.where((m) => !m.isPinned && !m.isArchived).toList();

                            return CustomScrollView(
                              slivers: [
                                // Pinned section
                                if (pinnedMemos.isNotEmpty) ...[
                                  SliverToBoxAdapter(
                                    child: _SectionHeader(
                                      icon: Icons.push_pin,
                                      title: 'Pinned',
                                      count: pinnedMemos.length,
                                    ),
                                  ),
                                  _MemoGrid(
                                    memos: pinnedMemos,
                                    onPinToggle: _togglePin,
                                  ),
                                  const SliverToBoxAdapter(
                                    child: SizedBox(height: 24),
                                  ),
                                ],

                                // Recent section
                                if (recentMemos.isNotEmpty) ...[
                                  SliverToBoxAdapter(
                                    child: _SectionHeader(
                                      icon: Icons.access_time,
                                      title: 'Recent',
                                      count: recentMemos.length,
                                    ),
                                  ),
                                  _MemoGrid(
                                    memos: recentMemos,
                                    onPinToggle: _togglePin,
                                  ),
                                ],
                              ],
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WatcherStatusBadge extends StatelessWidget {
  final WatcherState state;

  const _WatcherStatusBadge({required this.state});

  @override
  Widget build(BuildContext context) {
    final (color, icon, tooltip) = switch (state) {
      WatcherState.running => (Colors.green, Icons.visibility, 'Watching Copilot Chat'),
      WatcherState.stopped => (Colors.grey, Icons.visibility_off, 'Watcher stopped'),
      WatcherState.error => (Colors.red, Icons.error_outline, 'Watcher error'),
    };

    return Tooltip(
      message: tooltip,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 6),
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final int count;

  const _SectionHeader({
    required this.icon,
    required this.title,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Theme.of(context).hintColor),
          const SizedBox(width: 8),
          Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: Theme.of(context).hintColor,
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '$count',
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ),
        ],
      ),
    );
  }
}

class _MemoGrid extends StatelessWidget {
  final List<AIMemo> memos;
  final void Function(AIMemo memo)? onPinToggle;

  const _MemoGrid({
    required this.memos,
    this.onPinToggle,
  });

  @override
  Widget build(BuildContext context) {
    return SliverGrid(
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 300,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 1.1,
      ),
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final memo = memos[index];
          return MemoCard(
            memo: memo,
            onTap: () {
              // TODO: Open memo detail
            },
            onPinToggle: () => onPinToggle?.call(memo),
          );
        },
        childCount: memos.length,
      ),
    );
  }
}
