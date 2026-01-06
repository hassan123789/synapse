import 'package:flutter/material.dart';

/// Synapse Design Tokens - Motion
///
/// 世界基準: Micro-Interactions
/// - Duration: 200-500ms
/// - Purpose: 装飾ではなく、意味のある動き
/// - Easing: 線形ではなく、加速・減速のあるカーブ
/// - Accessibility: reduce-motion 設定を尊重
///
/// 参考: Material Motion, Apple HIG, PrimoTech

/// Animation durations
///
/// Nielsen Norman Group:
/// - Instant: < 100ms
/// - Flow: < 1000ms
abstract final class SynapseDurations {
  /// 0ms - Instant (reduce-motion mode)
  static const Duration instant = Duration.zero;

  /// 50ms - Micro feedback (ripple start)
  static const Duration micro = Duration(milliseconds: 50);

  /// 100ms - Fast (button press, toggle)
  static const Duration fast = Duration(milliseconds: 100);

  /// 150ms - Quick (hover effects)
  static const Duration quick = Duration(milliseconds: 150);

  /// 200ms - Normal (most UI transitions)
  static const Duration normal = Duration(milliseconds: 200);

  /// 250ms - Standard (card expand)
  static const Duration standard = Duration(milliseconds: 250);

  /// 300ms - Medium (page transitions)
  static const Duration medium = Duration(milliseconds: 300);

  /// 400ms - Slow (complex animations)
  static const Duration slow = Duration(milliseconds: 400);

  /// 500ms - Slower (modal open/close)
  static const Duration slower = Duration(milliseconds: 500);

  /// 700ms - Emphasis (onboarding animations)
  static const Duration emphasis = Duration(milliseconds: 700);

  /// 1000ms - Dramatic (loading completion)
  static const Duration dramatic = Duration(milliseconds: 1000);
}

/// Animation curves (easing functions)
///
/// Material Design 3:
/// - Emphasized: 開始と終了に強調
/// - Standard: 一般的なトランジション
/// - Decelerated: 画面に入る要素
/// - Accelerated: 画面から出る要素
abstract final class SynapseCurves {
  // ==========================================================================
  // Standard curves
  // ==========================================================================

  /// Default ease - most common
  static const Curve standard = Curves.easeInOut;

  /// Ease out - entering elements (decelerate)
  static const Curve enter = Curves.easeOut;

  /// Ease in - exiting elements (accelerate)
  static const Curve exit = Curves.easeIn;

  /// Ease in out - symmetric
  static const Curve symmetric = Curves.easeInOut;

  // ==========================================================================
  // Material Design 3 Emphasized curves
  // ==========================================================================

  /// Emphasized - large/complex transitions
  static const Curve emphasized = Curves.easeInOutCubicEmphasized;

  /// Emphasized decelerate - entering emphasis
  static const Curve emphasizedDecelerate = Cubic(0.05, 0.7, 0.1, 1);

  /// Emphasized accelerate - exiting emphasis
  static const Curve emphasizedAccelerate = Cubic(0.3, 0, 0.8, 0.15);

  // ==========================================================================
  // Spring curves (physics-based)
  // ==========================================================================

  /// Spring - bouncy feel
  static const Curve spring = Curves.elasticOut;

  /// Bounce - playful
  static const Curve bounce = Curves.bounceOut;

  /// Overshoot - slight overshoot then settle
  static const Curve overshoot = Curves.easeOutBack;

  // ==========================================================================
  // Linear (use sparingly)
  // ==========================================================================

  /// Linear - progress indicators, continuous animations
  static const Curve linear = Curves.linear;

  // ==========================================================================
  // Component-specific curves
  // ==========================================================================

  /// Button press/release
  static const Curve button = standard;

  /// Card hover lift
  static const Curve cardHover = enter;

  /// Modal open
  static const Curve modalOpen = emphasized;

  /// Modal close
  static const Curve modalClose = exit;

  /// Page transition forward
  static const Curve pageForward = emphasized;

  /// Page transition back
  static const Curve pageBack = emphasized;

  /// List item stagger
  static const Curve listItem = enter;

  /// FAB expand
  static const Curve fabExpand = spring;

  /// Drawer slide
  static const Curve drawer = emphasized;

  /// Snackbar slide
  static const Curve snackbar = enter;

  /// Shimmer/Skeleton
  static const Curve shimmer = linear;
}

/// Motion presets for common animations
class SynapseMotion {
  const SynapseMotion._();

  /// Check if reduce motion is preferred
  static bool shouldReduceMotion(BuildContext context) {
    return MediaQuery.of(context).disableAnimations;
  }

  /// Get duration respecting reduce-motion
  static Duration getDuration(BuildContext context, Duration duration) {
    return shouldReduceMotion(context) ? SynapseDurations.instant : duration;
  }

  /// Get curve respecting reduce-motion
  static Curve getCurve(BuildContext context, Curve curve) {
    return shouldReduceMotion(context) ? SynapseCurves.linear : curve;
  }

  // ==========================================================================
  // Animation presets
  // ==========================================================================

  /// Fade in animation
  static const fadeIn = _MotionPreset(
    duration: SynapseDurations.normal,
    curve: SynapseCurves.enter,
  );

  /// Fade out animation
  static const fadeOut = _MotionPreset(
    duration: SynapseDurations.quick,
    curve: SynapseCurves.exit,
  );

  /// Scale up animation (e.g., button press)
  static const scaleUp = _MotionPreset(
    duration: SynapseDurations.fast,
    curve: SynapseCurves.button,
  );

  /// Scale down animation
  static const scaleDown = _MotionPreset(
    duration: SynapseDurations.fast,
    curve: SynapseCurves.button,
  );

  /// Slide in from bottom
  static const slideInUp = _MotionPreset(
    duration: SynapseDurations.medium,
    curve: SynapseCurves.emphasized,
  );

  /// Slide in from right
  static const slideInRight = _MotionPreset(
    duration: SynapseDurations.medium,
    curve: SynapseCurves.emphasized,
  );

  /// Card hover lift
  static const cardHover = _MotionPreset(
    duration: SynapseDurations.quick,
    curve: SynapseCurves.cardHover,
  );

  /// Modal open
  static const modalOpen = _MotionPreset(
    duration: SynapseDurations.medium,
    curve: SynapseCurves.modalOpen,
  );

  /// Modal close
  static const modalClose = _MotionPreset(
    duration: SynapseDurations.normal,
    curve: SynapseCurves.modalClose,
  );

  /// Page transition
  static const pageTransition = _MotionPreset(
    duration: SynapseDurations.medium,
    curve: SynapseCurves.pageForward,
  );

  /// Staggered list item
  static const listItemStagger = _MotionPreset(
    duration: SynapseDurations.normal,
    curve: SynapseCurves.listItem,
  );

  /// Shimmer animation
  static const shimmer = _MotionPreset(
    duration: Duration(milliseconds: 1500),
    curve: SynapseCurves.shimmer,
  );
}

/// Motion preset holding duration and curve
class _MotionPreset {
  const _MotionPreset({
    required this.duration,
    required this.curve,
  });

  final Duration duration;
  final Curve curve;
}

/// Page transition builders
class SynapsePageTransitions {
  const SynapsePageTransitions._();

  /// Fade transition
  static Widget fadeTransition(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return FadeTransition(
      opacity: CurvedAnimation(
        parent: animation,
        curve: SynapseCurves.enter,
      ),
      child: child,
    );
  }

  /// Slide up transition
  static Widget slideUpTransition(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final tween = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    );
    return SlideTransition(
      position: tween.animate(
        CurvedAnimation(
          parent: animation,
          curve: SynapseCurves.emphasized,
        ),
      ),
      child: FadeTransition(
        opacity: animation,
        child: child,
      ),
    );
  }

  /// Shared axis horizontal transition
  static Widget sharedAxisHorizontal(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final slideIn =
        Tween<Offset>(
          begin: const Offset(0.3, 0),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(parent: animation, curve: SynapseCurves.emphasized),
        );

    final slideOut =
        Tween<Offset>(
          begin: Offset.zero,
          end: const Offset(-0.3, 0),
        ).animate(
          CurvedAnimation(
            parent: secondaryAnimation,
            curve: SynapseCurves.emphasized,
          ),
        );

    return SlideTransition(
      position: slideIn,
      child: SlideTransition(
        position: slideOut,
        child: FadeTransition(
          opacity: animation,
          child: child,
        ),
      ),
    );
  }
}
