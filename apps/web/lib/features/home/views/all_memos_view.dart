import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:synapse_core/synapse_core.dart';
import 'package:synapse_ui/synapse_ui.dart';

import '../../../core/page_transitions.dart';
import '../../../providers/memo_providers.dart';
import '../../memo_detail/memo_detail_screen.dart';

/// UI層のLogger
final _logger = Logger.ui('AllMemosView');

/// ページネーション設定
const int _kPageSize = 30;

/// 表示件数状態（ページネーション用）
class DisplayCountNotifier extends Notifier<int> {
  @override
  int build() => _kPageSize;

  void loadMore() => state += _kPageSize;
  void reset() => state = _kPageSize;
}

final displayCountProvider = NotifierProvider<DisplayCountNotifier, int>(
  DisplayCountNotifier.new,
);

/// 検索フィルタリング
List<AIMemo> _filterMemos(List<AIMemo> memos, String query) {
  if (query.isEmpty) return memos;

  final lowerQuery = query.toLowerCase();
  return memos.where((m) {
    if (m.title.toLowerCase().contains(lowerQuery)) return true;
    final summary = m.summary;
    if (summary != null && summary.toLowerCase().contains(lowerQuery)) {
      return true;
    }
    final messagesToCheck = m.messages.take(5);
    return messagesToCheck.any(
      (msg) => msg.content.toLowerCase().contains(lowerQuery),
    );
  }).toList();
}

/// すべてのメモビュー
class AllMemosView extends ConsumerStatefulWidget {
  /// フラッシュバックバナーを表示するか
  final bool showFlashbackBanner;

  /// フラッシュバックタップ時のコールバック
  final VoidCallback? onFlashbackTap;

  const AllMemosView({
    super.key,
    this.showFlashbackBanner = false,
    this.onFlashbackTap,
  });

  @override
  ConsumerState<AllMemosView> createState() => _AllMemosViewState();
}

class _AllMemosViewState extends ConsumerState<AllMemosView> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    _logger.debug('Search query changed', data: {'query': query});
    ref.read(searchQueryProvider.notifier).set(query);
  }

  Future<void> _togglePin(AIMemo memo) async {
    _logger.info(
      'Toggle pin',
      data: {
        'memoId': memo.id,
        'title': memo.title,
        'wasPinned': memo.isPinned,
      },
    );
    final repo = ref.read(memoRepositoryProvider);
    await repo.togglePin(memo.id);
    ref.invalidate(memosStreamProvider);
  }

  @override
  Widget build(BuildContext context) {
    final memosAsync = ref.watch(memosStreamProvider);
    final searchQuery = ref.watch(searchQueryProvider);
    final flashbackItemCount = ref.watch(flashbackItemCountProvider);

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Flashback Banner
          if (widget.showFlashbackBanner) ...[
            TodayFlashbackBanner(
              itemCount: flashbackItemCount.maybeWhen(
                data: (count) => count,
                orElse: () => 0,
              ),
              onTap: widget.onFlashbackTap ?? () {},
            ),
            const SizedBox(height: 16),
          ],

          // Search bar
          SynapseSearchBar(
            controller: _searchController,
            onChanged: _onSearchChanged,
            onClear: () => _onSearchChanged(''),
          ),

          const SizedBox(height: 24),

          // Sort dropdown
          const _SortDropdown(),

          const SizedBox(height: 16),

          // Content
          Expanded(
            child: memosAsync.when(
              loading: () => const MemoListSkeleton(itemCount: 5),
              error: (error, stack) => _ErrorState(
                error: error,
                onRetry: () => ref.invalidate(memosStreamProvider),
              ),
              data: (allMemos) {
                // 検索フィルタリング
                final filtered = _filterMemos(allMemos, searchQuery);

                if (filtered.isEmpty) {
                  return const EmptyMemoState();
                }

                // Apply sort
                final sortOption = ref.watch(sortOptionProvider);
                final memos = sortMemos(filtered, sortOption);

                final pinnedMemos = memos
                    .where((m) => m.isPinned && !m.isArchived)
                    .toList();
                final allRecentMemos = memos
                    .where((m) => !m.isPinned && !m.isArchived)
                    .toList();

                // ページネーション
                final displayCount = ref.watch(displayCountProvider);
                final recentMemos = allRecentMemos.take(displayCount).toList();
                final hasMore = allRecentMemos.length > displayCount;

                return CustomScrollView(
                  controller: _scrollController,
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
                      _MemoGrid(memos: pinnedMemos, onPinToggle: _togglePin),
                      const SliverToBoxAdapter(child: SizedBox(height: 24)),
                    ],

                    // Recent section
                    if (recentMemos.isNotEmpty) ...[
                      SliverToBoxAdapter(
                        child: _SectionHeader(
                          icon: Icons.access_time,
                          title: 'Recent',
                          count: allRecentMemos.length,
                        ),
                      ),
                      _MemoGrid(memos: recentMemos, onPinToggle: _togglePin),
                    ],

                    // 「もっと読み込む」ボタン
                    if (hasMore)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 24),
                          child: Center(
                            child: FilledButton.tonalIcon(
                              onPressed: () {
                                ref
                                    .read(displayCountProvider.notifier)
                                    .loadMore();
                              },
                              icon: const Icon(Icons.expand_more),
                              label: Text(
                                'さらに$_kPageSize件表示 (残り${allRecentMemos.length - displayCount}件)',
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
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
    return Semantics(
      header: true,
      label: '$title: $count件',
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          children: [
            ExcludeSemantics(
              child: Icon(icon, size: 18, color: Theme.of(context).hintColor),
            ),
            const SizedBox(width: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: Theme.of(context).hintColor,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 8),
            ExcludeSemantics(
              child: Container(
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
            ),
          ],
        ),
      ),
    );
  }
}

class _SortDropdown extends ConsumerWidget {
  const _SortDropdown();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentSort = ref.watch(sortOptionProvider);

    return Semantics(
      label: '並び替え: ${currentSort.label}',
      button: true,
      child: Row(
        children: [
          Icon(Icons.sort, size: 18, color: Theme.of(context).hintColor),
          const SizedBox(width: 8),
          Text(
            '並べ替え:',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: Theme.of(context).hintColor),
          ),
          const SizedBox(width: 8),
          DropdownButton<MemoSortOption>(
            value: currentSort,
            underline: const SizedBox.shrink(),
            isDense: true,
            borderRadius: BorderRadius.circular(8),
            items: MemoSortOption.values.map((option) {
              return DropdownMenuItem(
                value: option,
                child: Text(
                  option.label,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              );
            }).toList(),
            onChanged: (option) {
              if (option != null) {
                ref.read(sortOptionProvider.notifier).set(option);
              }
            },
          ),
        ],
      ),
    );
  }
}

class _MemoGrid extends StatelessWidget {
  final List<AIMemo> memos;
  final ValueChanged<AIMemo>? onPinToggle;

  const _MemoGrid({required this.memos, this.onPinToggle});

  @override
  Widget build(BuildContext context) {
    return SliverGrid(
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 350,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        mainAxisExtent: 220,
      ),
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final memo = memos[index];
          return RepaintBoundary(
            child: MemoCard(
              key: ValueKey(memo.id),
              memo: memo,
              onTap: () {
                Navigator.push(
                  context,
                  ScaleFadePageRoute(page: MemoDetailScreen(memo: memo)),
                );
              },
              onPinToggle: onPinToggle != null
                  ? () => onPinToggle!(memo)
                  : null,
            ),
          );
        },
        childCount: memos.length,
        addAutomaticKeepAlives: false,
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Semantics(
        liveRegion: true,
        label: 'エラー: データの読み込みに失敗しました',
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: theme.colorScheme.errorContainer.withValues(
                    alpha: 0.3,
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.cloud_off_outlined,
                  size: 48,
                  color: theme.colorScheme.error,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'データの読み込みに失敗しました',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '接続を確認して再試行してください',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.hintColor,
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('再試行'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
