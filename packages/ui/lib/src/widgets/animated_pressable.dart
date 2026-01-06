import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:synapse_ui/src/theme/tokens/tokens.dart';

/// 世界最高水準 マイクロインタラクション対応 Pressable Widget
///
/// 2026年トレンド: 物理ベースのフィードバック、触覚的UI
///
/// 機能:
/// - スケールアニメーション（押下時に縮小）
/// - ハプティックフィードバック（オプション）
/// - reduce-motion対応
/// - アクセシビリティ対応（Semantics）
///
/// 使用例:
/// ```dart
/// AnimatedPressable(
///   onTap: () => print('Tapped!'),
///   child: Container(
///     padding: EdgeInsets.all(16),
///     child: Text('Press me'),
///   ),
/// )
/// ```
class AnimatedPressable extends StatefulWidget {
  /// Creates an animated pressable widget.
  const AnimatedPressable({
    required this.child,
    super.key,
    this.onTap,
    this.onLongPress,
    this.onDoubleTap,
    this.scale = 0.95,
    this.duration,
    this.curve,
    this.enableHaptic = true,
    this.enabled = true,
    this.semanticLabel,
    this.excludeSemantics = false,
  });

  /// The widget below this widget in the tree.
  final Widget child;

  /// Called when the user taps on the widget.
  final VoidCallback? onTap;

  /// Called when the user long presses on the widget.
  final VoidCallback? onLongPress;

  /// Called when the user double taps on the widget.
  final VoidCallback? onDoubleTap;

  /// The scale factor when pressed.
  /// Default: 0.95 (5% smaller)
  final double scale;

  /// The duration of the animation.
  /// Default: SynapseMotion.fast (150ms)
  final Duration? duration;

  /// The curve of the animation.
  /// Default: SynapseMotion.easeOut
  final Curve? curve;

  /// Whether to enable haptic feedback.
  /// Default: true
  final bool enableHaptic;

  /// Whether the widget is enabled.
  /// Default: true
  final bool enabled;

  /// Semantic label for accessibility.
  final String? semanticLabel;

  /// Whether to exclude child semantics.
  final bool excludeSemantics;

  @override
  State<AnimatedPressable> createState() => _AnimatedPressableState();
}

class _AnimatedPressableState extends State<AnimatedPressable>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration ?? SynapseDurations.quick,
    );

    _scaleAnimation =
        Tween<double>(
          begin: 1,
          end: widget.scale,
        ).animate(
          CurvedAnimation(
            parent: _controller,
            curve: widget.curve ?? SynapseCurves.enter,
          ),
        );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onPointerDown(PointerDownEvent event) {
    if (!widget.enabled) return;

    // Check for reduce motion preference
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    if (!reduceMotion) {
      _controller.forward();
    }
  }

  void _onPointerUp(PointerUpEvent event) {
    if (!widget.enabled) return;

    final reduceMotion = MediaQuery.of(context).disableAnimations;
    if (!reduceMotion) {
      _controller.reverse();
    }
  }

  void _onPointerCancel(PointerCancelEvent event) {
    if (!widget.enabled) return;
    _controller.reverse();
  }

  void _handleTap() {
    if (!widget.enabled) return;

    // Haptic feedback
    if (widget.enableHaptic) {
      HapticFeedback.lightImpact();
    }

    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    Widget child = Listener(
      onPointerDown: _onPointerDown,
      onPointerUp: _onPointerUp,
      onPointerCancel: _onPointerCancel,
      child: GestureDetector(
        onTap: widget.onTap != null ? _handleTap : null,
        onLongPress: widget.onLongPress,
        onDoubleTap: widget.onDoubleTap,
        behavior: HitTestBehavior.opaque,
        child: reduceMotion
            ? widget.child
            : AnimatedBuilder(
                animation: _scaleAnimation,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _scaleAnimation.value,
                    child: child,
                  );
                },
                child: widget.child,
              ),
      ),
    );

    // Wrap with Semantics for accessibility
    if (widget.semanticLabel != null || widget.onTap != null) {
      child = Semantics(
        button: widget.onTap != null,
        enabled: widget.enabled,
        label: widget.semanticLabel,
        excludeSemantics: widget.excludeSemantics,
        child: child,
      );
    }

    // Apply disabled opacity
    if (!widget.enabled) {
      child = Opacity(
        opacity: 0.5,
        child: child,
      );
    }

    return child;
  }
}
