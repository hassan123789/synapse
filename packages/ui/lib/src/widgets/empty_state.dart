import 'package:flutter/material.dart';
import 'package:synapse_core/synapse_core.dart';

import 'package:synapse_ui/src/theme/tokens/tokens.dart';
import 'package:synapse_ui/src/widgets/synapse_button.dart';

/// 世界最高水準 Empty State Widget
///
/// 空の状態を表示するウィジェット
///
/// 世界基準 (UXPin, Aufait UX):
/// - 明確なビジュアル表現
/// - 次のアクションへの誘導
/// - ポジティブなメッセージング
/// - コンテキストに応じた内容
///
/// 使用例:
/// ```dart
/// EmptyState(
///   icon: Icons.inbox_outlined,
///   title: 'メモがありません',
///   description: 'AIとの会話を始めると、ここにメモが表示されます。',
///   actionLabel: '会話を始める',
///   onAction: () => Navigator.pushNamed(context, '/chat'),
/// )
/// ```
class EmptyState extends StatelessWidget {
  /// Creates an empty state widget.
  const EmptyState({
    required this.icon,
    required this.title,
    super.key,
    this.description,
    this.actionLabel,
    this.onAction,
    this.secondaryActionLabel,
    this.onSecondaryAction,
    this.iconSize = 64,
    this.compact = false,
  });

  /// First-use empty state (onboarding)
  const EmptyState.firstUse({
    required this.title,
    super.key,
    this.description,
    this.actionLabel,
    this.onAction,
  }) : icon = Icons.rocket_launch_outlined,
       secondaryActionLabel = null,
       onSecondaryAction = null,
       iconSize = 80,
       compact = false;

  /// No results empty state
  factory EmptyState.noResults({
    Key? key,
    String? description,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return EmptyState(
      key: key,
      icon: Icons.search_off_outlined,
      title: t.emptyState.noResults,
      description: description,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }

  /// Error empty state
  factory EmptyState.error({
    Key? key,
    String? description,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return EmptyState(
      key: key,
      icon: Icons.error_outline,
      title: t.emptyState.error,
      description: description,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }

  /// The icon to display.
  final IconData icon;

  /// The title text.
  final String title;

  /// The description text (optional).
  final String? description;

  /// The primary action button label (optional).
  final String? actionLabel;

  /// Called when the primary action button is pressed.
  final VoidCallback? onAction;

  /// The secondary action button label (optional).
  final String? secondaryActionLabel;

  /// Called when the secondary action button is pressed.
  final VoidCallback? onSecondaryAction;

  /// The size of the icon.
  final double iconSize;

  /// Whether to use compact layout.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colorTokens = isDark
        ? SynapseColorTokens.dark
        : SynapseColorTokens.light;

    return Center(
      child: Padding(
        padding: EdgeInsets.all(
          compact ? SynapseSpacing.md : SynapseSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon with subtle background
            Container(
              padding: const EdgeInsets.all(SynapseSpacing.lg),
              decoration: BoxDecoration(
                color: colorTokens.primarySubtle,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: iconSize,
                color: colorTokens.primary,
              ),
            ),
            SizedBox(height: compact ? SynapseSpacing.md : SynapseSpacing.lg),

            // Title
            Text(
              title,
              style: compact
                  ? theme.textTheme.titleMedium?.copyWith(
                      fontWeight: SynapseFontWeight.semiBold,
                      color: colorTokens.textPrimary,
                    )
                  : theme.textTheme.titleLarge?.copyWith(
                      fontWeight: SynapseFontWeight.semiBold,
                      color: colorTokens.textPrimary,
                    ),
              textAlign: TextAlign.center,
            ),

            // Description
            if (description != null) ...[
              const SizedBox(height: SynapseSpacing.sm),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 320),
                child: Text(
                  description!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorTokens.textSecondary,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],

            // Actions
            if (actionLabel != null || secondaryActionLabel != null) ...[
              SizedBox(height: compact ? SynapseSpacing.md : SynapseSpacing.xl),
              Wrap(
                spacing: SynapseSpacing.sm,
                runSpacing: SynapseSpacing.sm,
                alignment: WrapAlignment.center,
                children: [
                  if (actionLabel != null)
                    SynapseButton.primary(
                      label: actionLabel!,
                      onPressed: onAction,
                    ),
                  if (secondaryActionLabel != null)
                    SynapseButton.secondary(
                      label: secondaryActionLabel!,
                      onPressed: onSecondaryAction,
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
