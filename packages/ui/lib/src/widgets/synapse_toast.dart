import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:synapse_ui/src/theme/tokens/tokens.dart';

/// Toast/Snackbar の種類
enum SynapseToastType {
  /// 情報通知
  info,

  /// 成功通知
  success,

  /// 警告通知
  warning,

  /// エラー通知
  error,
}

/// 世界最高水準 Toast/Snackbar Widget
///
/// Material Design 3 + 独自拡張
///
/// 世界基準:
/// - 1行テキスト推奨（20語以内）
/// - 自動消去（3-10秒）
/// - 画面下部からアニメーション表示
/// - 1つのアクションのみ（DismissやCancelは不可）
/// - 高さ: 48dp（1行）/ 80dp（複数行）
///
/// 使用方法:
/// ```dart
/// SynapseToast.show(
///   context,
///   message: 'メモが保存されました',
///   type: SynapseToastType.success,
/// );
/// ```
class SynapseToast {
  SynapseToast._();

  /// Show a toast notification
  static void show(
    BuildContext context, {
    required String message,
    SynapseToastType type = SynapseToastType.info,
    String? actionLabel,
    VoidCallback? onAction,
    Duration duration = const Duration(seconds: 4),
    bool hapticFeedback = true,
  }) {
    final messenger = ScaffoldMessenger.of(context);

    // Haptic feedback based on type
    if (hapticFeedback) {
      switch (type) {
        case SynapseToastType.success:
          HapticFeedback.lightImpact();
        case SynapseToastType.error:
          HapticFeedback.heavyImpact();
        case SynapseToastType.warning:
          HapticFeedback.mediumImpact();
        case SynapseToastType.info:
          HapticFeedback.selectionClick();
      }
    }

    // Get colors based on type
    final (icon, backgroundColor, foregroundColor) = _getToastColors(
      context,
      type,
    );

    messenger.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: foregroundColor, size: 20),
            const SizedBox(width: SynapseSpacing.sm),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  color: foregroundColor,
                  fontWeight: SynapseFontWeight.medium,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: backgroundColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: SynapseBorderRadius.card,
        ),
        margin: const EdgeInsets.all(SynapseSpacing.md),
        duration: duration,
        action: actionLabel != null
            ? SnackBarAction(
                label: actionLabel,
                textColor: foregroundColor,
                onPressed: onAction ?? () {},
              )
            : null,
      ),
    );
  }

  /// Show info toast
  static void info(
    BuildContext context,
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    show(
      context,
      message: message,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }

  /// Show success toast
  static void success(
    BuildContext context,
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    show(
      context,
      message: message,
      type: SynapseToastType.success,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }

  /// Show warning toast
  static void warning(
    BuildContext context,
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    show(
      context,
      message: message,
      type: SynapseToastType.warning,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }

  /// Show error toast
  static void error(
    BuildContext context,
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
    Duration duration = const Duration(seconds: 6),
  }) {
    show(
      context,
      message: message,
      type: SynapseToastType.error,
      actionLabel: actionLabel,
      onAction: onAction,
      duration: duration,
    );
  }

  static (IconData, Color, Color) _getToastColors(
    BuildContext context,
    SynapseToastType type,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorTokens = isDark
        ? SynapseColorTokens.dark
        : SynapseColorTokens.light;

    return switch (type) {
      SynapseToastType.info => (
        Icons.info_outline,
        colorTokens.infoSubtle,
        colorTokens.info,
      ),
      SynapseToastType.success => (
        Icons.check_circle_outline,
        colorTokens.successSubtle,
        colorTokens.success,
      ),
      SynapseToastType.warning => (
        Icons.warning_amber_outlined,
        colorTokens.warningSubtle,
        colorTokens.warning,
      ),
      SynapseToastType.error => (
        Icons.error_outline,
        colorTokens.errorSubtle,
        colorTokens.error,
      ),
    };
  }
}
