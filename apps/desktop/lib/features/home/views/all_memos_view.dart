import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:synapse_core/synapse_core.dart';
import 'package:synapse_ui/synapse_ui.dart';

import '../../../core/constants.dart';
import '../../../providers/memo_providers.dart';
import '../../../providers/watcher_providers.dart';
import '../../memo_detail/memo_detail_screen.dart';
import '../widgets/memo_detail_panel.dart';

/// UI層のLogger
final _logger = Logger.ui('AllMemosView');

/// 検索フィルタリング（同期版 - メモ数が少ない場合は十分高速）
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

/// All Memos View
///
/// 既存のホーム画面のコンテンツ部分を分離
class AllMemosView extends ConsumerStatefulWidget {
  /// Flashbackバナーを表示するか
  final bool showFlashbackBanner;

  /// Flashbackバナータップ時のコールバック
  final VoidCallback? onFlashbackTap;

  const AllMemosView({
    super.key,
    this.showFlashbackBanner = true,
    this.onFlashbackTap,
  });

  @override
  ConsumerState<AllMemosView> createState() => _AllMemosViewState();
}

class _AllMemosViewState extends ConsumerState<AllMemosView> {
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  final _listFocusNode = FocusNode();

  /// 現在表示されているメモリスト（キーボードナビゲーション用）
  List<AIMemo> _currentMemos = [];

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    _listFocusNode.dispose();
    super.dispose();
  }

  void _focusSearch() {
    _searchFocusNode.requestFocus();
  }

  void _onSearchChanged(String query) {
    _logger.debug('Search query changed', data: {'query': query});
    ref.read(searchQueryProvider.notifier).set(query);
  }

  /// キーボードで前のメモを選択
  void _selectPreviousMemo() {
    if (_currentMemos.isEmpty) return;
    final selectedMemo = ref.read(selectedMemoProvider);
    if (selectedMemo == null) {
      // 選択なし → 最初のメモを選択
      ref.read(selectedMemoProvider.notifier).select(_currentMemos.first);
    } else {
      final currentIndex = _currentMemos.indexWhere(
        (m) => m.id == selectedMemo.id,
      );
      if (currentIndex > 0) {
        ref
            .read(selectedMemoProvider.notifier)
            .select(_currentMemos[currentIndex - 1]);
      }
    }
  }

  /// キーボードで次のメモを選択
  void _selectNextMemo() {
    if (_currentMemos.isEmpty) return;
    final selectedMemo = ref.read(selectedMemoProvider);
    if (selectedMemo == null) {
      // 選択なし → 最初のメモを選択
      ref.read(selectedMemoProvider.notifier).select(_currentMemos.first);
    } else {
      final currentIndex = _currentMemos.indexWhere(
        (m) => m.id == selectedMemo.id,
      );
      if (currentIndex >= 0 && currentIndex < _currentMemos.length - 1) {
        ref
            .read(selectedMemoProvider.notifier)
            .select(_currentMemos[currentIndex + 1]);
      }
    }
  }

  /// Enter で全画面表示
  void _openSelectedMemo() {
    final selectedMemo = ref.read(selectedMemoProvider);
    if (selectedMemo != null) {
      _openMemoDetail(context, selectedMemo);
    }
  }

  /// Escape で選択解除
  void _clearSelection() {
    ref.read(selectedMemoProvider.notifier).clear();
  }

  void _openMemoDetail(BuildContext context, AIMemo memo) {
    _logger.info(
      'Opening memo detail',
      data: {'memoId': memo.id, 'title': memo.title},
    );
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => MemoDetailScreen(memo: memo)));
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
    final wasPinned = memo.isPinned;

    await repo.togglePin(memo.id);
    ref.invalidate(memosStreamProvider);

    if (mounted) {
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(wasPinned ? 'ピン留めを解除しました' : 'ピン留めしました'),
          duration: const Duration(seconds: 4),
          action: SnackBarAction(
            label: '取り消し',
            onPressed: () async {
              await repo.togglePin(memo.id);
              ref.invalidate(memosStreamProvider);
              _logger.info('Pin action undone', data: {'memoId': memo.id});
            },
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final memosAsync = ref.watch(memosStreamProvider);
    final watcherState = ref.watch(watcherStateProvider);
    final searchQuery = ref.watch(searchQueryProvider);
    final selectedMemo = ref.watch(selectedMemoProvider);

    return CallbackShortcuts(
      bindings: {
        // 検索フォーカス
        const SingleActivator(LogicalKeyboardKey.keyK, control: true):
            _focusSearch,
        const SingleActivator(LogicalKeyboardKey.slash): _focusSearch,
        // キーボードナビゲーション
        const SingleActivator(LogicalKeyboardKey.arrowUp): _selectPreviousMemo,
        const SingleActivator(LogicalKeyboardKey.arrowDown): _selectNextMemo,
        const SingleActivator(LogicalKeyboardKey.keyJ): _selectNextMemo,
        const SingleActivator(LogicalKeyboardKey.keyK): _selectPreviousMemo,
        const SingleActivator(LogicalKeyboardKey.enter): _openSelectedMemo,
        const SingleActivator(LogicalKeyboardKey.escape): _clearSelection,
      },
      child: Focus(
        focusNode: _listFocusNode,
        autofocus: true,
        child: ThreeColumnLayout(
          // 詳細パネル
          detail: selectedMemo != null
              ? MemoDetailPanel(
                  memo: selectedMemo,
                  onOpenFullScreen: () =>
                      _openMemoDetail(context, selectedMemo),
                )
              : null,
          onDetailClose: _clearSelection,
          detailTitle: selectedMemo?.title,
          detailWidth: 480,

          // リスト部分
          list: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),

                // Search bar with status and refresh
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
                    _RefreshButton(),
                    const SizedBox(width: 8),
                    _WatcherStatusBadge(state: watcherState),
                  ],
                ),

                const SizedBox(height: 24),

                // Sort and filter options
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: const [
                      _SortDropdown(),
                      SizedBox(width: 16),
                      _SourceFilterDropdown(),
                      SizedBox(width: 16),
                      _DateRangeFilterDropdown(),
                      SizedBox(width: 16),
                      _FilterDropdown(),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Content
                Expanded(
                  child: memosAsync.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (error, stack) =>
                        Center(child: Text('Error: $error')),
                    data: (allMemos) {
                      final searched = _filterMemos(allMemos, searchQuery);
                      final sourceFilter = ref.watch(sourceFilterProvider);
                      final dateFilter = ref.watch(dateRangeFilterProvider);
                      final archiveFilter = ref.watch(filterOptionProvider);

                      final filtered = applyAllFilters(
                        searched,
                        sourceFilter: sourceFilter,
                        dateFilter: dateFilter,
                        archiveFilter: archiveFilter,
                      );

                      // キーボードナビゲーション用にメモリストを保持
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        _currentMemos = sortMemos(
                          filtered,
                          ref.read(sortOptionProvider),
                        );
                      });

                      if (filtered.isEmpty) {
                        return const EmptyMemoState();
                      }

                      final sortOption = ref.watch(sortOptionProvider);
                      final memos = sortMemos(filtered, sortOption);
                      final selectedMemoId = ref
                          .watch(selectedMemoProvider)
                          ?.id;

                      // アーカイブ表示時はピン止めセクションをスキップ
                      if (archiveFilter == MemoFilterOption.archived) {
                        return CustomScrollView(
                          cacheExtent: 500,
                          slivers: [
                            SliverToBoxAdapter(
                              child: _SectionHeader(
                                icon: Icons.archive,
                                title: 'Archived',
                                count: memos.length,
                              ),
                            ),
                            _MemoGrid(
                              memos: memos,
                              onPinToggle: _togglePin,
                              selectedMemoId: selectedMemoId,
                              onMemoSelected: (memo) {
                                ref
                                    .read(selectedMemoProvider.notifier)
                                    .select(memo);
                              },
                            ),
                          ],
                        );
                      }

                      final pinnedMemos = memos
                          .where((m) => m.isPinned && !m.isArchived)
                          .toList();
                      final recentMemos = memos
                          .where((m) => !m.isPinned && !m.isArchived)
                          .toList();

                      // Flashback アイテム数を計算（簡易版）
                      final flashbackCount =
                          memos.where((m) => !m.isArchived).isNotEmpty
                          ? (memos.length * 0.1).round().clamp(1, 10)
                          : 0;

                      return CustomScrollView(
                        cacheExtent: 500,
                        slivers: [
                          // Today's Flashback バナー
                          if (widget.showFlashbackBanner && flashbackCount > 0)
                            SliverToBoxAdapter(
                              child: TodayFlashbackBanner(
                                itemCount: flashbackCount,
                                onTap: widget.onFlashbackTap,
                              ),
                            ),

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
                              selectedMemoId: selectedMemoId,
                              onMemoSelected: (memo) {
                                ref
                                    .read(selectedMemoProvider.notifier)
                                    .select(memo);
                              },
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
                              selectedMemoId: selectedMemoId,
                              onMemoSelected: (memo) {
                                ref
                                    .read(selectedMemoProvider.notifier)
                                    .select(memo);
                              },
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

// ================== 以下、既存のウィジェットをそのまま移動 ==================

class _WatcherStatusBadge extends StatelessWidget {
  final WatcherState state;

  const _WatcherStatusBadge({required this.state});

  @override
  Widget build(BuildContext context) {
    final (color, icon, tooltip) = switch (state) {
      WatcherState.running => (
        Colors.green,
        Icons.visibility,
        'Watching Copilot Chat',
      ),
      WatcherState.stopped => (
        Colors.grey,
        Icons.visibility_off,
        'Watcher stopped',
      ),
      WatcherState.error => (Colors.red, Icons.error_outline, 'Watcher error'),
    };

    return Semantics(
      label: 'ファイル監視状態: $tooltip',
      child: Tooltip(
        message: tooltip,
        child: Container(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          alignment: Alignment.center,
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

class _RefreshButton extends ConsumerStatefulWidget {
  @override
  ConsumerState<_RefreshButton> createState() => _RefreshButtonState();
}

class _RefreshButtonState extends ConsumerState<_RefreshButton> {
  bool _isScanning = false;

  Future<void> _scanFiles() async {
    if (_isScanning) return;

    _logger.info('Manual file scan started');
    final stopwatch = Stopwatch()..start();
    setState(() => _isScanning = true);

    try {
      final watcher = ref.read(watcherServiceProvider);
      final count = await watcher.scanExistingFiles();
      stopwatch.stop();

      _logger.info(
        'Manual file scan completed',
        data: {
          'newMemosFound': count,
          'durationMs': stopwatch.elapsedMilliseconds,
        },
      );

      if (count > 0) {
        ref.invalidate(memosStreamProvider);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              count > 0 ? '$count件の新しいメモを発見しました' : '新しいメモはありませんでした',
            ),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e, stackTrace) {
      _logger.error(
        'Manual file scan failed',
        error: e,
        stackTrace: stackTrace,
      );
    } finally {
      if (mounted) {
        setState(() => _isScanning = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: _isScanning ? 'ファイルをスキャン中' : 'ファイルをスキャン',
      hint: '手動でファイルをスキャンして新しいメモを探します',
      button: true,
      child: Tooltip(
        message: 'ファイルをスキャン',
        child: IconButton(
          onPressed: _isScanning ? null : _scanFiles,
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          icon: _isScanning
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

class _SortDropdown extends ConsumerWidget {
  const _SortDropdown();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentSort = ref.watch(sortOptionProvider);

    return Semantics(
      label: '並べ替え: ${currentSort.label}',
      hint: 'タップして並べ替え順を変更',
      child: Row(
        children: [
          ExcludeSemantics(
            child: Icon(
              Icons.sort,
              size: 18,
              color: Theme.of(context).hintColor,
            ),
          ),
          const SizedBox(width: 8),
          ExcludeSemantics(
            child: Text(
              '並べ替え:',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).hintColor,
              ),
            ),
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
            onChanged: (value) {
              if (value != null) {
                _logger.debug(
                  'Sort option changed',
                  data: {'option': value.name},
                );
                ref.read(sortOptionProvider.notifier).set(value);
              }
            },
          ),
        ],
      ),
    );
  }
}

class _FilterDropdown extends ConsumerWidget {
  const _FilterDropdown();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentFilter = ref.watch(filterOptionProvider);

    return Semantics(
      label: '表示フィルター: ${currentFilter.label}',
      hint: 'タップして表示するメモの種類を変更',
      child: Row(
        children: [
          ExcludeSemantics(
            child: Icon(
              Icons.filter_list,
              size: 18,
              color: Theme.of(context).hintColor,
            ),
          ),
          const SizedBox(width: 8),
          ExcludeSemantics(
            child: Text(
              '表示:',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).hintColor,
              ),
            ),
          ),
          const SizedBox(width: 8),
          DropdownButton<MemoFilterOption>(
            value: currentFilter,
            underline: const SizedBox.shrink(),
            isDense: true,
            borderRadius: BorderRadius.circular(8),
            items: MemoFilterOption.values.map((option) {
              return DropdownMenuItem(
                value: option,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ExcludeSemantics(
                      child: Icon(
                        _getFilterIcon(option),
                        size: 16,
                        color: Theme.of(context).hintColor,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      option.label,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                _logger.debug(
                  'Filter option changed',
                  data: {'option': value.name},
                );
                ref.read(filterOptionProvider.notifier).set(value);
              }
            },
          ),
        ],
      ),
    );
  }

  IconData _getFilterIcon(MemoFilterOption option) {
    return switch (option) {
      MemoFilterOption.active => Icons.inbox,
      MemoFilterOption.archived => Icons.archive,
      MemoFilterOption.all => Icons.all_inbox,
    };
  }
}

class _SourceFilterDropdown extends ConsumerWidget {
  const _SourceFilterDropdown();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentFilter = ref.watch(sourceFilterProvider);

    return Semantics(
      label: 'ソースフィルター: ${currentFilter.label}',
      hint: 'タップしてソース別に絞り込み',
      child: Row(
        children: [
          ExcludeSemantics(
            child: Icon(
              Icons.source,
              size: 18,
              color: Theme.of(context).hintColor,
            ),
          ),
          const SizedBox(width: 8),
          ExcludeSemantics(
            child: Text(
              'ソース:',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).hintColor,
              ),
            ),
          ),
          const SizedBox(width: 8),
          DropdownButton<SourceFilterOption>(
            value: currentFilter,
            underline: const SizedBox.shrink(),
            isDense: true,
            borderRadius: BorderRadius.circular(8),
            items: SourceFilterOption.values.map((option) {
              return DropdownMenuItem(
                value: option,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ExcludeSemantics(
                      child: Icon(
                        _getSourceIcon(option),
                        size: 16,
                        color: _getSourceColor(option),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      option.label,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                _logger.debug(
                  'Source filter changed',
                  data: {'option': value.name},
                );
                ref.read(sourceFilterProvider.notifier).set(value);
              }
            },
          ),
        ],
      ),
    );
  }

  IconData _getSourceIcon(SourceFilterOption option) {
    return switch (option) {
      SourceFilterOption.all => Icons.all_inclusive,
      SourceFilterOption.copilot => Icons.assistant,
      SourceFilterOption.claudeDesktop => Icons.chat_bubble_outline,
      SourceFilterOption.chatgpt => Icons.smart_toy,
    };
  }

  Color _getSourceColor(SourceFilterOption option) {
    return switch (option) {
      SourceFilterOption.all => Colors.grey,
      SourceFilterOption.copilot => Colors.blue,
      SourceFilterOption.claudeDesktop => Colors.orange,
      SourceFilterOption.chatgpt => Colors.teal,
    };
  }
}

class _DateRangeFilterDropdown extends ConsumerWidget {
  const _DateRangeFilterDropdown();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentFilter = ref.watch(dateRangeFilterProvider);

    return Semantics(
      label: '期間フィルター: ${currentFilter.label}',
      hint: 'タップして期間で絞り込み',
      child: Row(
        children: [
          ExcludeSemantics(
            child: Icon(
              Icons.calendar_today,
              size: 18,
              color: Theme.of(context).hintColor,
            ),
          ),
          const SizedBox(width: 8),
          ExcludeSemantics(
            child: Text(
              '期間:',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).hintColor,
              ),
            ),
          ),
          const SizedBox(width: 8),
          DropdownButton<DateRangeFilterOption>(
            value: currentFilter,
            underline: const SizedBox.shrink(),
            isDense: true,
            borderRadius: BorderRadius.circular(8),
            items: DateRangeFilterOption.values.map((option) {
              return DropdownMenuItem(
                value: option,
                child: Text(
                  option.label,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                _logger.debug(
                  'Date range filter changed',
                  data: {'option': value.name},
                );
                ref.read(dateRangeFilterProvider.notifier).set(value);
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
  final void Function(AIMemo memo)? onPinToggle;
  final String? selectedMemoId;
  final void Function(AIMemo memo)? onMemoSelected;

  const _MemoGrid({
    required this.memos,
    this.onPinToggle,
    this.selectedMemoId,
    this.onMemoSelected,
  });

  void _openMemoDetail(BuildContext context, AIMemo memo) {
    _logger.info(
      'Opening memo detail',
      data: {'memoId': memo.id, 'title': memo.title},
    );
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => MemoDetailScreen(memo: memo)));
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SliverGrid(
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: UIConstants.memoCardMaxWidth,
        mainAxisSpacing: UIConstants.gridSpacing,
        crossAxisSpacing: UIConstants.gridSpacing,
        childAspectRatio: UIConstants.cardAspectRatio,
      ),
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final memo = memos[index];
          final isSelected = memo.id == selectedMemoId;

          return RepaintBoundary(
            child: Container(
              decoration: isSelected
                  ? BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: colorScheme.primary, width: 2),
                    )
                  : null,
              child: MemoCard(
                key: ValueKey(memo.id),
                memo: memo,
                onTap: () {
                  // シングルクリックで選択、ダブルクリックは MemoCard 内で処理
                  if (onMemoSelected != null) {
                    onMemoSelected!(memo);
                  } else {
                    _openMemoDetail(context, memo);
                  }
                },
                onPinToggle: () => onPinToggle?.call(memo),
              ),
            ),
          );
        },
        childCount: memos.length,
        addAutomaticKeepAlives: false,
        findChildIndexCallback: (Key key) {
          if (key is ValueKey<String>) {
            final index = memos.indexWhere((m) => m.id == key.value);
            return index >= 0 ? index : null;
          }
          return null;
        },
      ),
    );
  }
}
