import 'package:flutter/material.dart';

/// 右サイドに表示される詳細パネル（3カラムレイアウト用）
///
/// Linear/Slack スタイルのスライドイン詳細パネル。
/// リストからアイテムを選択すると右側に詳細が表示される。
class DetailPanel extends StatelessWidget {
  /// パネルのコンテンツ
  final Widget child;

  /// パネルを閉じるコールバック
  final VoidCallback? onClose;

  /// パネルの幅（デフォルト: 480px）
  final double width;

  /// パネルの最小幅
  final double minWidth;

  /// パネルの最大幅
  final double maxWidth;

  /// ヘッダータイトル
  final String? title;

  /// ヘッダーのアクションボタン
  final List<Widget>? actions;

  /// 区切り線を表示するか
  final bool showDivider;

  const DetailPanel({
    required this.child,
    super.key,
    this.onClose,
    this.width = 480,
    this.minWidth = 320,
    this.maxWidth = 640,
    this.title,
    this.actions,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      width: width.clamp(minWidth, maxWidth),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: showDivider
            ? Border(
                left: BorderSide(
                  color: colorScheme.outlineVariant,
                ),
              )
            : null,
      ),
      child: Column(
        children: [
          // ヘッダー
          if (title != null || onClose != null || actions != null)
            _DetailPanelHeader(
              title: title,
              onClose: onClose,
              actions: actions,
            ),

          // コンテンツ
          Expanded(child: child),
        ],
      ),
    );
  }
}

/// 詳細パネルのヘッダー
class _DetailPanelHeader extends StatelessWidget {
  final String? title;
  final VoidCallback? onClose;
  final List<Widget>? actions;

  const _DetailPanelHeader({
    this.title,
    this.onClose,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: colorScheme.outlineVariant,
          ),
        ),
      ),
      child: Row(
        children: [
          // 閉じるボタン
          if (onClose != null)
            IconButton(
              onPressed: onClose,
              icon: const Icon(Icons.close, size: 20),
              tooltip: '閉じる (Escape)',
              visualDensity: VisualDensity.compact,
            ),

          // タイトル
          if (title != null) ...[
            if (onClose != null) const SizedBox(width: 4),
            Expanded(
              child: Text(
                title!,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ] else
            const Spacer(),

          // アクションボタン
          if (actions != null) ...actions!,
        ],
      ),
    );
  }
}

/// アニメーション付き詳細パネル
///
/// isVisible で表示/非表示を切り替えると、
/// スライドイン/スライドアウトアニメーションが適用される。
class AnimatedDetailPanel extends StatelessWidget {
  /// パネルが表示されているか
  final bool isVisible;

  /// パネルのコンテンツ
  final Widget child;

  /// パネルを閉じるコールバック
  final VoidCallback? onClose;

  /// パネルの幅
  final double width;

  /// アニメーションの長さ
  final Duration duration;

  /// ヘッダータイトル
  final String? title;

  /// ヘッダーのアクションボタン
  final List<Widget>? actions;

  const AnimatedDetailPanel({
    required this.isVisible,
    required this.child,
    super.key,
    this.onClose,
    this.width = 480,
    this.duration = const Duration(milliseconds: 200),
    this.title,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: duration,
      transitionBuilder: (child, animation) {
        final slideAnimation =
            Tween<Offset>(
              begin: const Offset(1, 0),
              end: Offset.zero,
            ).animate(
              CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              ),
            );

        return SlideTransition(
          position: slideAnimation,
          child: child,
        );
      },
      child: isVisible
          ? DetailPanel(
              key: const ValueKey('detail-panel-visible'),
              width: width,
              onClose: onClose,
              title: title,
              actions: actions,
              child: child,
            )
          : const SizedBox.shrink(key: ValueKey('detail-panel-hidden')),
    );
  }
}

/// 3カラムレイアウトのコンテナ
///
/// - 左: サイドバー（AppShell で管理）
/// - 中央: リスト
/// - 右: 詳細パネル（選択時のみ表示）
class ThreeColumnLayout extends StatelessWidget {
  /// リスト部分のコンテンツ
  final Widget list;

  /// 詳細パネルのコンテンツ（null の場合は非表示）
  final Widget? detail;

  /// 詳細パネルを閉じるコールバック
  final VoidCallback? onDetailClose;

  /// 詳細パネルのタイトル
  final String? detailTitle;

  /// 詳細パネルのアクション
  final List<Widget>? detailActions;

  /// 詳細パネルの幅
  final double detailWidth;

  /// リストの最小幅
  final double listMinWidth;

  const ThreeColumnLayout({
    required this.list,
    super.key,
    this.detail,
    this.onDetailClose,
    this.detailTitle,
    this.detailActions,
    this.detailWidth = 480,
    this.listMinWidth = 320,
  });

  @override
  Widget build(BuildContext context) {
    final hasDetail = detail != null;

    return LayoutBuilder(
      builder: (context, constraints) {
        // 画面幅が狭い場合は詳細パネルをオーバーレイ表示
        final useOverlay = constraints.maxWidth < listMinWidth + detailWidth;

        if (useOverlay && hasDetail) {
          // オーバーレイモード: リストの上に詳細パネルを重ねる
          return Stack(
            children: [
              // リスト（背面）
              list,

              // 詳細パネル（前面）
              Positioned.fill(
                child: GestureDetector(
                  onTap: onDetailClose,
                  child: Container(
                    color: Colors.black26,
                  ),
                ),
              ),
              Positioned(
                top: 0,
                bottom: 0,
                right: 0,
                child: DetailPanel(
                  width: constraints.maxWidth * 0.85,
                  onClose: onDetailClose,
                  title: detailTitle,
                  actions: detailActions,
                  child: detail!,
                ),
              ),
            ],
          );
        }

        // 通常モード: 横並び
        return Row(
          children: [
            // リスト部分
            Expanded(
              child: list,
            ),

            // 詳細パネル（アニメーション付き）
            AnimatedDetailPanel(
              isVisible: hasDetail,
              width: detailWidth,
              onClose: onDetailClose,
              title: detailTitle,
              actions: detailActions,
              child: detail ?? const SizedBox.shrink(),
            ),
          ],
        );
      },
    );
  }
}
