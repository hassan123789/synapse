import 'package:flutter/material.dart';
import 'package:synapse_core/synapse_core.dart';
import 'package:synapse_ui/synapse_ui.dart';

/// Command Palette のアクションを構築するヘルパー
///
/// Desktop と Web で共通のコマンドアクションを提供。
/// プラットフォーム固有のアクションは追加で渡せる。
class CommandActionsBuilder {
  CommandActionsBuilder({
    required this.onNavigateTo,
    required this.onSettingsTap,
    required this.setSourceFilter,
    required this.setDateRangeFilter,
    required this.setArchiveFilter,
    required this.setSortOption,
    this.extraActions = const [],
  });

  /// ナビゲーション変更コールバック
  final void Function(HomeDestination destination) onNavigateTo;

  /// 設定画面へ遷移
  final VoidCallback onSettingsTap;

  /// ソースフィルター設定
  final void Function(SourceFilterOption option) setSourceFilter;

  /// 期間フィルター設定
  final void Function(DateRangeFilterOption option) setDateRangeFilter;

  /// アーカイブフィルター設定
  final void Function(MemoFilterOption option) setArchiveFilter;

  /// ソートオプション設定
  final void Function(MemoSortOption option) setSortOption;

  /// プラットフォーム固有の追加アクション
  final List<CommandAction> extraActions;

  /// 全アクションリストを構築
  List<CommandAction> build() {
    return [
      // ナビゲーション
      CommandAction(
        icon: Icons.wb_sunny,
        title: 'Today',
        subtitle: 'ダッシュボードを表示',
        shortcut: '⌘0',
        category: 'ナビゲーション',
        onExecute: () => onNavigateTo(HomeDestination.today),
      ),
      CommandAction(
        icon: Icons.home,
        title: 'すべてのメモを表示',
        subtitle: 'ホーム画面に戻る',
        shortcut: '⌘1',
        category: 'ナビゲーション',
        onExecute: () => onNavigateTo(HomeDestination.all),
      ),
      CommandAction(
        icon: Icons.replay_circle_filled,
        title: 'フラッシュバックを開始',
        subtitle: '今日の復習セッション',
        shortcut: '⌘2',
        category: 'ナビゲーション',
        onExecute: () => onNavigateTo(HomeDestination.flashback),
      ),
      CommandAction(
        icon: Icons.explore,
        title: '発見を表示',
        subtitle: 'セマンティック検索',
        shortcut: '⌘3',
        category: 'ナビゲーション',
        onExecute: () => onNavigateTo(HomeDestination.discover),
      ),
      CommandAction(
        icon: Icons.settings,
        title: '設定を開く',
        subtitle: 'アプリの設定を変更',
        shortcut: '⌘,',
        category: 'ナビゲーション',
        onExecute: onSettingsTap,
      ),

      // フィルター - ソース
      CommandAction(
        icon: Icons.assistant,
        title: 'Copilot のメモのみ表示',
        subtitle: 'ソースでフィルター',
        category: 'フィルター',
        onExecute: () {
          setSourceFilter(SourceFilterOption.copilot);
          onNavigateTo(HomeDestination.all);
        },
      ),
      CommandAction(
        icon: Icons.chat_bubble_outline,
        title: 'Claude のメモのみ表示',
        subtitle: 'ソースでフィルター',
        category: 'フィルター',
        onExecute: () {
          setSourceFilter(SourceFilterOption.claudeDesktop);
          onNavigateTo(HomeDestination.all);
        },
      ),
      CommandAction(
        icon: Icons.smart_toy,
        title: 'ChatGPT のメモのみ表示',
        subtitle: 'ソースでフィルター',
        category: 'フィルター',
        onExecute: () {
          setSourceFilter(SourceFilterOption.chatgpt);
          onNavigateTo(HomeDestination.all);
        },
      ),
      CommandAction(
        icon: Icons.all_inclusive,
        title: 'すべてのソースを表示',
        subtitle: 'フィルターをリセット',
        category: 'フィルター',
        onExecute: () => setSourceFilter(SourceFilterOption.all),
      ),

      // フィルター - 期間
      CommandAction(
        icon: Icons.today,
        title: '今日のメモのみ表示',
        subtitle: '期間でフィルター',
        category: 'フィルター',
        onExecute: () {
          setDateRangeFilter(DateRangeFilterOption.today);
          onNavigateTo(HomeDestination.all);
        },
      ),
      CommandAction(
        icon: Icons.date_range,
        title: '今週のメモのみ表示',
        subtitle: '期間でフィルター',
        category: 'フィルター',
        onExecute: () {
          setDateRangeFilter(DateRangeFilterOption.thisWeek);
          onNavigateTo(HomeDestination.all);
        },
      ),
      CommandAction(
        icon: Icons.calendar_month,
        title: '今月のメモのみ表示',
        subtitle: '期間でフィルター',
        category: 'フィルター',
        onExecute: () {
          setDateRangeFilter(DateRangeFilterOption.thisMonth);
          onNavigateTo(HomeDestination.all);
        },
      ),
      CommandAction(
        icon: Icons.all_inbox,
        title: 'すべての期間を表示',
        subtitle: 'フィルターをリセット',
        category: 'フィルター',
        onExecute: () => setDateRangeFilter(DateRangeFilterOption.all),
      ),

      // フィルター - 表示
      CommandAction(
        icon: Icons.inbox,
        title: 'アクティブなメモのみ表示',
        subtitle: 'アーカイブを除外',
        category: 'フィルター',
        onExecute: () => setArchiveFilter(MemoFilterOption.active),
      ),
      CommandAction(
        icon: Icons.archive,
        title: 'アーカイブを表示',
        subtitle: 'アーカイブされたメモのみ',
        category: 'フィルター',
        onExecute: () {
          setArchiveFilter(MemoFilterOption.archived);
          onNavigateTo(HomeDestination.all);
        },
      ),

      // ソート
      CommandAction(
        icon: Icons.sort,
        title: '更新日時で並べ替え（新しい順）',
        subtitle: 'ソート順を変更',
        category: 'ソート',
        onExecute: () => setSortOption(MemoSortOption.updatedDesc),
      ),
      CommandAction(
        icon: Icons.sort,
        title: '作成日時で並べ替え（新しい順）',
        subtitle: 'ソート順を変更',
        category: 'ソート',
        onExecute: () => setSortOption(MemoSortOption.createdDesc),
      ),
      CommandAction(
        icon: Icons.sort_by_alpha,
        title: 'タイトルで並べ替え（A-Z）',
        subtitle: 'ソート順を変更',
        category: 'ソート',
        onExecute: () => setSortOption(MemoSortOption.titleAsc),
      ),

      // プラットフォーム固有のアクション
      ...extraActions,
    ];
  }
}

/// メモ検索ヘルパー
///
/// Command Palette のメモ検索機能を提供
List<CommandSearchResult> searchMemosForPalette(
  List<AIMemo> memos,
  String query,
) {
  if (query.isEmpty) return [];

  final lowerQuery = query.toLowerCase();
  return memos
      .where(
        (memo) =>
            memo.title.toLowerCase().contains(lowerQuery) ||
            (memo.summary?.toLowerCase().contains(lowerQuery) ?? false),
      )
      .take(8)
      .map(
        (memo) => CommandSearchResult(
          icon: Icons.article,
          title: memo.title,
          subtitle: memo.summary ?? 'メモを表示',
          type: memo.source.platform.name,
          data: memo.id,
        ),
      )
      .toList();
}
