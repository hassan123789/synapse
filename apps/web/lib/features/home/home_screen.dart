import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:synapse_core/synapse_core.dart';
import 'package:synapse_ui/synapse_ui.dart';

import '../../providers/memo_providers.dart';
import '../memo_detail/memo_detail_screen.dart';
import '../settings/settings_screen.dart';
import '../import/file_import_screen.dart';

/// UI層のLogger
final _logger = Logger.ui('HomeScreen');

/// 検索クエリ状態
class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void set(String query) => state = query;
}

final searchQueryProvider = NotifierProvider<SearchQueryNotifier, String>(SearchQueryNotifier.new);

/// 検索フィルタリング
List<AIMemo> _filterMemos(List<AIMemo> memos, String query) {
  if (query.isEmpty) return memos;

  final lowerQuery = query.toLowerCase();
  return memos.where((m) {
    if (m.title.toLowerCase().contains(lowerQuery)) return true;
    final summary = m.summary;
    if (summary != null && summary.toLowerCase().contains(lowerQuery)) return true;
    final messagesToCheck = m.messages.take(5);
    return messagesToCheck.any((msg) => msg.content.toLowerCase().contains(lowerQuery));
  }).toList();
}

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _focusSearch() {
    _searchFocusNode.requestFocus();
  }

  void _onSearchChanged(String query) {
    _logger.debug('Search query changed', data: {'query': query});
    ref.read(searchQueryProvider.notifier).set(query);
  }

  Future<void> _togglePin(AIMemo memo) async {
    _logger.info('Toggle pin', data: {'memoId': memo.id, 'title': memo.title, 'wasPinned': memo.isPinned});
    final repo = ref.read(memoRepositoryProvider);
    await repo.togglePin(memo.id);
    ref.invalidate(memosStreamProvider);
  }

  @override
  Widget build(BuildContext context) {
    final memosAsync = ref.watch(memosStreamProvider);
    final searchQuery = ref.watch(searchQueryProvider);

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyK, control: true): _focusSearch,
        const SingleActivator(LogicalKeyboardKey.slash): _focusSearch,
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Synapse'),
            actions: [
              IconButton(
                icon: const Icon(Icons.upload_file),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const FileImportScreen()),
                ),
                tooltip: 'インポート',
              ),
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () => ref.invalidate(memosStreamProvider),
                tooltip: 'Refresh',
              ),
              IconButton(
                icon: const Icon(Icons.settings),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                ),
                tooltip: '設定',
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Search bar
                SynapseSearchBar(
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  onClear: () => _onSearchChanged(''),
                ),

                const SizedBox(height: 24),

                // Sort dropdown
                Row(
                  children: [
                    const _SortDropdown(),
                  ],
                ),

                const SizedBox(height: 16),

                // Content
                Expanded(
                  child: memosAsync.when(
                    loading: () => const Center(
                      child: CircularProgressIndicator(),
                    ),
                    error: (error, stack) => Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.error_outline, size: 48, color: Colors.grey),
                          const SizedBox(height: 16),
                          Text('Error: $error'),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () => ref.invalidate(memosStreamProvider),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                    data: (allMemos) {
                      // 検索フィルタリング
                      final filtered = _filterMemos(allMemos, searchQuery);

                      if (filtered.isEmpty) {
                        return const _EmptyState();
                      }

                      // Apply sort
                      final sortOption = ref.watch(sortOptionProvider);
                      final memos = sortMemos(filtered, sortOption);

                      final pinnedMemos = memos.where((m) => m.isPinned && !m.isArchived).toList();
                      final recentMemos = memos.where((m) => !m.isPinned && !m.isArchived).toList();

                      return CustomScrollView(
                        cacheExtent: 500,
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

class _SortDropdown extends ConsumerWidget {
  const _SortDropdown();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentSort = ref.watch(sortOptionProvider);

    return DropdownButton<MemoSortOption>(
      value: currentSort,
      items: MemoSortOption.values.map((option) {
        return DropdownMenuItem(
          value: option,
          child: Text(option.label),
        );
      }).toList(),
      onChanged: (option) {
        if (option != null) {
          ref.read(sortOptionProvider.notifier).set(option);
        }
      },
    );
  }
}

class _MemoGrid extends StatelessWidget {
  final List<AIMemo> memos;
  final ValueChanged<AIMemo>? onPinToggle;

  const _MemoGrid({
    required this.memos,
    this.onPinToggle,
  });

  @override
  Widget build(BuildContext context) {
    return SliverGrid(
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 350,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 1.3,
      ),
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final memo = memos[index];
          return MemoCard(
            memo: memo,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => MemoDetailScreen(memo: memo),
                ),
              );
            },
            onPinToggle: onPinToggle != null ? () => onPinToggle!(memo) : null,
          );
        },
        childCount: memos.length,
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.description_outlined,
            size: 80,
            color: Theme.of(context).hintColor.withValues(alpha: 0.3),
          ),
          const SizedBox(height: 24),
          Text(
            'No memos yet',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Theme.of(context).hintColor,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Import your AI conversations or sync from Google Drive',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).hintColor,
                ),
          ),
        ],
      ),
    );
  }
}
