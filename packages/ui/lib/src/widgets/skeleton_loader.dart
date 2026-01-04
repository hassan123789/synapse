import 'package:flutter/material.dart';

/// Shimmer効果を持つスケルトンローダー
/// ローディング中のプレースホルダーとして使用
///
/// 参考: web.dev のパフォーマンス ベストプラクティス
/// - 知覚的パフォーマンスの向上
/// - CLS（Cumulative Layout Shift）の防止
class SkeletonLoader extends StatefulWidget {
  const SkeletonLoader({
    required this.width,
    required this.height,
    super.key,
    this.borderRadius = 8.0,
  });

  /// スケルトンの幅
  final double width;

  /// スケルトンの高さ
  final double height;

  /// 角丸の半径
  final double borderRadius;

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
      duration: const Duration(milliseconds: 1500),
    )..repeat();
    _animation = Tween<double>(begin: -1, end: 2).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutSine),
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

    final baseColor = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.08);
    final shimmerColor = isDark
        ? Colors.white.withValues(alpha: 0.15)
        : Colors.black.withValues(alpha: 0.04);

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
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
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // タイトル行
              const Row(
                children: [
                  SkeletonLoader(width: 24, height: 24, borderRadius: 12),
                  SizedBox(width: 12),
                  Expanded(
                    child: SkeletonLoader(
                      width: double.infinity,
                      height: 20,
                      borderRadius: 4,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // コンテンツ行 1
              const SkeletonLoader(
                width: double.infinity,
                height: 16,
                borderRadius: 4,
              ),
              const SizedBox(height: 8),
              // コンテンツ行 2 (動的サイズのためconstにできない)
              SkeletonLoader(
                width: MediaQuery.of(context).size.width * 0.6,
                height: 16,
                borderRadius: 4,
              ),
              const SizedBox(height: 16),
              // タグ/日時行 - Flexibleで画面幅に対応
              Row(
                children: [
                  const Flexible(
                    child: SkeletonLoader(
                      width: 60,
                      height: 20,
                      borderRadius: 10,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Flexible(
                    child: SkeletonLoader(
                      width: 80,
                      height: 20,
                      borderRadius: 10,
                    ),
                  ),
                  const Spacer(),
                  const Flexible(
                    child: SkeletonLoader(
                      width: 60,
                      height: 14,
                      borderRadius: 4,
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
      padding: const EdgeInsets.all(16),
      itemCount: itemCount,
      itemBuilder: (context, index) => const Padding(
        padding: EdgeInsets.only(bottom: 12),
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
      padding: const EdgeInsets.all(16),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 1.2,
      ),
      itemCount: itemCount,
      itemBuilder: (context, index) => const MemoCardSkeleton(),
    );
  }
}
