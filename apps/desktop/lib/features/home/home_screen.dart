import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:synapse_core/synapse_core.dart';
import 'package:synapse_ui/synapse_ui.dart';
import 'package:window_manager/window_manager.dart';

import '../../core/constants.dart';
import '../../providers/memo_providers.dart';
import '../../providers/watcher_providers.dart';
import '../memo_detail/memo_detail_screen.dart';
import 'widgets/title_bar.dart';

/// UI層のLogger
final _logger = Logger.ui('HomeScreen');

/// 検索フィルタリング（同期版 - メモ数が少ない場合は十分高速）
List<AIMemo> _filterMemos(List<AIMemo> memos, String query) {
  if (query.isEmpty) return memos;

  final stopwatch = Stopwatch()..start();
  final lowerQuery = query.toLowerCase();
  final result = memos.where((m) {
    // タイトル検索（最も軽量）
    if (m.title.toLowerCase().contains(lowerQuery)) return true;
    // サマリー検索（nullの場合はスキップ）
    final summary = m.summary;
    if (summary != null && summary.toLowerCase().contains(lowerQuery)) return true;
    // メッセージ検索は重いので最初の5個のみ
    final messagesToCheck = m.messages.take(5);
    return messagesToCheck.any((msg) =>
        msg.content.toLowerCase().contains(lowerQuery));
  }).toList();
  stopwatch.stop();

  _logger.debug('Search filter applied', data: {
    'query': query,
    'inputCount': memos.length,
    'resultCount': result.length,
    'durationMs': stopwatch.elapsedMilliseconds,
  });

  return result;
}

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
    _logger.debug('Search query changed', data: {'query': query});
    ref.read(searchQueryProvider.notifier).set(query);
  }

  /// ピン留め切り替え - Undo機能付き
  ///
  /// 世界基準: Flutter Accessibility Checklist
  /// "Important actions should be able to be undone"
  Future<void> _togglePin(AIMemo memo) async {
    _logger.info('Toggle pin', data: {'memoId': memo.id, 'title': memo.title, 'wasPinned': memo.isPinned});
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
              // Undo: 元の状態に戻す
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
                          children: [
                            const _SortDropdown(),
                            const SizedBox(width: 16),
                            const _SourceFilterDropdown(),
                            const SizedBox(width: 16),
                            const _DateRangeFilterDropdown(),
                            const SizedBox(width: 16),
                            const _FilterDropdown(),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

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
                            // 検索フィルタリング
                            final searched = _filterMemos(allMemos, searchQuery);

                            // 全フィルターを適用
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
                                  ),
                                ],
                              );
                            }
                            final pinnedMemos = memos.where((m) => m.isPinned && !m.isArchived).toList();
                            final recentMemos = memos.where((m) => !m.isPinned && !m.isArchived).toList();

                            return CustomScrollView(
                              // cacheExtent でビューポート外のウィジェットをキャッシュ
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

    // 世界基準: Semanticsでスクリーンリーダー対応
    return Semantics(
      label: 'ファイル監視状態: $tooltip',
      child: Tooltip(
        message: tooltip,
        child: Container(
          // 世界基準: 48dpタッチターゲット確保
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

/// セクションヘッダー - アクセシビリティ対応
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

/// 手動リフレッシュボタン - 既存ファイルをスキャン
/// 世界基準: 48dpタッチターゲット、Semantics完備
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

      _logger.info('Manual file scan completed', data: {
        'newMemosFound': count,
        'durationMs': stopwatch.elapsedMilliseconds,
      });

      if (count > 0) {
        ref.invalidate(memosStreamProvider);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(count > 0
                ? '$count件の新しいメモを発見しました'
                : '新しいメモはありませんでした'),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e, stackTrace) {
      _logger.error('Manual file scan failed', error: e, stackTrace: stackTrace);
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
          // 世界基準: 48dpタッチターゲット確保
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

/// ソートドロップダウン - アクセシビリティ対応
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
                _logger.debug('Sort option changed', data: {'option': value.name});
                ref.read(sortOptionProvider.notifier).set(value);
              }
            },
          ),
        ],
      ),
    );
  }
}

/// アーカイブフィルタードロップダウン - アクセシビリティ対応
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
                _logger.debug('Filter option changed', data: {'option': value.name});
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

/// ソース別フィルタードロップダウン - アクセシビリティ対応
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
                _logger.debug('Source filter changed', data: {'option': value.name});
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

/// 日付範囲フィルタードロップダウン - アクセシビリティ対応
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
                _logger.debug('Date range filter changed', data: {'option': value.name});
                ref.read(dateRangeFilterProvider.notifier).set(value);
              }
            },
          ),
        ],
      ),
    );
  }
}

/// メモグリッド - パフォーマンス＆アクセシビリティ最適化
class _MemoGrid extends StatelessWidget {
  final List<AIMemo> memos;
  final void Function(AIMemo memo)? onPinToggle;

  const _MemoGrid({
    required this.memos,
    this.onPinToggle,
  });

  void _openMemoDetail(BuildContext context, AIMemo memo) {
    _logger.info('Opening memo detail', data: {
      'memoId': memo.id,
      'title': memo.title,
    });
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MemoDetailScreen(memo: memo),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
          // 🚀 RepaintBoundary で個別カードの再描画を分離
          return RepaintBoundary(
            child: MemoCard(
              key: ValueKey(memo.id),
              memo: memo,
              onTap: () => _openMemoDetail(context, memo),
              onPinToggle: () => onPinToggle?.call(memo),
            ),
          );
        },
        childCount: memos.length,
        // 🚀 addAutomaticKeepAlives を false でメモリ節約
        addAutomaticKeepAlives: false,
        // 世界基準: リスト内のアイテムにセマンティクス情報を追加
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
