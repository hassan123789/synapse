import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../providers/memo_providers.dart';

/// Web版 発見ビュー
///
/// AIを活用した関連メモ発見機能を提供します（将来実装予定）。
/// 現在はプレースホルダーとして、統計情報を表示します。
class DiscoverView extends ConsumerWidget {
  const DiscoverView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final memosAsync = ref.watch(memosStreamProvider);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer.withValues(alpha: 0.3),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.explore, size: 64, color: colorScheme.primary),
            ),

            const SizedBox(height: 24),

            // Title
            Text(
              '発見機能',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            // Description
            Text(
              'AI を活用して関連メモを発見\n（Coming Soon）',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.hintColor,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 48),

            // Stats Preview
            memosAsync.when(
              loading: () => const CircularProgressIndicator(),
              error: (_, _) => const SizedBox.shrink(),
              data: (memos) {
                final totalMemos = memos.length;
                final pinnedCount = memos.where((m) => m.isPinned).length;
                final archivedCount = memos.where((m) => m.isArchived).length;

                return Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'ライブラリ統計',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _StatCard(
                            icon: Icons.description,
                            label: '総メモ数',
                            value: '$totalMemos',
                            color: colorScheme.primary,
                          ),
                          const SizedBox(width: 24),
                          _StatCard(
                            icon: Icons.push_pin,
                            label: 'ピン留め',
                            value: '$pinnedCount',
                            color: Colors.orange,
                          ),
                          const SizedBox(width: 24),
                          _StatCard(
                            icon: Icons.archive,
                            label: 'アーカイブ',
                            value: '$archivedCount',
                            color: Colors.grey,
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),

            const SizedBox(height: 32),

            // Coming Soon Features
            Container(
              constraints: const BoxConstraints(maxWidth: 400),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: colorScheme.outlineVariant),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.auto_awesome,
                        size: 20,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '今後実装予定',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _FeatureItem(icon: Icons.link, text: 'メモ間の関連性分析'),
                  _FeatureItem(icon: Icons.lightbulb_outline, text: 'コンセプト抽出'),
                  _FeatureItem(icon: Icons.trending_up, text: '学習傾向の可視化'),
                  _FeatureItem(icon: Icons.recommend, text: 'おすすめ復習'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 8),
        Text(
          value,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor),
        ),
      ],
    );
  }
}

class _FeatureItem extends StatelessWidget {
  final IconData icon;
  final String text;

  const _FeatureItem({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: theme.hintColor),
          const SizedBox(width: 8),
          Text(
            text,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor),
          ),
        ],
      ),
    );
  }
}
