import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:synapse_core/synapse_core.dart';
import 'package:synapse_ui/synapse_ui.dart';

/// UI層のLogger
final _logger = Logger.ui('SharedAllMemosView');

/// 検索フィルタリング（同期版）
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

/// 共通 AllMemosView
///
/// Desktop と Web で共有するメモ一覧ビュー。
/// プラットフォーム固有の機能はコールバックで注入。
class SharedAllMemosView extends ConsumerStatefulWidget {
  /// メモデータの AsyncValue
  final AsyncValue<List<AIMemo>> memosAsync;

  /// Flashbackバナーを表示するか
  final bool showFlashbackBanner;

  /// Flashbackアイテム数
  final int flashbackItemCount;

  /// Flashbackバナータップ時のコールバック
  final VoidCallback? onFlashbackTap;

  /// メモタップ時のコールバック
  final void Function(AIMemo memo) onMemoTap;

  /// ピン留めトグル時のコールバック
  final Future<void> Function(AIMemo memo)? onPinToggle;

  /// リフレッシュ時のコールバック（nullの場合はボタン非表示）
  final Future<void> Function()? onRefresh;

  /// 追加のアクションウィジェット（監視状態バッジなど）
  final List<Widget>? extraActions;

  /// 3カラムレイアウト用の詳細パネルビルダー（nullの場合は詳細パネルなし）
  final Widget Function(AIMemo memo)? detailPanelBuilder;

  /// 詳細パネルを閉じる時のコールバック
  final VoidCallback? onDetailClose;

  const SharedAllMemosView({
    required this.memosAsync,
    required this.onMemoTap,
    super.key,
    this.showFlashbackBanner = true,
    this.flashbackItemCount = 0,
    this.onFlashbackTap,
    this.onPinToggle,
    this.onRefresh,
    this.extraActions,
    this.detailPanelBuilder,
    this.onDetailClose,
  });

  @override
  ConsumerState<SharedAllMemosView> createState() => _SharedAllMemosViewState();
}

class _SharedAllMemosViewState extends ConsumerState<SharedAllMemosView> {
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  final _listFocusNode = FocusNode();
  final _scrollController = ScrollController();

  /// 現在表示されているメモリスト（キーボードナビゲーション用）
  List<AIMemo> _currentMemos = [];

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    _listFocusNode.dispose();
    _scrollController.dispose();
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
      widget.onMemoTap(selectedMemo);
    }
  }

  /// Escape で選択解除
  void _clearSelection() {
    ref.read(selectedMemoProvider.notifier).clear();
    widget.onDetailClose?.call();
  }

  @override
  Widget build(BuildContext context) {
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
        child: _buildLayout(context, searchQuery, selectedMemo),
      ),
    );
  }

  Widget _buildLayout(
    BuildContext context,
    String searchQuery,
    AIMemo? selectedMemo,
  ) {
    final listContent = _buildListContent(context, searchQuery, selectedMemo);

    // 詳細パネルがある場合は3カラムレイアウト
    if (widget.detailPanelBuilder != null && selectedMemo != null) {
      return Row(
        children: [
          Expanded(child: listContent),
          Container(
            width: 480,
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(
                  color: Theme.of(context).dividerColor,
                ),
              ),
            ),
            child: widget.detailPanelBuilder!(selectedMemo),
          ),
        ],
      );
    }

    return listContent;
  }

  Widget _buildListContent(
    BuildContext context,
    String searchQuery,
    AIMemo? selectedMemo,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),

          // Search bar with optional refresh and extra actions
          Row(
            children: [
              Expanded(
                child: SynapseSearchBar(
                  controller: _searchController,
                  focusNode: _searchFocusNode,
                  onChanged: _onSearchChanged,
                  onClear: () => _onSearchChanged(''),
                ),
              ),
              if (widget.onRefresh != null) ...[
                const SizedBox(width: 8),
                _RefreshButton(onRefresh: widget.onRefresh!),
              ],
              if (widget.extraActions != null) ...widget.extraActions!,
            ],
          ),

          const SizedBox(height: 24),

          // Sort and filter options
          const SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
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
            child: widget.memosAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(child: Text('Error: $error')),
              data: (allMemos) =>
                  _buildMemosList(allMemos, searchQuery, selectedMemo),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMemosList(
    List<AIMemo> allMemos,
    String searchQuery,
    AIMemo? selectedMemo,
  ) {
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
      _currentMemos = sortMemos(filtered, ref.read(sortOptionProvider));
    });

    if (filtered.isEmpty) {
      return const EmptyMemoState();
    }

    final sortOption = ref.watch(sortOptionProvider);
    final memos = sortMemos(filtered, sortOption);
    final selectedMemoId = selectedMemo?.id;

    // アーカイブ表示時はピン止めセクションをスキップ
    if (archiveFilter == MemoFilterOption.archived) {
      return CustomScrollView(
        controller: _scrollController,
        cacheExtent: 500,
        slivers: [
          SliverToBoxAdapter(
            child: SectionHeader(
              icon: Icons.archive,
              title: 'Archived',
              count: memos.length,
            ),
          ),
          _MemoGrid(
            memos: memos,
            onPinToggle: widget.onPinToggle,
            selectedMemoId: selectedMemoId,
            onMemoSelected: (memo) {
              ref.read(selectedMemoProvider.notifier).select(memo);
            },
            onMemoTap: widget.onMemoTap,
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

    return CustomScrollView(
      controller: _scrollController,
      cacheExtent: 500,
      slivers: [
        // Today's Flashback バナー
        if (widget.showFlashbackBanner && widget.flashbackItemCount > 0)
          SliverToBoxAdapter(
            child: TodayFlashbackBanner(
              itemCount: widget.flashbackItemCount,
              onTap: widget.onFlashbackTap,
            ),
          ),

        // Pinned section
        if (pinnedMemos.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: SectionHeader(
              icon: Icons.push_pin,
              title: 'Pinned',
              count: pinnedMemos.length,
            ),
          ),
          _MemoGrid(
            memos: pinnedMemos,
            onPinToggle: widget.onPinToggle,
            selectedMemoId: selectedMemoId,
            onMemoSelected: (memo) {
              ref.read(selectedMemoProvider.notifier).select(memo);
            },
            onMemoTap: widget.onMemoTap,
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],

        // Recent section
        if (recentMemos.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: SectionHeader(
              icon: Icons.access_time,
              title: 'Recent',
              count: recentMemos.length,
            ),
          ),
          _MemoGrid(
            memos: recentMemos,
            onPinToggle: widget.onPinToggle,
            selectedMemoId: selectedMemoId,
            onMemoSelected: (memo) {
              ref.read(selectedMemoProvider.notifier).select(memo);
            },
            onMemoTap: widget.onMemoTap,
          ),
        ],
      ],
    );
  }
}

class _RefreshButton extends StatefulWidget {
  final Future<void> Function() onRefresh;

  const _RefreshButton({required this.onRefresh});

  @override
  State<_RefreshButton> createState() => _RefreshButtonState();
}

class _RefreshButtonState extends State<_RefreshButton> {
  bool _isLoading = false;

  Future<void> _doRefresh() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);
    try {
      await widget.onRefresh();
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: _isLoading ? 'リフレッシュ中' : 'リフレッシュ',
      button: true,
      child: Tooltip(
        message: 'リフレッシュ',
        child: IconButton(
          onPressed: _isLoading ? null : _doRefresh,
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          icon: _isLoading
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

class _MemoGrid extends StatelessWidget {
  final List<AIMemo> memos;
  final Future<void> Function(AIMemo memo)? onPinToggle;
  final String? selectedMemoId;
  final void Function(AIMemo memo)? onMemoSelected;
  final void Function(AIMemo memo) onMemoTap;

  const _MemoGrid({
    required this.memos,
    required this.onMemoTap,
    this.onPinToggle,
    this.selectedMemoId,
    this.onMemoSelected,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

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
                  if (onMemoSelected != null) {
                    onMemoSelected!(memo);
                  } else {
                    onMemoTap(memo);
                  }
                },
                onPinToggle: onPinToggle != null
                    ? () => onPinToggle!(memo)
                    : null,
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
