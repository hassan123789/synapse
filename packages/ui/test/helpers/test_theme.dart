import 'package:flutter/material.dart';
import 'package:synapse_ui/synapse_ui.dart';

/// Test-specific theme that doesn't rely on Google Fonts
///
/// Uses system default fonts for consistent rendering in CI environments
/// where network access is not available for font fetching.
///
/// This creates themes from scratch without calling SynapseTheme methods,
/// avoiding any GoogleFonts calls internally.
class TestTheme {
  const TestTheme._();

  /// System font TextTheme (no Google Fonts)
  static TextTheme get _systemTextTheme {
    return const TextTheme(
      displayLarge: TextStyle(fontSize: 57, fontWeight: FontWeight.w400),
      displayMedium: TextStyle(fontSize: 45, fontWeight: FontWeight.w400),
      displaySmall: TextStyle(fontSize: 36, fontWeight: FontWeight.w400),
      headlineLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.w600),
      headlineMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.w600),
      headlineSmall: TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
      titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
      titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
      titleSmall: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
      bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
      bodySmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w400),
      labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      labelMedium: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
      labelSmall: TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
    );
  }

  /// Light theme for testing (uses system fonts)
  static ThemeData light() {
    const colorTokens = SynapseColorTokens.light;

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: SynapsePrimitiveColors.indigo500,
        surface: colorTokens.surface,
        onSurface: colorTokens.textPrimary,
        primary: colorTokens.primary,
        onPrimary: colorTokens.textInverse,
        secondary: colorTokens.secondary,
        error: colorTokens.error,
      ),
      scaffoldBackgroundColor: colorTokens.background,
      textTheme: _systemTextTheme.apply(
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
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: SynapseBorderRadius.chip),
        backgroundColor: colorTokens.surfaceSecondary,
        selectedColor: colorTokens.primarySubtle,
      ),
      dividerTheme: DividerThemeData(color: colorTokens.divider, thickness: 1),
    );
  }

  /// Dark theme for testing (uses system fonts)
  static ThemeData dark() {
    const colorTokens = SynapseColorTokens.dark;

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: SynapsePrimitiveColors.indigo500,
        brightness: Brightness.dark,
        surface: colorTokens.surface,
        onSurface: colorTokens.textPrimary,
        primary: colorTokens.primary,
        onPrimary: colorTokens.textInverse,
        secondary: colorTokens.secondary,
        error: colorTokens.error,
      ),
      scaffoldBackgroundColor: colorTokens.background,
      textTheme: _systemTextTheme.apply(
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
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: SynapseBorderRadius.chip),
        backgroundColor: colorTokens.surfaceSecondary,
        selectedColor: colorTokens.primarySubtle,
      ),
      dividerTheme: DividerThemeData(color: colorTokens.divider, thickness: 1),
    );
  }

  /// High contrast theme for testing (uses system fonts)
  static ThemeData highContrast() {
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
      textTheme: _systemTextTheme.apply(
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
      dividerColor: SynapseHighContrastColors.divider,
    );
  }
}
