import 'package:flutter/material.dart';

import 'package:synapse_ui/src/theme/tokens/tokens.dart';

/// Shimmer効果を持つスケルトンローダー
/// ローディング中のプレースホルダーとして使用
///
/// 世界基準:
/// - 知覚的パフォーマンスの向上
/// - CLS（Cumulative Layout Shift）の防止
/// - reduce-motion 対応
/// - Design Tokens 使用
///
/// 参考: LogRocket, web.dev のベストプラクティス
class SkeletonLoader extends StatefulWidget {
  const SkeletonLoader({
    required this.width,
    required this.height,
    super.key,
    this.borderRadius,
  });

  /// スケルトンの幅
  final double width;

  /// スケルトンの高さ
  final double height;

  /// 角丸の半径（デフォルト: SynapseBorderRadius.xs）
  final double? borderRadius;

  @override
  State<SkeletonLoader> createState() => _SkeletonLoaderState();
}

class _SkeletonLoaderState extends State<SkeletonLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: SynapseMotion.shimmer.duration,
    )..repeat();
    _animation = Tween<double>(begin: -1, end: 2).animate(
      CurvedAnimation(parent: _controller, curve: SynapseCurves.shimmer),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    final baseColor = isDark
        ? SynapsePrimitiveColors.white.withValues(alpha: 0.08)
        : SynapsePrimitiveColors.black.withValues(alpha: 0.08);
    final shimmerColor = isDark
        ? SynapsePrimitiveColors.white.withValues(alpha: 0.15)
        : SynapsePrimitiveColors.black.withValues(alpha: 0.04);

    final effectiveRadius = widget.borderRadius ?? SynapseRadius.xs;

    // reduce-motion: 静的な背景を表示
    if (reduceMotion) {
      return Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: baseColor,
          borderRadius: BorderRadius.circular(effectiveRadius),
        ),
      );
    }

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(effectiveRadius),
            gradient: LinearGradient(
              colors: [baseColor, shimmerColor, baseColor],
              stops: [
                (_animation.value - 0.3).clamp(0.0, 1.0),
                _animation.value.clamp(0.0, 1.0),
                (_animation.value + 0.3).clamp(0.0, 1.0),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// メモカード用のスケルトンプレースホルダー
/// 実際のMemoCardと同じレイアウトで表示
class MemoCardSkeleton extends StatelessWidget {
  const MemoCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(SynapseSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // タイトル行
              const Row(
                children: [
                  SkeletonLoader(
                    width: 24,
                    height: 24,
                    borderRadius: SynapseRadius.full,
                  ),
                  SizedBox(width: SynapseSpacing.sm),
                  Expanded(
                    child: SkeletonLoader(
                      width: double.infinity,
                      height: 20,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: SynapseSpacing.sm),
              // コンテンツ行 1
              const SkeletonLoader(
                width: double.infinity,
                height: 16,
              ),
              const SizedBox(height: SynapseSpacing.xs),
              // コンテンツ行 2 (動的サイズのためconstにできない)
              SkeletonLoader(
                width: MediaQuery.of(context).size.width * 0.6,
                height: 16,
              ),
              const SizedBox(height: SynapseSpacing.md),
              // タグ/日時行 - Flexibleで画面幅に対応
              const Row(
                children: [
                  Flexible(
                    child: SkeletonLoader(
                      width: 60,
                      height: 20,
                      borderRadius: SynapseRadius.full,
                    ),
                  ),
                  SizedBox(width: SynapseSpacing.xs),
                  Flexible(
                    child: SkeletonLoader(
                      width: 80,
                      height: 20,
                      borderRadius: SynapseRadius.full,
                    ),
                  ),
                  Spacer(),
                  Flexible(
                    child: SkeletonLoader(
                      width: 60,
                      height: 14,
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

/// リスト用スケルトン - 複数のカードを表示
class MemoListSkeleton extends StatelessWidget {
  const MemoListSkeleton({
    super.key,
    this.itemCount = 5,
  });

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(SynapseSpacing.md),
      itemCount: itemCount,
      itemBuilder: (context, index) => const Padding(
        padding: EdgeInsets.only(bottom: SynapseSpacing.sm),
        child: MemoCardSkeleton(),
      ),
    );
  }
}

/// グリッド用スケルトン - デスクトップ向け
class MemoGridSkeleton extends StatelessWidget {
  const MemoGridSkeleton({
    super.key,
    this.crossAxisCount = 3,
    this.itemCount = 9,
  });

  final int crossAxisCount;
  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(SynapseSpacing.md),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        mainAxisSpacing: SynapseSpacing.md,
        crossAxisSpacing: SynapseSpacing.md,
        childAspectRatio: 1.2,
      ),
      itemCount: itemCount,
      itemBuilder: (context, index) => const MemoCardSkeleton(),
    );
  }
}
