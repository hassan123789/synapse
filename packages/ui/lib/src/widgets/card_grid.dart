import 'package:flutter/material.dart';
import 'package:synapse_core/synapse_core.dart';
import 'package:synapse_ui/src/widgets/memo_card.dart';

/// A responsive grid layout for memo cards (Keep-style)
class CardGrid extends StatelessWidget {

  const CardGrid({
    required this.memos, super.key,
    this.onMemoTap,
    this.onPinToggle,
    this.minCardWidth = 250,
    this.spacing = 16,
  });
  final List<AIMemo> memos;
  final Function(AIMemo memo)? onMemoTap;
  final Function(AIMemo memo)? onPinToggle;
  final double minCardWidth;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = (constraints.maxWidth / minCardWidth).floor();
        final effectiveCount = crossAxisCount.clamp(1, 4);

        return GridView.builder(
          padding: EdgeInsets.all(spacing),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: effectiveCount,
            crossAxisSpacing: spacing,
            mainAxisSpacing: spacing,
            childAspectRatio: 1.2,
          ),
          itemCount: memos.length,
          itemBuilder: (context, index) {
            final memo = memos[index];
            return MemoCard(
              memo: memo,
              onTap: () => onMemoTap?.call(memo),
              onPinToggle: () => onPinToggle?.call(memo),
            );
          },
        );
      },
    );
  }
}

/// Empty state widget when no memos exist
class EmptyMemoState extends StatelessWidget {

  const EmptyMemoState({
    super.key,
    this.title = 'No memos yet',
    this.subtitle = 'Start a conversation with an AI to capture it here',
    this.icon = Icons.lightbulb_outline,
  });
  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 64,
            color: Theme.of(context).hintColor,
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Theme.of(context).hintColor,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).hintColor,
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
