import 'package:flutter/material.dart';

import 'package:synapse_ui/src/theme/tokens/tokens.dart';

/// Synapse app theme configuration
///
/// 世界最高水準対応:
/// - Dieter Rams 10原則: "Good design is as little design as possible"
/// - Apple HIG 4原則: Clarity, Consistency, Deference, Depth
/// - Material Design 3: Expressive, Personal, Dynamic
/// - WCAG 2.2: AA 4.5:1 / AAA 7:1 コントラスト
/// - Inter フォント: Figma公式採用、デジタル画面最適化
/// - Design Tokens: 3層構造 (Primitive → Semantic → Component)
/// - Motion System: 200-500ms、reduce-motion対応
class SynapseTheme {
  const SynapseTheme._();

  // Design Tokens (後方互換性のためのエイリアス)
  static const Color primaryColor = SynapsePrimitiveColors.indigo500;
  static const Color secondaryColor = SynapsePrimitiveColors.violet500;
  static const Color accentColor = SynapsePrimitiveColors.teal500;

  // Memo colors - WCAG AA準拠
  static const Color memoRed = SynapseLightColors.memoRed;
  static const Color memoOrange = SynapseLightColors.memoOrange;
  static const Color memoYellow = SynapseLightColors.memoYellow;
  static const Color memoGreen = SynapseLightColors.memoGreen;
  static const Color memoBlue = SynapseLightColors.memoBlue;
  static const Color memoPurple = SynapseLightColors.memoPurple;

  // Backgrounds
  static const Color lightBackground = SynapseLightColors.background;
  static const Color darkBackground = SynapseDarkColors.background;
  static const Color cardLight = SynapseLightColors.surface;
  static const Color cardDark = SynapseDarkColors.surface;

  /// 最小タッチターゲットサイズ (Apple HIG: 44pt, Material: 48dp)
  static const double minTouchTargetSize = 48;

  /// Light theme
  static ThemeData light() {
    const colorTokens = SynapseColorTokens.light;
    final textTheme = SynapseTypography.textTheme;

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        surface: colorTokens.surface,
        onSurface: colorTokens.textPrimary,
        primary: colorTokens.primary,
        onPrimary: colorTokens.textInverse,
        secondary: colorTokens.secondary,
        error: colorTokens.error,
      ),
      scaffoldBackgroundColor: colorTokens.background,
      textTheme: textTheme.apply(
        bodyColor: colorTokens.textPrimary,
        displayColor: colorTokens.textPrimary,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: SynapseBorderRadius.card,
          side: BorderSide(color: colorTokens.border),
        ),
        color: colorTokens.surface,
      ),
      appBarTheme: AppBarTheme(
        elevation: 0,
        centerTitle: false,
        backgroundColor: colorTokens.background,
        foregroundColor: colorTokens.textPrimary,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: colorTokens.textPrimary,
          fontWeight: SynapseFontWeight.semiBold,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorTokens.surfaceSecondary,
        border: OutlineInputBorder(
          borderRadius: SynapseBorderRadius.input,
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: SynapseBorderRadius.input,
          borderSide: BorderSide(color: colorTokens.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: SynapseBorderRadius.input,
          borderSide: BorderSide(color: colorTokens.borderFocus, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: SynapseInsets.inputHorizontal,
          vertical: SynapseInsets.inputVertical,
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: SynapseBorderRadius.chip),
        backgroundColor: colorTokens.surfaceSecondary,
        selectedColor: colorTokens.primarySubtle,
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(minTouchTargetSize, minTouchTargetSize),
          foregroundColor: colorTokens.textSecondary,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(minTouchTargetSize, minTouchTargetSize),
          foregroundColor: colorTokens.primary,
          shape: RoundedRectangleBorder(
            borderRadius: SynapseBorderRadius.button,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(minTouchTargetSize, minTouchTargetSize),
          backgroundColor: colorTokens.primary,
          foregroundColor: colorTokens.textInverse,
          shape: RoundedRectangleBorder(
            borderRadius: SynapseBorderRadius.button,
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(minTouchTargetSize, minTouchTargetSize),
          elevation: 0,
          backgroundColor: colorTokens.surface,
          foregroundColor: colorTokens.textPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: SynapseBorderRadius.button,
            side: BorderSide(color: colorTokens.border),
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorTokens.primary,
        foregroundColor: colorTokens.textInverse,
        shape: RoundedRectangleBorder(borderRadius: SynapseBorderRadius.fab),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colorTokens.surface,
        shape: RoundedRectangleBorder(borderRadius: SynapseBorderRadius.modal),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colorTokens.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: SynapseBorderRadius.sheet,
        ),
        dragHandleColor: colorTokens.textTertiary,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: colorTokens.textPrimary,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: colorTokens.textInverse,
        ),
        behavior: SnackBarBehavior.floating,
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: colorTokens.background,
        selectedIconTheme: IconThemeData(color: colorTokens.primary),
        unselectedIconTheme: IconThemeData(color: colorTokens.textSecondary),
        indicatorColor: colorTokens.primarySubtle,
      ),
      dividerTheme: DividerThemeData(color: colorTokens.divider, thickness: 1),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colorTokens.textInverse;
          }
          return colorTokens.textTertiary;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colorTokens.primary;
          }
          return colorTokens.surfaceTertiary;
        }),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colorTokens.primary;
          }
          return Colors.transparent;
        }),
        checkColor: WidgetStateProperty.all(colorTokens.textInverse),
        side: BorderSide(color: colorTokens.border, width: 2),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colorTokens.primary,
        linearTrackColor: colorTokens.surfaceTertiary,
      ),
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: SynapseSpacing.lg,
          vertical: SynapseSpacing.xs,
        ),
        shape: RoundedRectangleBorder(borderRadius: SynapseBorderRadius.md),
        selectedTileColor: colorTokens.primarySubtle,
        textColor: colorTokens.textPrimary,
        iconColor: colorTokens.textSecondary,
      ),
      focusColor: colorTokens.borderFocus.withValues(alpha: 0.3),
      splashColor: colorTokens.surfacePressed,
      highlightColor: colorTokens.surfaceHover,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
        },
      ),
    );
  }

  /// Dark theme
  static ThemeData dark() {
    const colorTokens = SynapseColorTokens.dark;
    final textTheme = SynapseTypography.textTheme;

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        brightness: Brightness.dark,
        surface: colorTokens.surface,
        onSurface: colorTokens.textPrimary,
        primary: colorTokens.primary,
        onPrimary: colorTokens.textInverse,
        secondary: colorTokens.secondary,
        error: colorTokens.error,
      ),
      scaffoldBackgroundColor: colorTokens.background,
      textTheme: textTheme.apply(
        bodyColor: colorTokens.textPrimary,
        displayColor: colorTokens.textPrimary,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: SynapseBorderRadius.card,
          side: BorderSide(color: colorTokens.border),
        ),
        color: colorTokens.surface,
      ),
      appBarTheme: AppBarTheme(
        elevation: 0,
        centerTitle: false,
        backgroundColor: colorTokens.background,
        foregroundColor: colorTokens.textPrimary,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: colorTokens.textPrimary,
          fontWeight: SynapseFontWeight.semiBold,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorTokens.surfaceSecondary,
        border: OutlineInputBorder(
          borderRadius: SynapseBorderRadius.input,
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: SynapseBorderRadius.input,
          borderSide: BorderSide(color: colorTokens.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: SynapseBorderRadius.input,
          borderSide: BorderSide(color: colorTokens.borderFocus, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: SynapseInsets.inputHorizontal,
          vertical: SynapseInsets.inputVertical,
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: SynapseBorderRadius.chip),
        backgroundColor: colorTokens.surfaceSecondary,
        selectedColor: colorTokens.primarySubtle,
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(minTouchTargetSize, minTouchTargetSize),
          foregroundColor: colorTokens.textSecondary,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(minTouchTargetSize, minTouchTargetSize),
          foregroundColor: colorTokens.primary,
          shape: RoundedRectangleBorder(
            borderRadius: SynapseBorderRadius.button,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(minTouchTargetSize, minTouchTargetSize),
          backgroundColor: colorTokens.primary,
          foregroundColor: colorTokens.textInverse,
          shape: RoundedRectangleBorder(
            borderRadius: SynapseBorderRadius.button,
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(minTouchTargetSize, minTouchTargetSize),
          elevation: 0,
          backgroundColor: colorTokens.surfaceSecondary,
          foregroundColor: colorTokens.textPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: SynapseBorderRadius.button,
            side: BorderSide(color: colorTokens.border),
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorTokens.primary,
        foregroundColor: colorTokens.textInverse,
        shape: RoundedRectangleBorder(borderRadius: SynapseBorderRadius.fab),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colorTokens.surface,
        shape: RoundedRectangleBorder(borderRadius: SynapseBorderRadius.modal),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colorTokens.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: SynapseBorderRadius.sheet,
        ),
        dragHandleColor: colorTokens.textTertiary,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: colorTokens.surfaceSecondary,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: colorTokens.textPrimary,
        ),
        behavior: SnackBarBehavior.floating,
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: colorTokens.background,
        selectedIconTheme: IconThemeData(color: colorTokens.primary),
        unselectedIconTheme: IconThemeData(color: colorTokens.textSecondary),
        indicatorColor: colorTokens.primarySubtle,
      ),
      dividerTheme: DividerThemeData(color: colorTokens.divider, thickness: 1),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colorTokens.textInverse;
          }
          return colorTokens.textTertiary;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colorTokens.primary;
          }
          return colorTokens.surfaceTertiary;
        }),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colorTokens.primary;
          }
          return Colors.transparent;
        }),
        checkColor: WidgetStateProperty.all(colorTokens.textInverse),
        side: BorderSide(color: colorTokens.border, width: 2),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colorTokens.primary,
        linearTrackColor: colorTokens.surfaceTertiary,
      ),
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: SynapseSpacing.lg,
          vertical: SynapseSpacing.xs,
        ),
        shape: RoundedRectangleBorder(borderRadius: SynapseBorderRadius.md),
        selectedTileColor: colorTokens.primarySubtle,
        textColor: colorTokens.textPrimary,
        iconColor: colorTokens.textSecondary,
      ),
      focusColor: colorTokens.borderFocus.withValues(alpha: 0.4),
      splashColor: colorTokens.surfacePressed,
      highlightColor: colorTokens.surfaceHover,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
        },
      ),
    );
  }

  /// High contrast theme (WCAG AAA - 7:1 ratio)
  static ThemeData highContrast() {
    final textTheme = SynapseTypography.textTheme;

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.highContrastDark(
        primary: SynapseHighContrastColors.primary,
        secondary: SynapseHighContrastColors.secondary,
        surface: SynapseHighContrastColors.surface,
        error: SynapseHighContrastColors.error,
      ),
      scaffoldBackgroundColor: SynapseHighContrastColors.background,
      textTheme: textTheme.apply(
        bodyColor: SynapseHighContrastColors.textPrimary,
        displayColor: SynapseHighContrastColors.textPrimary,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: SynapseBorderRadius.sm,
          side: const BorderSide(
            color: SynapseHighContrastColors.border,
            width: 2,
          ),
        ),
        color: SynapseHighContrastColors.surface,
      ),
      appBarTheme: AppBarTheme(
        elevation: 0,
        backgroundColor: SynapseHighContrastColors.background,
        foregroundColor: SynapseHighContrastColors.textPrimary,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: SynapseHighContrastColors.textPrimary,
          fontWeight: SynapseFontWeight.bold,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(minTouchTargetSize, minTouchTargetSize),
          foregroundColor: SynapseHighContrastColors.textPrimary,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(minTouchTargetSize, minTouchTargetSize),
          foregroundColor: SynapseHighContrastColors.primary,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(minTouchTargetSize, minTouchTargetSize),
          backgroundColor: SynapseHighContrastColors.primary,
          foregroundColor: SynapseHighContrastColors.background,
        ),
      ),
      focusColor: SynapseHighContrastColors.primary,
      dividerColor: SynapseHighContrastColors.divider,
    );
  }

  /// Get memo color by name
  static Color getMemoColor(String? colorName, {bool isDark = false}) {
    final colors = isDark ? SynapseColorTokens.dark : SynapseColorTokens.light;
    switch (colorName) {
      case 'red':
        return colors.memoRed;
      case 'orange':
        return colors.memoOrange;
      case 'yellow':
        return colors.memoYellow;
      case 'green':
        return colors.memoGreen;
      case 'blue':
        return colors.memoBlue;
      case 'purple':
        return colors.memoPurple;
      default:
        return colors.surface;
    }
  }

  /// Get color tokens for current brightness
  static SynapseColorTokens getColorTokens(Brightness brightness) {
    return brightness == Brightness.dark
        ? SynapseColorTokens.dark
        : SynapseColorTokens.light;
  }
}
