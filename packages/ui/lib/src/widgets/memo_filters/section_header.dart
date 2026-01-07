import 'package:flutter/material.dart';

/// セクションヘッダー
///
/// Pinned / Recent などのセクションタイトル表示
class SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final int count;

  const SectionHeader({
    required this.icon,
    required this.title,
    required this.count,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      label: '$title: $count件',
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          children: [
            ExcludeSemantics(
              child: Icon(icon, size: 18, color: Theme.of(context).hintColor),
            ),
            const SizedBox(width: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: Theme.of(context).hintColor,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 8),
            ExcludeSemantics(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$count',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
