import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Synapse Design Tokens - Typography
///
/// 世界基準:
/// - Inter フォント (Figma 公式採用、デジタル画面最適化)
/// - Noto Sans JP (日本語)
/// - Type Scale (Material Design 3 準拠)
/// - WCAG 2.2 - 最小フォントサイズ 12px
///
/// 参考: designmonks.co, fontpair.co, m3.material.io

/// Type Scale 定義
///
/// Material Design 3 Type Scale をベースに、SaaS 向けに調整
/// - Display: 大見出し、ランディングページ
/// - Headline: セクション見出し
/// - Title: カード/リストタイトル
/// - Body: 本文
/// - Label: ボタン、キャプション
abstract final class SynapseTypeScale {
  // Display (大見出し)
  static const double displayLarge = 57;
  static const double displayMedium = 45;
  static const double displaySmall = 36;

  // Headline (見出し)
  static const double headlineLarge = 32;
  static const double headlineMedium = 28;
  static const double headlineSmall = 24;

  // Title (タイトル)
  static const double titleLarge = 22;
  static const double titleMedium = 16;
  static const double titleSmall = 14;

  // Body (本文)
  static const double bodyLarge = 16;
  static const double bodyMedium = 14;
  static const double bodySmall = 12;

  // Label (ラベル)
  static const double labelLarge = 14;
  static const double labelMedium = 12;
  static const double labelSmall = 11;
}

/// Line Height (行間)
abstract final class SynapseLineHeight {
  static const double tight = 1.2;
  static const double normal = 1.5;
  static const double relaxed = 1.75;
}

/// Letter Spacing (字間)
abstract final class SynapseLetterSpacing {
  static const double tight = -0.5;
  static const double normal = 0;
  static const double wide = 0.5;
  static const double wider = 1;
}

/// Font Weights
abstract final class SynapseFontWeight {
  static const FontWeight thin = FontWeight.w100;
  static const FontWeight extraLight = FontWeight.w200;
  static const FontWeight light = FontWeight.w300;
  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight semiBold = FontWeight.w600;
  static const FontWeight bold = FontWeight.w700;
  static const FontWeight extraBold = FontWeight.w800;
  static const FontWeight black = FontWeight.w900;
}

/// Typography tokens with Inter font
class SynapseTypography {
  const SynapseTypography._();

  /// Base text theme using Inter font
  ///
  /// Inter: Figma公式採用、デジタル画面最適化
  /// - 小サイズでの視認性
  /// - 一貫したストローク
  /// - 機能優先の可読性
  static TextTheme get textTheme {
    return GoogleFonts.interTextTheme(
      const TextTheme(
        // Display
        displayLarge: TextStyle(
          fontSize: SynapseTypeScale.displayLarge,
          fontWeight: SynapseFontWeight.regular,
          letterSpacing: SynapseLetterSpacing.tight,
          height: SynapseLineHeight.tight,
        ),
        displayMedium: TextStyle(
          fontSize: SynapseTypeScale.displayMedium,
          fontWeight: SynapseFontWeight.regular,
          letterSpacing: SynapseLetterSpacing.tight,
          height: SynapseLineHeight.tight,
        ),
        displaySmall: TextStyle(
          fontSize: SynapseTypeScale.displaySmall,
          fontWeight: SynapseFontWeight.regular,
          letterSpacing: SynapseLetterSpacing.normal,
          height: SynapseLineHeight.tight,
        ),

        // Headline
        headlineLarge: TextStyle(
          fontSize: SynapseTypeScale.headlineLarge,
          fontWeight: SynapseFontWeight.semiBold,
          letterSpacing: SynapseLetterSpacing.normal,
          height: SynapseLineHeight.tight,
        ),
        headlineMedium: TextStyle(
          fontSize: SynapseTypeScale.headlineMedium,
          fontWeight: SynapseFontWeight.semiBold,
          letterSpacing: SynapseLetterSpacing.normal,
          height: SynapseLineHeight.tight,
        ),
        headlineSmall: TextStyle(
          fontSize: SynapseTypeScale.headlineSmall,
          fontWeight: SynapseFontWeight.semiBold,
          letterSpacing: SynapseLetterSpacing.normal,
          height: SynapseLineHeight.tight,
        ),

        // Title
        titleLarge: TextStyle(
          fontSize: SynapseTypeScale.titleLarge,
          fontWeight: SynapseFontWeight.semiBold,
          letterSpacing: SynapseLetterSpacing.normal,
          height: SynapseLineHeight.normal,
        ),
        titleMedium: TextStyle(
          fontSize: SynapseTypeScale.titleMedium,
          fontWeight: SynapseFontWeight.medium,
          letterSpacing: SynapseLetterSpacing.normal,
          height: SynapseLineHeight.normal,
        ),
        titleSmall: TextStyle(
          fontSize: SynapseTypeScale.titleSmall,
          fontWeight: SynapseFontWeight.medium,
          letterSpacing: SynapseLetterSpacing.normal,
          height: SynapseLineHeight.normal,
        ),

        // Body
        bodyLarge: TextStyle(
          fontSize: SynapseTypeScale.bodyLarge,
          fontWeight: SynapseFontWeight.regular,
          letterSpacing: SynapseLetterSpacing.normal,
          height: SynapseLineHeight.relaxed,
        ),
        bodyMedium: TextStyle(
          fontSize: SynapseTypeScale.bodyMedium,
          fontWeight: SynapseFontWeight.regular,
          letterSpacing: SynapseLetterSpacing.normal,
          height: SynapseLineHeight.relaxed,
        ),
        bodySmall: TextStyle(
          fontSize: SynapseTypeScale.bodySmall,
          fontWeight: SynapseFontWeight.regular,
          letterSpacing: SynapseLetterSpacing.normal,
          height: SynapseLineHeight.relaxed,
        ),

        // Label
        labelLarge: TextStyle(
          fontSize: SynapseTypeScale.labelLarge,
          fontWeight: SynapseFontWeight.medium,
          letterSpacing: SynapseLetterSpacing.wide,
          height: SynapseLineHeight.normal,
        ),
        labelMedium: TextStyle(
          fontSize: SynapseTypeScale.labelMedium,
          fontWeight: SynapseFontWeight.medium,
          letterSpacing: SynapseLetterSpacing.wide,
          height: SynapseLineHeight.normal,
        ),
        labelSmall: TextStyle(
          fontSize: SynapseTypeScale.labelSmall,
          fontWeight: SynapseFontWeight.medium,
          letterSpacing: SynapseLetterSpacing.wide,
          height: SynapseLineHeight.normal,
        ),
      ),
    );
  }

  /// Monospace text style for code
  static TextStyle get codeStyle {
    return GoogleFonts.jetBrainsMono(
      fontSize: SynapseTypeScale.bodyMedium,
      fontWeight: SynapseFontWeight.regular,
      height: SynapseLineHeight.relaxed,
    );
  }

  /// Japanese text style using Noto Sans JP
  ///
  /// 日本語テキストに最適化されたスタイル
  static TextStyle japaneseStyle({
    double fontSize = SynapseTypeScale.bodyMedium,
    FontWeight fontWeight = SynapseFontWeight.regular,
  }) {
    return GoogleFonts.notoSansJp(
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: SynapseLineHeight.relaxed,
    );
  }
}
