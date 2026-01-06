import 'package:flutter/material.dart';
import 'package:synapse_core/synapse_core.dart';

/// Today's Flashback バナー
///
/// ホーム画面のトップに表示する「今日の振り返り」への誘導バナー
class TodayFlashbackBanner extends StatelessWidget {
  const TodayFlashbackBanner({
    required this.itemCount,
    super.key,
    this.completedCount = 0,
    this.onTap,
    this.onDismiss,
  });

  /// 今日のFlashbackアイテム数
  final int itemCount;

  /// 完了済みアイテム数
  final int completedCount;

  /// タップ時コールバック（Flashbackビューへ遷移）
  final VoidCallback? onTap;

  /// 閉じるコールバック
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // すべて完了している場合は表示しない
    if (itemCount == 0 || completedCount >= itemCount) {
      return const SizedBox.shrink();
    }

    final remaining = itemCount - completedCount;
    final progress = itemCount > 0 ? completedCount / itemCount : 0.0;

    return Semantics(
      button: true,
      label:
          '${t.banner.todayFlashback}, ${t.banner.itemsRemaining(count: remaining)}',
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        color: colorScheme.primaryContainer.withValues(alpha: 0.3),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: colorScheme.primary.withValues(alpha: 0.3),
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                // アイコン
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.replay_circle_filled,
                    color: colorScheme.primary,
                    size: 24,
                  ),
                ),

                const SizedBox(width: 12),

                // テキスト + プログレス
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t.banner.todayFlashback,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: progress,
                                backgroundColor:
                                    colorScheme.surfaceContainerHighest,
                                color: colorScheme.primary,
                                minHeight: 4,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            t.banner.itemsRemaining(count: remaining),
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: colorScheme.primary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // 矢印
                Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: colorScheme.onSurfaceVariant,
                ),

                // 閉じるボタン（オプション）
                if (onDismiss != null) ...[
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: onDismiss,
                    icon: const Icon(Icons.close, size: 18),
                    visualDensity: VisualDensity.compact,
                    tooltip: t.common.close,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
