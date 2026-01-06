import 'package:flutter/material.dart';
import 'package:synapse_core/synapse_core.dart';
import 'package:synapse_ui/src/widgets/memo_card.dart';

/// A responsive grid layout for memo cards (Keep-style)
class CardGrid extends StatelessWidget {
  const CardGrid({
    required this.memos,
    super.key,
    this.onMemoTap,
    this.onPinToggle,
    this.minCardWidth = 250,
    this.spacing = 16,
  });
  final List<AIMemo> memos;
  final void Function(AIMemo memo)? onMemoTap;
  final void Function(AIMemo memo)? onPinToggle;
  final double minCardWidth;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = (constraints.maxWidth / minCardWidth).floor();
        final effectiveCount = crossAxisCount.clamp(1, 4);

        return GridView.builder(
          padding: EdgeInsets.all(spacing),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: effectiveCount,
            crossAxisSpacing: spacing,
            mainAxisSpacing: spacing,
            childAspectRatio: 1.2,
          ),
          itemCount: memos.length,
          itemBuilder: (context, index) {
            final memo = memos[index];
            return MemoCard(
              memo: memo,
              onTap: () => onMemoTap?.call(memo),
              onPinToggle: () => onPinToggle?.call(memo),
            );
          },
        );
      },
    );
  }
}

/// Empty state widget when no memos exist
///
/// 2025年デザイントレンド:
/// - Glassmorphism 背景
/// - アニメーション付きアイコン
/// - 明確なCTA
class EmptyMemoState extends StatelessWidget {
  const EmptyMemoState({
    super.key,
    this.title = 'メモがありません',
    this.subtitle = 'AIとの会話を始めると、ここに保存されます',
    this.icon = Icons.lightbulb_outline,
    this.actionLabel,
    this.onAction,
  });

  /// 検索結果なし
  const EmptyMemoState.noResults({
    super.key,
    this.title = '結果が見つかりません',
    this.subtitle = '別のキーワードで検索してみてください',
    this.actionLabel,
    this.onAction,
  }) : icon = Icons.search_off_outlined;

  /// フィルター結果なし
  const EmptyMemoState.noFilterResults({
    super.key,
    this.title = '条件に一致するメモがありません',
    this.subtitle = 'フィルターを変更してみてください',
    this.actionLabel = 'フィルターをリセット',
    this.onAction,
  }) : icon = Icons.filter_alt_off_outlined;

  /// アーカイブが空
  const EmptyMemoState.emptyArchive({
    super.key,
    this.title = 'アーカイブが空です',
    this.subtitle = 'アーカイブしたメモがここに表示されます',
    this.actionLabel,
    this.onAction,
  }) : icon = Icons.archive_outlined;

  final String title;
  final String subtitle;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Glassmorphism アイコンコンテナ
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      colorScheme.primaryContainer.withValues(alpha: 0.3),
                      colorScheme.secondaryContainer.withValues(alpha: 0.2),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.1)
                        : Colors.black.withValues(alpha: 0.05),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: colorScheme.primary.withValues(alpha: 0.1),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Icon(
                  icon,
                  size: 48,
                  color: colorScheme.primary,
                ),
              ),
              const SizedBox(height: 24),

              // タイトル
              Text(
                title,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurface,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),

              // サブタイトル
              Text(
                subtitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),

              // アクションボタン
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: 24),
                FilledButton.tonal(
                  onPressed: onAction,
                  child: Text(actionLabel!),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
