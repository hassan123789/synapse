/// Synapse Design Tokens - Spacing
///
/// 世界基準: 4px / 8px グリッドシステム
/// - 4px: 微調整用
/// - 8px: 基本単位
///
/// 参考: Material Design, Tailwind CSS
library;

/// Spacing scale based on 4px grid
///
/// 命名規則:
/// - xxs, xs, sm, md, lg, xl, xxl, xxxl
/// - 数値: 4の倍数
abstract final class SynapseSpacing {
  /// 0px
  static const double none = 0;

  /// 2px - 極小 (アイコン内パディングなど)
  static const double xxs = 2;

  /// 4px - 微調整
  static const double xs = 4;

  /// 8px - 基本単位
  static const double sm = 8;

  /// 12px
  static const double md = 12;

  /// 16px - コンテンツ間
  static const double lg = 16;

  /// 20px
  static const double xl = 20;

  /// 24px - セクション間
  static const double xxl = 24;

  /// 32px
  static const double xxxl = 32;

  /// 40px - 大きなセクション
  static const double huge = 40;

  /// 48px - ページ間
  static const double massive = 48;

  /// 64px
  static const double giant = 64;

  /// 80px
  static const double colossal = 80;

  /// 96px
  static const double titanic = 96;

  /// 128px
  static const double gargantuan = 128;
}

/// Insets (padding) presets
///
/// 一般的なパディングパターン
abstract final class SynapseInsets {
  /// Zero insets
  static const double zero = SynapseSpacing.none;

  /// Card padding: 16px
  static const double card = SynapseSpacing.lg;

  /// Card padding compact: 12px
  static const double cardCompact = SynapseSpacing.md;

  /// List item padding: 12px horizontal, 8px vertical
  static const double listItemHorizontal = SynapseSpacing.md;
  static const double listItemVertical = SynapseSpacing.sm;

  /// Button padding: 16px horizontal, 12px vertical
  static const double buttonHorizontal = SynapseSpacing.lg;
  static const double buttonVertical = SynapseSpacing.md;

  /// Input padding: 16px horizontal, 12px vertical
  static const double inputHorizontal = SynapseSpacing.lg;
  static const double inputVertical = SynapseSpacing.md;

  /// Page padding: 16px mobile, 24px tablet, 32px desktop
  static const double pageMobile = SynapseSpacing.lg;
  static const double pageTablet = SynapseSpacing.xxl;
  static const double pageDesktop = SynapseSpacing.xxxl;

  /// Section padding: 24px
  static const double section = SynapseSpacing.xxl;
}

/// Gap (spacing between items) presets
abstract final class SynapseGap {
  /// Between related items: 4px
  static const double tight = SynapseSpacing.xs;

  /// Between items: 8px
  static const double small = SynapseSpacing.sm;

  /// Default gap: 12px
  static const double medium = SynapseSpacing.md;

  /// Between groups: 16px
  static const double large = SynapseSpacing.lg;

  /// Between sections: 24px
  static const double section = SynapseSpacing.xxl;

  /// Between major sections: 32px
  static const double page = SynapseSpacing.xxxl;
}
