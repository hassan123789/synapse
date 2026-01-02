import 'package:flutter/material.dart';

/// Synapse app theme configuration
///
/// 世界基準対応:
/// - WCAG AA コントラスト比: 4.5:1 (通常テキスト) / 3:1 (大テキスト)
/// - ハイコントラストモード対応
/// - ダークモード対応
/// - Dynamic Type / テキスト拡大対応
class SynapseTheme {
  // Brand colors
  static const Color primaryColor = Color(0xFF6366F1); // Indigo 500
  static const Color secondaryColor = Color(0xFF8B5CF6); // Violet 500
  static const Color accentColor = Color(0xFF06B6D4); // Cyan 500

  // Memo colors - WCAG AA準拠（白背景でのコントラスト比確保）
  static const Color memoRed = Color(0xFFFEE2E2);
  static const Color memoOrange = Color(0xFFFFEDD5);
  static const Color memoYellow = Color(0xFFFEF9C3);
  static const Color memoGreen = Color(0xFFDCFCE7);
  static const Color memoBlue = Color(0xFFDBEAFE);
  static const Color memoPurple = Color(0xFFF3E8FF);

  // Backgrounds
  static const Color lightBackground = Color(0xFFF8FAFC);
  static const Color darkBackground = Color(0xFF0F172A);
  static const Color cardLight = Colors.white;
  static const Color cardDark = Color(0xFF1E293B);

  // アクセシビリティ: 最小タッチターゲットサイズ
  // Material Design: 48dp / Apple HIG: 44pt
  static const double minTouchTargetSize = 48.0;

  // アクセシビリティ: 最小コントラスト比
  static const double minContrastRatioNormal = 4.5; // 通常テキスト
  static const double minContrastRatioLarge = 3.0;  // 大テキスト/太字

  /// Light theme
  static ThemeData light() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        brightness: Brightness.light,
        // WCAG AA準拠のコントラスト確保
        onSurface: const Color(0xFF1E293B), // 暗めのテキスト
        onSurfaceVariant: const Color(0xFF475569), // サブテキスト
      ),
      scaffoldBackgroundColor: lightBackground,
      cardTheme: CardThemeData(
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        color: cardLight,
      ),
      appBarTheme: const AppBarTheme(
        elevation: 0,
        centerTitle: false,
        backgroundColor: lightBackground,
        foregroundColor: Color(0xFF1E293B), // 高コントラスト
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      // アクセシビリティ: 最小タッチターゲット確保
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(minTouchTargetSize, minTouchTargetSize),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(minTouchTargetSize, minTouchTargetSize),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(minTouchTargetSize, minTouchTargetSize),
        ),
      ),
      // フォーカス表示を明確に
      focusColor: primaryColor.withValues(alpha: 0.3),
    );
  }

  /// Dark theme
  static ThemeData dark() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        brightness: Brightness.dark,
        // WCAG AA準拠のコントラスト確保
        onSurface: const Color(0xFFF1F5F9), // 明るいテキスト
        onSurfaceVariant: const Color(0xFFCBD5E1), // サブテキスト
      ),
      scaffoldBackgroundColor: darkBackground,
      cardTheme: CardThemeData(
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        color: cardDark,
      ),
      appBarTheme: const AppBarTheme(
        elevation: 0,
        centerTitle: false,
        backgroundColor: darkBackground,
        foregroundColor: Color(0xFFF1F5F9), // 高コントラスト
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardDark,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      // アクセシビリティ: 最小タッチターゲット確保
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(minTouchTargetSize, minTouchTargetSize),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(minTouchTargetSize, minTouchTargetSize),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(minTouchTargetSize, minTouchTargetSize),
        ),
      ),
      // フォーカス表示を明確に
      focusColor: primaryColor.withValues(alpha: 0.4),
    );
  }

  /// High contrast theme for accessibility
  ///
  /// Windows ハイコントラストモード対応
  /// WCAG AAA準拠: 7:1 コントラスト比
  static ThemeData highContrast() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.highContrastDark(
        primary: Colors.yellow,
        secondary: Colors.cyan,
        surface: Colors.black,
        error: Colors.red,
        onPrimary: Colors.black,
        onSecondary: Colors.black,
        onSurface: Colors.white,
        onError: Colors.black,
      ),
      scaffoldBackgroundColor: Colors.black,
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
          side: const BorderSide(color: Colors.white, width: 2),
        ),
        color: Colors.black,
      ),
      appBarTheme: const AppBarTheme(
        elevation: 0,
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(minTouchTargetSize, minTouchTargetSize),
          foregroundColor: Colors.white,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(minTouchTargetSize, minTouchTargetSize),
          foregroundColor: Colors.yellow,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(minTouchTargetSize, minTouchTargetSize),
          backgroundColor: Colors.yellow,
          foregroundColor: Colors.black,
        ),
      ),
      focusColor: Colors.yellow,
      dividerColor: Colors.white,
    );
  }

  /// Get memo color by enum
  static Color getMemoColor(String? colorName) {
    switch (colorName) {
      case 'red':
        return memoRed;
      case 'orange':
        return memoOrange;
      case 'yellow':
        return memoYellow;
      case 'green':
        return memoGreen;
      case 'blue':
        return memoBlue;
      case 'purple':
        return memoPurple;
      default:
        return Colors.white;
    }
  }

  /// レスポンス時間ガイドライン (Nielsen Norman Group)
  ///
  /// - instant: 0.1秒以内 - 即座のフィードバック
  /// - flow: 1秒以内 - 思考の流れを維持
  /// - attention: 10秒以内 - プログレス表示必須
  static const Duration instantFeedback = Duration(milliseconds: 100);
  static const Duration flowMaintained = Duration(seconds: 1);
  static const Duration attentionLimit = Duration(seconds: 10);

  /// 処理時間に応じた適切なフィードバックを判定
  ///
  /// [elapsed] 経過時間
  /// returns: 'instant' | 'loading' | 'progress'
  static String getFeedbackType(Duration elapsed) {
    if (elapsed < instantFeedback) return 'instant';
    if (elapsed < flowMaintained) return 'loading';
    return 'progress';
  }
}
