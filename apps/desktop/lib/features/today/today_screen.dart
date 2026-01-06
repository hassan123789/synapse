import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:synapse_core/synapse_core.dart';
import 'package:synapse_ui/synapse_ui.dart';

import '../../providers/memo_providers.dart';
import '../memo_detail/memo_detail_screen.dart';
import '../home/home_screen.dart';

/// Today's Dashboard - 2025世界基準
///
/// Linear/Notion スタイルのダッシュボード
/// - 挨拶 + 日付
/// - 統計カード (メモ数、今日のメモ、復習対象)
/// - Flashback バナー
/// - Pinned メモ
/// - Recent Activity
class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final memosAsync = ref.watch(memosStreamProvider);
    final flashbackAsync = ref.watch(dailyFlashbackProvider);

    return CustomScrollView(
      slivers: [
        // Header with greeting
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
            child: _Greeting(),
          ),
        ),

        // Stats Cards
        SliverToBoxAdapter(
          child: memosAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: _StatsCardsLoading(),
            ),
            error: (e, _) => const SizedBox.shrink(),
            data: (memos) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: _StatsCards(memos: memos),
            ),
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 24)),

        // Flashback Section
        SliverToBoxAdapter(
          child: flashbackAsync.when(
            loading: () => const SizedBox.shrink(),
            error: (e, _) => const SizedBox.shrink(),
            data: (data) {
              if (data.items.isEmpty) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: _FlashbackSection(
                  itemCount: data.items.length,
                  onStartFlashback: () {
                    ref
                        .read(homeDestinationProvider.notifier)
                        .set(HomeDestination.flashback);
                  },
                ),
              );
            },
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 24)),

        // Pinned Memos Section
        SliverToBoxAdapter(
          child: memosAsync.when(
            loading: () => const SizedBox.shrink(),
            error: (e, _) => const SizedBox.shrink(),
            data: (memos) {
              final pinned = memos.where((m) => m.isPinned).toList();
              if (pinned.isEmpty) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: _PinnedSection(memos: pinned),
              );
            },
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 24)),

        // Recent Activity Section
        SliverToBoxAdapter(
          child: memosAsync.when(
            loading: () => const SizedBox.shrink(),
            error: (e, _) => const SizedBox.shrink(),
            data: (memos) {
              final recent = memos
                  .where((m) => !m.isPinned && !m.isArchived)
                  .take(5)
                  .toList();
              if (recent.isEmpty) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: _RecentActivitySection(memos: recent),
              );
            },
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 48)),
      ],
    );
  }
}

/// 挨拶セクション
class _Greeting extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final hour = now.hour;

    final greeting = hour < 12
        ? 'おはようございます'
        : hour < 18
        ? 'こんにちは'
        : 'こんばんは';

    final dateFormatter = '${now.year}年${now.month}月${now.day}日';
    final weekday = ['月', '火', '水', '木', '金', '土', '日'][now.weekday - 1];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          greeting,
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '$dateFormatter ($weekday)',
          style: theme.textTheme.bodyLarge?.copyWith(color: theme.hintColor),
        ),
      ],
    );
  }
}

/// 統計カード
class _StatsCards extends StatelessWidget {
  final List<AIMemo> memos;

  const _StatsCards({required this.memos});

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final todayMemos = memos.where((m) {
      final created = m.createdAt;
      return created.year == today.year &&
          created.month == today.month &&
          created.day == today.day;
    }).length;

    final pinnedCount = memos.where((m) => m.isPinned).length;

    return Row(
      children: [
        Expanded(
          child: _StatCard(
            icon: Icons.article_outlined,
            iconColor: Colors.indigo,
            title: '総メモ数',
            value: '${memos.length}',
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _StatCard(
            icon: Icons.today_outlined,
            iconColor: Colors.teal,
            title: '今日のメモ',
            value: '$todayMemos',
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _StatCard(
            icon: Icons.push_pin_outlined,
            iconColor: Colors.amber.shade700,
            title: 'ピン留め',
            value: '$pinnedCount',
          ),
        ),
      ],
    );
  }
}

/// 統計カードローディング状態
class _StatsCardsLoading extends StatelessWidget {
  const _StatsCardsLoading();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _StatCardSkeleton()),
        const SizedBox(width: 16),
        Expanded(child: _StatCardSkeleton()),
        const SizedBox(width: 16),
        Expanded(child: _StatCardSkeleton()),
      ],
    );
  }
}

/// 統計カードスケルトン
class _StatCardSkeleton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      height: 100,
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }
}

/// 個別統計カード
class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String value;

  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 20, color: iconColor),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor),
          ),
        ],
      ),
    );
  }
}

/// フラッシュバックセクション
class _FlashbackSection extends StatelessWidget {
  final int itemCount;
  final VoidCallback onStartFlashback;

  const _FlashbackSection({
    required this.itemCount,
    required this.onStartFlashback,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return GestureDetector(
      onTap: onStartFlashback,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              colorScheme.primaryContainer,
              colorScheme.secondaryContainer,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.replay_circle_filled,
                size: 28,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "今日のフラッシュバック",
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$itemCount件の復習カードが待っています',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.hintColor,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 18,
              color: colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

/// ピン留めセクション
class _PinnedSection extends StatelessWidget {
  final List<AIMemo> memos;

  const _PinnedSection({required this.memos});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.push_pin, size: 18, color: theme.hintColor),
            const SizedBox(width: 8),
            Text(
              'ピン留め',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.hintColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 160,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: memos.length,
            separatorBuilder: (context, index) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              return SizedBox(
                width: 280,
                child: _CompactMemoCard(memo: memos[index]),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Recent Activity セクション
class _RecentActivitySection extends StatelessWidget {
  final List<AIMemo> memos;

  const _RecentActivitySection({required this.memos});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.access_time, size: 18, color: theme.hintColor),
            const SizedBox(width: 8),
            Text(
              '最近のアクティビティ',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.hintColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...memos.map((memo) => _ActivityItem(memo: memo)),
      ],
    );
  }
}

/// コンパクトメモカード
class _CompactMemoCard extends StatelessWidget {
  final AIMemo memo;

  const _CompactMemoCard({required this.memo});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return GestureDetector(
      onTap: () {
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => MemoDetailScreen(memo: memo)));
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: colorScheme.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.push_pin, size: 14, color: Colors.amber.shade700),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    memo.title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Text(
                memo.summary ?? memo.messages.firstOrNull?.content ?? '',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.hintColor,
                ),
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(height: 8),
            if (memo.tags.isNotEmpty)
              Wrap(
                spacing: 4,
                runSpacing: 4,
                children: memo.tags.take(3).map((tag) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer.withValues(
                        alpha: 0.5,
                      ),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      tag,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ),
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }
}

/// アクティビティアイテム
class _ActivityItem extends StatelessWidget {
  final AIMemo memo;

  const _ActivityItem({required this.memo});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return GestureDetector(
      onTap: () {
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => MemoDetailScreen(memo: memo)));
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _getPlatformColor(
                  memo.source.platform,
                ).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                _getPlatformIcon(memo.source.platform),
                size: 18,
                color: _getPlatformColor(memo.source.platform),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    memo.title,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _formatRelativeTime(memo.createdAt),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.hintColor,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, size: 20, color: theme.hintColor),
          ],
        ),
      ),
    );
  }

  IconData _getPlatformIcon(AIPlatform platform) {
    return switch (platform) {
      AIPlatform.copilot => Icons.assistant,
      AIPlatform.claude => Icons.chat_bubble_outline,
      AIPlatform.chatgpt => Icons.smart_toy,
      AIPlatform.gemini => Icons.auto_awesome,
      AIPlatform.other => Icons.article,
    };
  }

  Color _getPlatformColor(AIPlatform platform) {
    return switch (platform) {
      AIPlatform.copilot => Colors.blue,
      AIPlatform.claude => Colors.orange,
      AIPlatform.chatgpt => Colors.teal,
      AIPlatform.gemini => Colors.purple,
      AIPlatform.other => Colors.grey,
    };
  }

  String _formatRelativeTime(DateTime dateTime) {
    final now = DateTime.now();
    final diff = now.difference(dateTime);

    if (diff.inMinutes < 1) {
      return 'たった今';
    } else if (diff.inMinutes < 60) {
      return '${diff.inMinutes}分前';
    } else if (diff.inHours < 24) {
      return '${diff.inHours}時間前';
    } else if (diff.inDays < 7) {
      return '${diff.inDays}日前';
    } else {
      return '${dateTime.month}/${dateTime.day}';
    }
  }
}
