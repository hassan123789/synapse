import 'package:flutter/material.dart';

/// Synapse Design Tokens - Border Radius
///
/// 世界基準: 一貫した角丸システム
/// - 小: ボタン、チップ
/// - 中: カード、入力フィールド
/// - 大: モーダル、シート
/// - 円形: アバター、FAB
///
/// 参考: Material Design 3, Linear, Notion

/// Border radius scale
abstract final class SynapseRadius {
  /// 0px - 角なし
  static const double none = 0;

  /// 2px - 極小
  static const double xs = 2;

  /// 4px - 小 (チップ、タグ)
  static const double sm = 4;

  /// 8px - 中 (ボタン、入力)
  static const double md = 8;

  /// 12px - 大 (カード)
  static const double lg = 12;

  /// 16px - 特大 (モーダル)
  static const double xl = 16;

  /// 20px
  static const double xxl = 20;

  /// 24px - シート
  static const double xxxl = 24;

  /// 9999px - 完全円形 (Pill shape)
  static const double full = 9999;
}

/// BorderRadius presets
abstract final class SynapseBorderRadius {
  /// No radius
  static const BorderRadius none = BorderRadius.zero;

  /// 2px all corners
  static final BorderRadius xs = BorderRadius.circular(SynapseRadius.xs);

  /// 4px all corners
  static final BorderRadius sm = BorderRadius.circular(SynapseRadius.sm);

  /// 8px all corners
  static final BorderRadius md = BorderRadius.circular(SynapseRadius.md);

  /// 12px all corners
  static final BorderRadius lg = BorderRadius.circular(SynapseRadius.lg);

  /// 16px all corners
  static final BorderRadius xl = BorderRadius.circular(SynapseRadius.xl);

  /// 20px all corners
  static final BorderRadius xxl = BorderRadius.circular(SynapseRadius.xxl);

  /// 24px all corners
  static final BorderRadius xxxl = BorderRadius.circular(SynapseRadius.xxxl);

  /// Fully rounded (pill shape)
  static final BorderRadius full = BorderRadius.circular(SynapseRadius.full);

  // ==========================================================================
  // Component-specific presets
  // ==========================================================================

  /// Button radius: 8px
  static final BorderRadius button = md;

  /// Card radius: 12px
  static final BorderRadius card = lg;

  /// Input field radius: 8px
  static final BorderRadius input = md;

  /// Chip/Tag radius: 4px
  static final BorderRadius chip = sm;

  /// Modal/Dialog radius: 16px
  static final BorderRadius modal = xl;

  /// Bottom sheet radius (top only): 24px
  static const BorderRadius sheet = BorderRadius.only(
    topLeft: Radius.circular(SynapseRadius.xxxl),
    topRight: Radius.circular(SynapseRadius.xxxl),
  );

  /// Avatar radius: full
  static final BorderRadius avatar = full;

  /// FAB radius: 16px (Material 3 standard)
  static final BorderRadius fab = xl;

  /// Search bar radius: full (pill)
  static final BorderRadius searchBar = full;

  /// Navigation bar item radius: 16px
  static final BorderRadius navItem = xl;
}
