import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:synapse_core/synapse_core.dart';

/// 共通 Discover（発見）ビュー
///
/// セマンティック検索と関連メモの発見
/// 将来的にはKnowledge Graphも統合予定
///
/// ## 使用方法
/// ```dart
/// SharedDiscoverView(
///   memosAsync: ref.watch(memosStreamProvider),
/// )
/// ```
class SharedDiscoverView extends StatelessWidget {
  /// メモデータ（AsyncValue）
  final AsyncValue<List<AIMemo>> memosAsync;

  const SharedDiscoverView({required this.memosAsync, super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: SingleChildScrollView(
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
              error: (error, stack) => const SizedBox.shrink(),
              data: (memos) => _StatsCard(memos: memos),
            ),

            const SizedBox(height: 32),

            // Coming Soon Features
            const _ComingSoonFeatures(),
          ],
        ),
      ),
    );
  }
}

/// 統計カード
class _StatsCard extends StatelessWidget {
  final List<AIMemo> memos;

  const _StatsCard({required this.memos});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final totalMemos = memos.length;
    final pinnedCount = memos.where((m) => m.isPinned).length;
    final archivedCount = memos.where((m) => m.isArchived).length;

    // タグ集計
    final tagCount = <String, int>{};
    for (final memo in memos) {
      for (final tag in memo.tags) {
        tagCount[tag] = (tagCount[tag] ?? 0) + 1;
      }
    }

    final topTags = tagCount.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Container(
      constraints: const BoxConstraints(maxWidth: 500),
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
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _StatItem(
                icon: Icons.description,
                label: '総メモ数',
                value: '$totalMemos',
                color: colorScheme.primary,
              ),
              _StatItem(
                icon: Icons.push_pin,
                label: 'ピン留め',
                value: '$pinnedCount',
                color: Colors.orange,
              ),
              _StatItem(
                icon: Icons.archive,
                label: 'アーカイブ',
                value: '$archivedCount',
                color: Colors.grey,
              ),
            ],
          ),
          if (topTags.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text(
              '人気のタグ',
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.hintColor,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              alignment: WrapAlignment.center,
              children: topTags.take(5).map((e) {
                return Chip(
                  label: Text('${e.key} (${e.value})'),
                  visualDensity: VisualDensity.compact,
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }
}

/// 統計アイテム
class _StatItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatItem({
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

/// Coming Soon 機能リスト
class _ComingSoonFeatures extends StatelessWidget {
  const _ComingSoonFeatures();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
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
              Icon(Icons.auto_awesome, size: 20, color: colorScheme.primary),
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
          const _FeatureItem(icon: Icons.link, text: 'メモ間の関連性分析'),
          const _FeatureItem(icon: Icons.lightbulb_outline, text: 'コンセプト抽出'),
          const _FeatureItem(icon: Icons.trending_up, text: '学習傾向の可視化'),
          const _FeatureItem(icon: Icons.recommend, text: 'おすすめ復習'),
        ],
      ),
    );
  }
}

/// 機能アイテム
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
