import 'package:flutter/material.dart';

/// Synapse Design Tokens - Shadows (Elevation)
///
/// 世界基準: 控えめで意味のあるシャドウ
/// - Calm Design: 派手ではなく、微妙
/// - Depth: レイヤー感を表現
/// - Accessibility: High contrast mode では非表示
///
/// 参考: Material Design 3 Elevation, Linear, Notion

/// Shadow/Elevation levels
abstract final class SynapseShadows {
  /// No shadow
  static const List<BoxShadow> none = [];

  /// Level 1: Subtle (カード、リストアイテム)
  /// 1px y-offset, 2px blur
  static const List<BoxShadow> xs = [
    BoxShadow(
      color: Color(0x0A000000), // 4% black
      offset: Offset(0, 1),
      blurRadius: 2,
    ),
  ];

  /// Level 2: Small (ホバー状態、ポップアップメニュー)
  /// 2px y-offset, 4px blur
  static const List<BoxShadow> sm = [
    BoxShadow(
      color: Color(0x0D000000), // 5% black
      offset: Offset(0, 1),
      blurRadius: 3,
    ),
    BoxShadow(
      color: Color(0x0A000000), // 4% black
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: -1,
    ),
  ];

  /// Level 3: Medium (ドロップダウン、ツールチップ)
  /// 4px y-offset, 6px blur
  static const List<BoxShadow> md = [
    BoxShadow(
      color: Color(0x0F000000), // 6% black
      offset: Offset(0, 4),
      blurRadius: 6,
      spreadRadius: -1,
    ),
    BoxShadow(
      color: Color(0x0A000000), // 4% black
      offset: Offset(0, 2),
      blurRadius: 4,
      spreadRadius: -2,
    ),
  ];

  /// Level 4: Large (モーダル、ダイアログ)
  /// 8px y-offset, 10px blur
  static const List<BoxShadow> lg = [
    BoxShadow(
      color: Color(0x14000000), // 8% black
      offset: Offset(0, 10),
      blurRadius: 15,
      spreadRadius: -3,
    ),
    BoxShadow(
      color: Color(0x0A000000), // 4% black
      offset: Offset(0, 4),
      blurRadius: 6,
      spreadRadius: -4,
    ),
  ];

  /// Level 5: Extra Large (ピッカー、サイドシート)
  /// 16px y-offset, 20px blur
  static const List<BoxShadow> xl = [
    BoxShadow(
      color: Color(0x19000000), // 10% black
      offset: Offset(0, 20),
      blurRadius: 25,
      spreadRadius: -5,
    ),
    BoxShadow(
      color: Color(0x0A000000), // 4% black
      offset: Offset(0, 8),
      blurRadius: 10,
      spreadRadius: -6,
    ),
  ];

  /// Level 6: 2XL (ドローワー、フルスクリーンモーダル)
  static const List<BoxShadow> xxl = [
    BoxShadow(
      color: Color(0x1F000000), // 12% black
      offset: Offset(0, 25),
      blurRadius: 50,
      spreadRadius: -12,
    ),
  ];

  // ==========================================================================
  // Dark mode shadows (より控えめ)
  // ==========================================================================

  /// Dark mode - Small
  static const List<BoxShadow> darkSm = [
    BoxShadow(
      color: Color(0x33000000), // 20% black
      offset: Offset(0, 1),
      blurRadius: 3,
    ),
  ];

  /// Dark mode - Medium
  static const List<BoxShadow> darkMd = [
    BoxShadow(
      color: Color(0x4D000000), // 30% black
      offset: Offset(0, 4),
      blurRadius: 6,
      spreadRadius: -1,
    ),
  ];

  /// Dark mode - Large
  static const List<BoxShadow> darkLg = [
    BoxShadow(
      color: Color(0x66000000), // 40% black
      offset: Offset(0, 10),
      blurRadius: 15,
      spreadRadius: -3,
    ),
  ];

  // ==========================================================================
  // Component-specific shadows
  // ==========================================================================

  /// Card shadow (resting state)
  static const List<BoxShadow> card = xs;

  /// Card shadow (hover state)
  static const List<BoxShadow> cardHover = sm;

  /// Button shadow
  static const List<BoxShadow> button = sm;

  /// Dropdown/Menu shadow
  static const List<BoxShadow> dropdown = md;

  /// Modal/Dialog shadow
  static const List<BoxShadow> modal = lg;

  /// Bottom sheet shadow
  static const List<BoxShadow> sheet = xl;

  /// FAB shadow
  static const List<BoxShadow> fab = md;

  /// Navigation rail shadow
  static const List<BoxShadow> navRail = sm;

  // ==========================================================================
  // Inner shadows (for pressed states)
  // ==========================================================================

  /// Inset shadow for pressed buttons
  static const List<BoxShadow> inset = [
    BoxShadow(
      color: Color(0x0D000000),
      offset: Offset(0, 2),
      blurRadius: 4,
      // Note: Flutter doesn't support inset shadows directly
      // Use with a lighter background color for pressed effect
    ),
  ];

  // ==========================================================================
  // Glow effects (for focus states)
  // ==========================================================================

  /// Focus ring glow (primary color)
  static List<BoxShadow> focusRing(Color color) => [
    BoxShadow(
      color: color.withValues(alpha: 0.4),
      spreadRadius: 2,
    ),
    BoxShadow(
      color: color.withValues(alpha: 0.2),
      blurRadius: 8,
    ),
  ];

  /// Error glow (for invalid inputs)
  static List<BoxShadow> errorGlow(Color color) => [
    BoxShadow(
      color: color.withValues(alpha: 0.3),
      spreadRadius: 1,
    ),
    BoxShadow(
      color: color.withValues(alpha: 0.1),
      blurRadius: 6,
    ),
  ];
}
