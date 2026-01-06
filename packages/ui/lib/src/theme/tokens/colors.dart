import 'package:flutter/material.dart';

/// Synapse Design Tokens - Colors
///
/// 世界基準: 3層カラートークン構造
/// - Layer 1: Primitive (基礎色)
/// - Layer 2: Semantic (意味色)
/// - Layer 3: Component (コンポーネント色)
///
/// 参考: Medium Design Tokens Guide, Material Design 3

// =============================================================================
// Layer 1: Primitive Tokens (基礎色)
// =============================================================================

/// Tailwind CSS inspired gray scale
abstract final class SynapsePrimitiveColors {
  // Gray Scale (Slate)
  static const Color gray50 = Color(0xFFF8FAFC);
  static const Color gray100 = Color(0xFFF1F5F9);
  static const Color gray200 = Color(0xFFE2E8F0);
  static const Color gray300 = Color(0xFFCBD5E1);
  static const Color gray400 = Color(0xFF94A3B8);
  static const Color gray500 = Color(0xFF64748B);
  static const Color gray600 = Color(0xFF475569);
  static const Color gray700 = Color(0xFF334155);
  static const Color gray800 = Color(0xFF1E293B);
  static const Color gray900 = Color(0xFF0F172A);
  static const Color gray950 = Color(0xFF020617);

  // Brand Colors (Indigo)
  static const Color indigo50 = Color(0xFFEEF2FF);
  static const Color indigo100 = Color(0xFFE0E7FF);
  static const Color indigo200 = Color(0xFFC7D2FE);
  static const Color indigo300 = Color(0xFFA5B4FC);
  static const Color indigo400 = Color(0xFF818CF8);
  static const Color indigo500 = Color(0xFF6366F1);
  static const Color indigo600 = Color(0xFF4F46E5);
  static const Color indigo700 = Color(0xFF4338CA);
  static const Color indigo800 = Color(0xFF3730A3);
  static const Color indigo900 = Color(0xFF312E81);

  // Violet (Secondary)
  static const Color violet50 = Color(0xFFF5F3FF);
  static const Color violet100 = Color(0xFFEDE9FE);
  static const Color violet200 = Color(0xFFDDD6FE);
  static const Color violet300 = Color(0xFFC4B5FD);
  static const Color violet400 = Color(0xFFA78BFA);
  static const Color violet500 = Color(0xFF8B5CF6);
  static const Color violet600 = Color(0xFF7C3AED);
  static const Color violet700 = Color(0xFF6D28D9);
  static const Color violet800 = Color(0xFF5B21B6);
  static const Color violet900 = Color(0xFF4C1D95);

  // Teal (Accent) - 世界基準: 集中促進、Notion/Slack風
  // Cyan より暖かみがあり、長時間使用に適した色
  static const Color teal50 = Color(0xFFF0FDFA);
  static const Color teal100 = Color(0xFFCCFBF1);
  static const Color teal200 = Color(0xFF99F6E4);
  static const Color teal300 = Color(0xFF5EEAD4);
  static const Color teal400 = Color(0xFF2DD4BF);
  static const Color teal500 = Color(0xFF14B8A6);
  static const Color teal600 = Color(0xFF0D9488);
  static const Color teal700 = Color(0xFF0F766E);
  static const Color teal800 = Color(0xFF115E59);
  static const Color teal900 = Color(0xFF134E4A);

  // Cyan (補助アクセント)
  static const Color cyan50 = Color(0xFFECFEFF);
  static const Color cyan100 = Color(0xFFCFFAFE);
  static const Color cyan200 = Color(0xFFA5F3FC);
  static const Color cyan300 = Color(0xFF67E8F9);
  static const Color cyan400 = Color(0xFF22D3EE);
  static const Color cyan500 = Color(0xFF06B6D4);
  static const Color cyan600 = Color(0xFF0891B2);
  static const Color cyan700 = Color(0xFF0E7490);
  static const Color cyan800 = Color(0xFF155E75);
  static const Color cyan900 = Color(0xFF164E63);

  // Semantic Colors
  static const Color green50 = Color(0xFFF0FDF4);
  static const Color green100 = Color(0xFFDCFCE7);
  static const Color green500 = Color(0xFF22C55E);
  static const Color green600 = Color(0xFF16A34A);
  static const Color green700 = Color(0xFF15803D);

  static const Color red50 = Color(0xFFFEF2F2);
  static const Color red100 = Color(0xFFFEE2E2);
  static const Color red500 = Color(0xFFEF4444);
  static const Color red600 = Color(0xFFDC2626);
  static const Color red700 = Color(0xFFB91C1C);

  static const Color amber50 = Color(0xFFFFFBEB);
  static const Color amber100 = Color(0xFFFEF3C7);
  static const Color amber500 = Color(0xFFF59E0B);
  static const Color amber600 = Color(0xFFD97706);
  static const Color amber700 = Color(0xFFB45309);

  static const Color blue50 = Color(0xFFEFF6FF);
  static const Color blue100 = Color(0xFFDBEAFE);
  static const Color blue500 = Color(0xFF3B82F6);
  static const Color blue600 = Color(0xFF2563EB);
  static const Color blue700 = Color(0xFF1D4ED8);

  // Pure colors
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color transparent = Color(0x00000000);
}

// =============================================================================
// Layer 2: Semantic Tokens (意味色)
// =============================================================================

/// Light theme semantic colors
abstract final class SynapseLightColors {
  // Backgrounds
  static const Color background = SynapsePrimitiveColors.gray50;
  static const Color backgroundSecondary = SynapsePrimitiveColors.white;
  static const Color backgroundTertiary = SynapsePrimitiveColors.gray100;
  static const Color backgroundElevated = SynapsePrimitiveColors.white;

  // Surfaces
  static const Color surface = SynapsePrimitiveColors.white;
  static const Color surfaceSecondary = SynapsePrimitiveColors.gray50;
  static const Color surfaceTertiary = SynapsePrimitiveColors.gray100;
  static const Color surfaceHover = SynapsePrimitiveColors.gray100;
  static const Color surfacePressed = SynapsePrimitiveColors.gray200;

  // Text - WCAG AA compliant (4.5:1 ratio on white)
  static const Color textPrimary = SynapsePrimitiveColors.gray900;
  static const Color textSecondary = SynapsePrimitiveColors.gray600;
  static const Color textTertiary = SynapsePrimitiveColors.gray500;
  static const Color textDisabled = SynapsePrimitiveColors.gray400;
  static const Color textInverse = SynapsePrimitiveColors.white;

  // Brand
  static const Color primary = SynapsePrimitiveColors.indigo500;
  static const Color primaryHover = SynapsePrimitiveColors.indigo600;
  static const Color primaryPressed = SynapsePrimitiveColors.indigo700;
  static const Color primarySubtle = SynapsePrimitiveColors.indigo50;

  static const Color secondary = SynapsePrimitiveColors.violet500;
  static const Color secondaryHover = SynapsePrimitiveColors.violet600;
  static const Color secondaryPressed = SynapsePrimitiveColors.violet700;
  static const Color secondarySubtle = SynapsePrimitiveColors.violet50;

  static const Color accent = SynapsePrimitiveColors.teal500;
  static const Color accentHover = SynapsePrimitiveColors.teal600;
  static const Color accentPressed = SynapsePrimitiveColors.teal700;
  static const Color accentSubtle = SynapsePrimitiveColors.teal50;

  // Semantic
  static const Color success = SynapsePrimitiveColors.green600;
  static const Color successSubtle = SynapsePrimitiveColors.green50;
  static const Color error = SynapsePrimitiveColors.red600;
  static const Color errorSubtle = SynapsePrimitiveColors.red50;
  static const Color warning = SynapsePrimitiveColors.amber600;
  static const Color warningSubtle = SynapsePrimitiveColors.amber50;
  static const Color info = SynapsePrimitiveColors.blue600;
  static const Color infoSubtle = SynapsePrimitiveColors.blue50;

  // Border
  static const Color border = SynapsePrimitiveColors.gray200;
  static const Color borderSecondary = SynapsePrimitiveColors.gray300;
  static const Color borderFocus = SynapsePrimitiveColors.indigo500;

  // Divider
  static const Color divider = SynapsePrimitiveColors.gray200;

  // Overlay
  static const Color overlay = Color(0x33000000); // 20% black

  // Memo colors (pastel backgrounds)
  static const Color memoRed = SynapsePrimitiveColors.red100;
  static const Color memoOrange = Color(0xFFFFEDD5);
  static const Color memoYellow = Color(0xFFFEF9C3);
  static const Color memoGreen = SynapsePrimitiveColors.green100;
  static const Color memoBlue = SynapsePrimitiveColors.blue100;
  static const Color memoPurple = Color(0xFFF3E8FF);
}

/// Dark theme semantic colors
abstract final class SynapseDarkColors {
  // Backgrounds
  static const Color background = SynapsePrimitiveColors.gray950;
  static const Color backgroundSecondary = SynapsePrimitiveColors.gray900;
  static const Color backgroundTertiary = SynapsePrimitiveColors.gray800;
  static const Color backgroundElevated = SynapsePrimitiveColors.gray800;

  // Surfaces
  static const Color surface = SynapsePrimitiveColors.gray900;
  static const Color surfaceSecondary = SynapsePrimitiveColors.gray800;
  static const Color surfaceTertiary = SynapsePrimitiveColors.gray700;
  static const Color surfaceHover = SynapsePrimitiveColors.gray700;
  static const Color surfacePressed = SynapsePrimitiveColors.gray600;

  // Text - WCAG AA compliant (4.5:1 ratio on dark)
  static const Color textPrimary = SynapsePrimitiveColors.gray50;
  static const Color textSecondary = SynapsePrimitiveColors.gray300;
  static const Color textTertiary = SynapsePrimitiveColors.gray400;
  static const Color textDisabled = SynapsePrimitiveColors.gray500;
  static const Color textInverse = SynapsePrimitiveColors.gray900;

  // Brand
  static const Color primary = SynapsePrimitiveColors.indigo400;
  static const Color primaryHover = SynapsePrimitiveColors.indigo300;
  static const Color primaryPressed = SynapsePrimitiveColors.indigo500;
  static const Color primarySubtle = Color(0xFF1E1B4B); // indigo-950

  static const Color secondary = SynapsePrimitiveColors.violet400;
  static const Color secondaryHover = SynapsePrimitiveColors.violet300;
  static const Color secondaryPressed = SynapsePrimitiveColors.violet500;
  static const Color secondarySubtle = Color(0xFF2E1065); // violet-950

  static const Color accent = SynapsePrimitiveColors.teal400;
  static const Color accentHover = SynapsePrimitiveColors.teal300;
  static const Color accentPressed = SynapsePrimitiveColors.teal500;
  static const Color accentSubtle = Color(0xFF042F2E); // teal-950

  // Semantic
  static const Color success = SynapsePrimitiveColors.green500;
  static const Color successSubtle = Color(0xFF052E16); // green-950
  static const Color error = SynapsePrimitiveColors.red500;
  static const Color errorSubtle = Color(0xFF450A0A); // red-950
  static const Color warning = SynapsePrimitiveColors.amber500;
  static const Color warningSubtle = Color(0xFF451A03); // amber-950
  static const Color info = SynapsePrimitiveColors.blue500;
  static const Color infoSubtle = Color(0xFF172554); // blue-950

  // Border
  static const Color border = SynapsePrimitiveColors.gray700;
  static const Color borderSecondary = SynapsePrimitiveColors.gray600;
  static const Color borderFocus = SynapsePrimitiveColors.indigo400;

  // Divider
  static const Color divider = SynapsePrimitiveColors.gray700;

  // Overlay
  static const Color overlay = Color(0x80000000); // 50% black

  // Memo colors (dark versions)
  static const Color memoRed = Color(0xFF450A0A);
  static const Color memoOrange = Color(0xFF431407);
  static const Color memoYellow = Color(0xFF422006);
  static const Color memoGreen = Color(0xFF052E16);
  static const Color memoBlue = Color(0xFF172554);
  static const Color memoPurple = Color(0xFF2E1065);
}

/// High contrast theme colors (WCAG AAA - 7:1 ratio)
abstract final class SynapseHighContrastColors {
  static const Color background = SynapsePrimitiveColors.black;
  static const Color surface = SynapsePrimitiveColors.black;
  static const Color textPrimary = SynapsePrimitiveColors.white;
  static const Color textSecondary = Color(0xFFE0E0E0);
  static const Color primary = Color(0xFFFFFF00); // Yellow for maximum contrast
  static const Color secondary = Color(0xFF00FFFF); // Cyan
  static const Color accent = Color(0xFF00FF00); // Green
  static const Color error = Color(0xFFFF0000);
  static const Color success = Color(0xFF00FF00);
  static const Color warning = Color(0xFFFFFF00);
  static const Color border = SynapsePrimitiveColors.white;
  static const Color divider = SynapsePrimitiveColors.white;
  static const Color overlay = Color(0xCC000000);
}

// =============================================================================
// Layer 3: Component Tokens (コンポーネント色)
// =============================================================================

/// Component-level color tokens resolved at runtime
enum SynapseColorTokens {
  /// Light theme tokens
  light._(
    background: SynapseLightColors.background,
    backgroundSecondary: SynapseLightColors.backgroundSecondary,
    backgroundTertiary: SynapseLightColors.backgroundTertiary,
    backgroundElevated: SynapseLightColors.backgroundElevated,
    surface: SynapseLightColors.surface,
    surfaceSecondary: SynapseLightColors.surfaceSecondary,
    surfaceTertiary: SynapseLightColors.surfaceTertiary,
    surfaceHover: SynapseLightColors.surfaceHover,
    surfacePressed: SynapseLightColors.surfacePressed,
    textPrimary: SynapseLightColors.textPrimary,
    textSecondary: SynapseLightColors.textSecondary,
    textTertiary: SynapseLightColors.textTertiary,
    textDisabled: SynapseLightColors.textDisabled,
    textInverse: SynapseLightColors.textInverse,
    primary: SynapseLightColors.primary,
    primaryHover: SynapseLightColors.primaryHover,
    primaryPressed: SynapseLightColors.primaryPressed,
    primarySubtle: SynapseLightColors.primarySubtle,
    secondary: SynapseLightColors.secondary,
    secondaryHover: SynapseLightColors.secondaryHover,
    secondaryPressed: SynapseLightColors.secondaryPressed,
    secondarySubtle: SynapseLightColors.secondarySubtle,
    accent: SynapseLightColors.accent,
    accentHover: SynapseLightColors.accentHover,
    accentPressed: SynapseLightColors.accentPressed,
    accentSubtle: SynapseLightColors.accentSubtle,
    success: SynapseLightColors.success,
    successSubtle: SynapseLightColors.successSubtle,
    error: SynapseLightColors.error,
    errorSubtle: SynapseLightColors.errorSubtle,
    warning: SynapseLightColors.warning,
    warningSubtle: SynapseLightColors.warningSubtle,
    info: SynapseLightColors.info,
    infoSubtle: SynapseLightColors.infoSubtle,
    border: SynapseLightColors.border,
    borderSecondary: SynapseLightColors.borderSecondary,
    borderFocus: SynapseLightColors.borderFocus,
    divider: SynapseLightColors.divider,
    overlay: SynapseLightColors.overlay,
    memoRed: SynapseLightColors.memoRed,
    memoOrange: SynapseLightColors.memoOrange,
    memoYellow: SynapseLightColors.memoYellow,
    memoGreen: SynapseLightColors.memoGreen,
    memoBlue: SynapseLightColors.memoBlue,
    memoPurple: SynapseLightColors.memoPurple,
  ),

  /// Dark theme tokens
  dark._(
    background: SynapseDarkColors.background,
    backgroundSecondary: SynapseDarkColors.backgroundSecondary,
    backgroundTertiary: SynapseDarkColors.backgroundTertiary,
    backgroundElevated: SynapseDarkColors.backgroundElevated,
    surface: SynapseDarkColors.surface,
    surfaceSecondary: SynapseDarkColors.surfaceSecondary,
    surfaceTertiary: SynapseDarkColors.surfaceTertiary,
    surfaceHover: SynapseDarkColors.surfaceHover,
    surfacePressed: SynapseDarkColors.surfacePressed,
    textPrimary: SynapseDarkColors.textPrimary,
    textSecondary: SynapseDarkColors.textSecondary,
    textTertiary: SynapseDarkColors.textTertiary,
    textDisabled: SynapseDarkColors.textDisabled,
    textInverse: SynapseDarkColors.textInverse,
    primary: SynapseDarkColors.primary,
    primaryHover: SynapseDarkColors.primaryHover,
    primaryPressed: SynapseDarkColors.primaryPressed,
    primarySubtle: SynapseDarkColors.primarySubtle,
    secondary: SynapseDarkColors.secondary,
    secondaryHover: SynapseDarkColors.secondaryHover,
    secondaryPressed: SynapseDarkColors.secondaryPressed,
    secondarySubtle: SynapseDarkColors.secondarySubtle,
    accent: SynapseDarkColors.accent,
    accentHover: SynapseDarkColors.accentHover,
    accentPressed: SynapseDarkColors.accentPressed,
    accentSubtle: SynapseDarkColors.accentSubtle,
    success: SynapseDarkColors.success,
    successSubtle: SynapseDarkColors.successSubtle,
    error: SynapseDarkColors.error,
    errorSubtle: SynapseDarkColors.errorSubtle,
    warning: SynapseDarkColors.warning,
    warningSubtle: SynapseDarkColors.warningSubtle,
    info: SynapseDarkColors.info,
    infoSubtle: SynapseDarkColors.infoSubtle,
    border: SynapseDarkColors.border,
    borderSecondary: SynapseDarkColors.borderSecondary,
    borderFocus: SynapseDarkColors.borderFocus,
    divider: SynapseDarkColors.divider,
    overlay: SynapseDarkColors.overlay,
    memoRed: SynapseDarkColors.memoRed,
    memoOrange: SynapseDarkColors.memoOrange,
    memoYellow: SynapseDarkColors.memoYellow,
    memoGreen: SynapseDarkColors.memoGreen,
    memoBlue: SynapseDarkColors.memoBlue,
    memoPurple: SynapseDarkColors.memoPurple,
  )
  ;

  const SynapseColorTokens._({
    required this.background,
    required this.backgroundSecondary,
    required this.backgroundTertiary,
    required this.backgroundElevated,
    required this.surface,
    required this.surfaceSecondary,
    required this.surfaceTertiary,
    required this.surfaceHover,
    required this.surfacePressed,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.textDisabled,
    required this.textInverse,
    required this.primary,
    required this.primaryHover,
    required this.primaryPressed,
    required this.primarySubtle,
    required this.secondary,
    required this.secondaryHover,
    required this.secondaryPressed,
    required this.secondarySubtle,
    required this.accent,
    required this.accentHover,
    required this.accentPressed,
    required this.accentSubtle,
    required this.success,
    required this.successSubtle,
    required this.error,
    required this.errorSubtle,
    required this.warning,
    required this.warningSubtle,
    required this.info,
    required this.infoSubtle,
    required this.border,
    required this.borderSecondary,
    required this.borderFocus,
    required this.divider,
    required this.overlay,
    required this.memoRed,
    required this.memoOrange,
    required this.memoYellow,
    required this.memoGreen,
    required this.memoBlue,
    required this.memoPurple,
  });

  final Color background;
  final Color backgroundSecondary;
  final Color backgroundTertiary;
  final Color backgroundElevated;
  final Color surface;
  final Color surfaceSecondary;
  final Color surfaceTertiary;
  final Color surfaceHover;
  final Color surfacePressed;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color textDisabled;
  final Color textInverse;
  final Color primary;
  final Color primaryHover;
  final Color primaryPressed;
  final Color primarySubtle;
  final Color secondary;
  final Color secondaryHover;
  final Color secondaryPressed;
  final Color secondarySubtle;
  final Color accent;
  final Color accentHover;
  final Color accentPressed;
  final Color accentSubtle;
  final Color success;
  final Color successSubtle;
  final Color error;
  final Color errorSubtle;
  final Color warning;
  final Color warningSubtle;
  final Color info;
  final Color infoSubtle;
  final Color border;
  final Color borderSecondary;
  final Color borderFocus;
  final Color divider;
  final Color overlay;
  final Color memoRed;
  final Color memoOrange;
  final Color memoYellow;
  final Color memoGreen;
  final Color memoBlue;
  final Color memoPurple;
}
