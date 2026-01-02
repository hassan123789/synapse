import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:synapse_core/synapse_core.dart';
import 'package:synapse_ui/synapse_ui.dart';

import '../../core/page_transitions.dart';
import '../../providers/memo_providers.dart';
import '../memo_detail/memo_detail_screen.dart';
import '../settings/settings_screen.dart';
import '../import/file_import_screen.dart';

/// UI層のLogger
final _logger = Logger.ui('HomeScreen');

/// ページネーション設定
const int _kPageSize = 30; // 一度に表示する件数

/// 表示件数状態（ページネーション用）
class DisplayCountNotifier extends Notifier<int> {
  @override
  int build() => _kPageSize;

  void loadMore() => state += _kPageSize;
  void reset() => state = _kPageSize;
}

final displayCountProvider = NotifierProvider<DisplayCountNotifier, int>(DisplayCountNotifier.new);

/// 検索クエリ状態
class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void set(String query) {
    state = query;
    // 検索時はページネーションをリセット
  }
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
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _focusSearch() {
    _searchFocusNode.requestFocus();
  }

  void _scrollToTop() {
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  void _openSettings() {
    Navigator.push(
      context,
      SlideUpPageRoute(page: const SettingsScreen()),
    );
  }

  void _openImport() {
    Navigator.push(
      context,
      SlideUpPageRoute(page: const FileImportScreen()),
    );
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

    // キーボードショートカット (世界基準: 効率的なナビゲーション)
    return CallbackShortcuts(
      bindings: {
        // 検索フォーカス
        const SingleActivator(LogicalKeyboardKey.keyK, control: true): _focusSearch,
        const SingleActivator(LogicalKeyboardKey.slash): _focusSearch,
        // 設定を開く
        const SingleActivator(LogicalKeyboardKey.comma, control: true): _openSettings,
        // インポートを開く
        const SingleActivator(LogicalKeyboardKey.keyI, control: true): _openImport,
        // 更新
        const SingleActivator(LogicalKeyboardKey.keyR, control: true): () => ref.invalidate(memosStreamProvider),
        // トップにスクロール
        const SingleActivator(LogicalKeyboardKey.home): _scrollToTop,
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          appBar: AppBar(
            title: Semantics(
              header: true,
              child: const Text('Synapse'),
            ),
            actions: [
              // タッチターゲット48x48pt (Apple HIG準拠)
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
                    loading: () => const MemoListSkeleton(itemCount: 5),
                    error: (error, stack) => _ErrorState(
                      error: error,
                      onRetry: () => ref.invalidate(memosStreamProvider),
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
                      final allRecentMemos = memos.where((m) => !m.isPinned && !m.isArchived).toList();

                      // ページネーション: 表示件数を制限
                      final displayCount = ref.watch(displayCountProvider);
                      final recentMemos = allRecentMemos.take(displayCount).toList();
                      final hasMore = allRecentMemos.length > displayCount;

                      return CustomScrollView(
                        controller: _scrollController,
                        // パフォーマンス最適化: 画面外をキャッシュ
                        cacheExtent: 500,
                        slivers: [
                          // Pinned section (常に全表示 - 通常は少数)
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

                          // Recent section (ページネーション適用)
                          if (recentMemos.isNotEmpty) ...[
                            SliverToBoxAdapter(
                              child: _SectionHeader(
                                icon: Icons.access_time,
                                title: 'Recent',
                                count: allRecentMemos.length,
                              ),
                            ),
                            _MemoGrid(
                              memos: recentMemos,
                              onPinToggle: _togglePin,
                            ),
                          ],

                          // 「もっと読み込む」ボタン
                          if (hasMore)
                            SliverToBoxAdapter(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 24),
                                child: Center(
                                  child: FilledButton.tonalIcon(
                                    onPressed: () {
                                      ref.read(displayCountProvider.notifier).loadMore();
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

    return Semantics(
      label: '並び替え: ${currentSort.label}',
      button: true,
      child: DropdownButton<MemoSortOption>(
        value: currentSort,
        items: MemoSortOption.values.map((option) {
          return DropdownMenuItem(
            value: option,
            child: Semantics(
              label: option.label,
              excludeSemantics: true,
              child: Text(option.label),
            ),
          );
        }).toList(),
        onChanged: (option) {
          if (option != null) {
            ref.read(sortOptionProvider.notifier).set(option);
          }
        },
      ),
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
    // パフォーマンス最適化: 固定高さでintrinsicパスを回避
    // mainAxisExtent を指定することで各カードの高さ計算をスキップ
    return SliverGrid(
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 350,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        mainAxisExtent: 220, // 固定高さ: intrinsicパス回避で大幅高速化
      ),
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final memo = memos[index];
          // AutomaticKeepAliveで再ビルド防止
          return _MemoCardWrapper(
            memo: memo,
            onTap: () {
              Navigator.push(
                context,
                ScaleFadePageRoute(
                  page: MemoDetailScreen(memo: memo),
                ),
              );
            },
            onPinToggle: onPinToggle != null ? () => onPinToggle!(memo) : null,
          );
        },
        childCount: memos.length,
        // addAutomaticKeepAlives: true, // デフォルトでtrue
      ),
    );
  }
}

/// パフォーマンス最適化: AutomaticKeepAliveでスクロール時の再ビルドを防止
class _MemoCardWrapper extends StatefulWidget {
  final AIMemo memo;
  final VoidCallback? onTap;
  final VoidCallback? onPinToggle;

  const _MemoCardWrapper({
    required this.memo,
    this.onTap,
    this.onPinToggle,
  });

  @override
  State<_MemoCardWrapper> createState() => _MemoCardWrapperState();
}

class _MemoCardWrapperState extends State<_MemoCardWrapper>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context); // AutomaticKeepAliveClientMixin requires this
    return MemoCard(
      memo: widget.memo,
      onTap: widget.onTap,
      onPinToggle: widget.onPinToggle,
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Semantics(
        liveRegion: true, // 状態変化を通知
        label: 'メモがありません。AI会話をインポートするか、Google Driveから同期してください。',
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.description_outlined,
                size: 80,
                color: theme.hintColor.withValues(alpha: 0.3),
              ),
              const SizedBox(height: 24),
              Text(
                'メモがありません',
                style: theme.textTheme.titleLarge?.copyWith(
                  color: theme.hintColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'AI会話をインポートするか、Google Driveから同期してください',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.hintColor,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              // CTA: 明確なアクションボタン (タッチターゲット48pt+)
              Wrap(
                spacing: 12,
                runSpacing: 12,
                alignment: WrapAlignment.center,
                children: [
                  Semantics(
                    button: true,
                    label: 'ファイルからインポート',
                    child: FilledButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          SlideUpPageRoute(
                            page: const FileImportScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.file_upload_outlined),
                      label: const Text('ファイルからインポート'),
                    ),
                  ),
                  Semantics(
                    button: true,
                    label: 'Google Drive連携',
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          SlideUpPageRoute(
                            page: const SettingsScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.cloud_outlined),
                      label: const Text('Google Drive連携'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// エラー状態ウィジェット
/// リトライ機能付きのユーザーフレンドリーなエラー表示
class _ErrorState extends StatelessWidget {
  const _ErrorState({
    required this.error,
    required this.onRetry,
  });

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Semantics(
        liveRegion: true, // エラー発生を即座に通知
        label: 'エラー: データの読み込みに失敗しました。接続を確認して再試行してください。',
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: theme.colorScheme.errorContainer.withValues(alpha: 0.3),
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
              Semantics(
                button: true,
                label: '再試行',
                child: FilledButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh),
                  label: const Text('再試行'),
                ),
              ),
              if (kDebugMode) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    error.toString(),
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontFamily: 'monospace',
                      color: theme.colorScheme.error,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
