import 'package:flutter/material.dart';

import 'package:synapse_ui/src/models/memory_processing_state.dart';
import 'package:synapse_ui/src/theme/tokens/tokens.dart';

/// メモリ処理中のインジケーター
///
/// バッチ処理や個別メモ処理の進捗を表示
class MemoryProcessingIndicator extends StatelessWidget {
  const MemoryProcessingIndicator({
    this.current,
    this.total,
    this.message,
    this.isIndeterminate = false,
    super.key,
  });

  /// MemoryProcessingState モデルから構築するファクトリコンストラクタ
  factory MemoryProcessingIndicator.fromState({
    required MemoryProcessingState state,
    int? total,
    Key? key,
  }) {
    return MemoryProcessingIndicator(
      key: key,
      message: state.currentStep.displayName,
      isIndeterminate: state.progress <= 0,
      current: state.progress > 0 ? (state.progress * 100).round() : null,
      total: state.progress > 0 ? 100 : total,
    );
  }

  /// 現在の処理数
  final int? current;

  /// 総処理数
  final int? total;

  /// 表示メッセージ
  final String? message;

  /// 不確定な進捗かどうか
  final bool isIndeterminate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final progress = (current != null && total != null && total! > 0)
        ? current! / total!
        : null;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark
            ? SynapseDarkColors.surfaceSecondary
            : SynapseLightColors.surfaceSecondary,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? SynapseDarkColors.border : SynapseLightColors.border,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ヘッダー
          Row(
            children: [
              const _PulsingDot(
                color: SynapsePrimitiveColors.indigo500,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message ?? 'メモリを処理中...',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: SynapseFontWeight.medium,
                  ),
                ),
              ),
              if (current != null && total != null)
                Text(
                  '$current / $total',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withAlpha(128),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 12),

          // プログレスバー
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(
              height: 4,
              child: isIndeterminate || progress == null
                  ? LinearProgressIndicator(
                      backgroundColor: isDark
                          ? SynapseDarkColors.surfaceTertiary
                          : SynapseLightColors.surfaceTertiary,
                      valueColor: const AlwaysStoppedAnimation(
                        SynapsePrimitiveColors.indigo500,
                      ),
                    )
                  : LinearProgressIndicator(
                      value: progress,
                      backgroundColor: isDark
                          ? SynapseDarkColors.surfaceTertiary
                          : SynapseLightColors.surfaceTertiary,
                      valueColor: const AlwaysStoppedAnimation(
                        SynapsePrimitiveColors.indigo500,
                      ),
                    ),
            ),
          ),

          // パーセンテージ
          if (progress != null) ...[
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                '${(progress * 100).round()}%',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurface.withAlpha(128),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// パルスするドット（処理中インジケーター）
class _PulsingDot extends StatefulWidget {
  const _PulsingDot({required this.color});

  final Color color;

  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    )..repeat(reverse: true);

    _animation =
        Tween<double>(
          begin: 0.5,
          end: 1,
        ).animate(
          CurvedAnimation(
            parent: _controller,
            curve: Curves.easeInOut,
          ),
        );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) => Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: widget.color.withAlpha((255 * _animation.value).round()),
        ),
      ),
    );
  }
}

/// メモリ処理完了のサマリー表示
class MemoryProcessingComplete extends StatelessWidget {
  const MemoryProcessingComplete({
    required this.factsExtracted,
    required this.linksCreated,
    required this.durationMs,
    this.onDismiss,
    super.key,
  });

  final int factsExtracted;
  final int linksCreated;
  final int durationMs;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark
            ? SynapsePrimitiveColors.green700.withAlpha(50)
            : SynapsePrimitiveColors.green50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark
              ? SynapsePrimitiveColors.green600
              : SynapsePrimitiveColors.green100,
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle,
            color: SynapsePrimitiveColors.green500,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'メモリ処理完了',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: SynapseFontWeight.semiBold,
                    color: SynapsePrimitiveColors.green700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$factsExtracted件の事実、$linksCreated件のリンク '
                  '(${(durationMs / 1000).toStringAsFixed(1)}秒)',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: isDark
                        ? SynapsePrimitiveColors.green500
                        : SynapsePrimitiveColors.green600,
                  ),
                ),
              ],
            ),
          ),
          if (onDismiss != null)
            IconButton(
              onPressed: onDismiss,
              icon: const Icon(
                Icons.close,
                size: 18,
                color: SynapsePrimitiveColors.green600,
              ),
              visualDensity: VisualDensity.compact,
            ),
        ],
      ),
    );
  }
}
