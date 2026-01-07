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

  final stopwatch = Stopwatch()..start();
  final lowerQuery = query.toLowerCase();
  final result = memos.where((m) {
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
  stopwatch.stop();

  _logger.debug(
    'Search filter applied',
    data: {
      'query': query,
      'inputCount': memos.length,
      'resultCount': result.length,
      'durationMs': stopwatch.elapsedMilliseconds,
    },
  );

  return result;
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

          // Search bar with refresh button
          Row(
            children: [
              Expanded(
                child: SynapseSearchBar(
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  onClear: () => _onSearchChanged(''),
                ),
              ),
              const SizedBox(width: 8),
              const _RefreshButton(),
            ],
          ),

          const SizedBox(height: 24),

          // Sort and filter options
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: const [
                SortDropdown(),
                SizedBox(width: 16),
                SourceFilterDropdown(),
                SizedBox(width: 16),
                DateRangeFilterDropdown(),
                SizedBox(width: 16),
                FilterDropdown(),
              ],
            ),
          ),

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
                final searched = _filterMemos(allMemos, searchQuery);

                // フィルター適用
                final sourceFilter = ref.watch(sourceFilterProvider);
                final dateFilter = ref.watch(dateRangeFilterProvider);
                final archiveFilter = ref.watch(filterOptionProvider);

                final filtered = applyAllFilters(
                  searched,
                  sourceFilter: sourceFilter,
                  dateFilter: dateFilter,
                  archiveFilter: archiveFilter,
                );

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
                        child: SectionHeader(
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
                        child: SectionHeader(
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

/// 更新ボタン（データを再読み込み）
class _RefreshButton extends ConsumerStatefulWidget {
  const _RefreshButton();

  @override
  ConsumerState<_RefreshButton> createState() => _RefreshButtonState();
}

class _RefreshButtonState extends ConsumerState<_RefreshButton> {
  bool _isRefreshing = false;

  Future<void> _refresh() async {
    if (_isRefreshing) return;

    _logger.info('Manual refresh started');
    setState(() => _isRefreshing = true);

    try {
      ref.invalidate(memosStreamProvider);
      ref.read(displayCountProvider.notifier).reset();

      // 少し待機してUI更新を確認
      await Future.delayed(const Duration(milliseconds: 500));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('データを更新しました'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e, stackTrace) {
      _logger.error('Manual refresh failed', error: e, stackTrace: stackTrace);
    } finally {
      if (mounted) {
        setState(() => _isRefreshing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: _isRefreshing ? 'データを更新中' : 'データを更新',
      hint: 'データを再読み込みします',
      button: true,
      child: Tooltip(
        message: 'データを更新',
        child: IconButton(
          onPressed: _isRefreshing ? null : _refresh,
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          icon: _isRefreshing
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.refresh, size: 20),
        ),
      ),
    );
  }
}
