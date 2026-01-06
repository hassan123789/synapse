import 'dart:ui';

import 'package:flutter/material.dart';

import 'package:synapse_ui/src/theme/tokens/tokens.dart';

/// 世界最高水準 Glassmorphism コンテナ
///
/// 2025-2026年トレンド: Apple iOS 26, Windows 11 Fluent Design
///
/// 使用例:
/// ```dart
/// GlassContainer(
///   child: Text('Hello World'),
/// )
/// ```
///
/// ベストプラクティス:
/// - 控えめに使用（モーダル、オーバーレイ、ヒーローセクション）
/// - パフォーマンス考慮（backdrop-filter は重い処理）
/// - アクセシビリティ: テキストコントラスト確保
class GlassContainer extends StatelessWidget {
  /// Creates a glass container with frosted glass effect.
  const GlassContainer({
    required this.child,
    super.key,
    this.width,
    this.height,
    this.padding,
    this.margin,
    this.borderRadius,
    this.blurSigma = 18,
    this.opacity = 0.15,
    this.borderOpacity = 0.2,
    this.borderWidth = 1.0,
    this.enabled = true,
  });

  /// The widget below this widget in the tree.
  final Widget child;

  /// The width of the container.
  final double? width;

  /// The height of the container.
  final double? height;

  /// The padding inside the container.
  final EdgeInsetsGeometry? padding;

  /// The margin outside the container.
  final EdgeInsetsGeometry? margin;

  /// The border radius of the container.
  final BorderRadiusGeometry? borderRadius;

  /// The blur sigma for the backdrop filter.
  /// Default: 18 (Apple style)
  final double blurSigma;

  /// The opacity of the glass background.
  /// Default: 0.15 (15% opacity)
  final double opacity;

  /// The opacity of the border.
  /// Default: 0.2 (20% opacity)
  final double borderOpacity;

  /// The width of the border.
  /// Default: 1.0
  final double borderWidth;

  /// Whether the glass effect is enabled.
  /// Set to false on low-end devices for performance.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final effectiveRadius = borderRadius ?? SynapseBorderRadius.card;

    // Glass color based on theme
    final glassColor = isDark
        ? SynapsePrimitiveColors.white.withValues(alpha: opacity)
        : SynapsePrimitiveColors.white.withValues(alpha: opacity);

    final borderColor = isDark
        ? SynapsePrimitiveColors.white.withValues(alpha: borderOpacity)
        : SynapsePrimitiveColors.gray300.withValues(alpha: borderOpacity);

    // Performance optimization: disable blur on request
    if (!enabled) {
      return Container(
        width: width,
        height: height,
        margin: margin,
        padding: padding,
        decoration: BoxDecoration(
          color: glassColor,
          borderRadius: effectiveRadius,
          border: Border.all(
            color: borderColor,
            width: borderWidth,
          ),
        ),
        child: child,
      );
    }

    return Container(
      margin: margin,
      child: ClipRRect(
        borderRadius: effectiveRadius.resolve(Directionality.maybeOf(context)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: Container(
            width: width,
            height: height,
            padding: padding,
            decoration: BoxDecoration(
              color: glassColor,
              borderRadius: effectiveRadius,
              border: Border.all(
                color: borderColor,
                width: borderWidth,
              ),
              // Subtle shadow for depth
              boxShadow: [
                BoxShadow(
                  color: SynapsePrimitiveColors.black.withValues(alpha: 0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
