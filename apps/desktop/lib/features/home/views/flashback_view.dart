import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:synapse_ui/synapse_ui.dart';

import '../../memo_detail/memo_detail_screen.dart';
import '../../../providers/memo_providers.dart';

/// Desktop版 フラッシュバックビュー
///
/// Daily Flashback機能を提供し、FSRS-6アルゴリズムに基づいた
/// 間隔反復学習をサポートします。
///
/// ## ベストプラクティス
/// - Provider層でビジネスロジックを管理
/// - StatelessWidget + ConsumerWidget で宣言的UI
/// - セッション状態もProviderで管理（テスタビリティ向上）
class FlashbackView extends ConsumerWidget {
  const FlashbackView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final flashbackAsync = ref.watch(dailyFlashbackProvider);
    final session = ref.watch(flashbackSessionProvider);

    return flashbackAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => _ErrorState(
        error: error,
        onRetry: () => ref.invalidate(dailyFlashbackProvider),
      ),
      data: (data) {
        if (data.items.isEmpty) {
          return _buildEmptyState(context);
        }

        // セッション完了
        if (session.currentIndex >= data.items.length || session.isCompleted) {
          return _CompletedState(
            onRestart: () =>
                ref.read(flashbackSessionProvider.notifier).reset(),
          );
        }

        return _FlashbackContent(data: data, session: session);
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.auto_awesome,
            size: 64,
            color: theme.colorScheme.primary.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'まだメモがありません',
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.hintColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'AI会話をインポートすると\nフラッシュバックが生成されます',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.hintColor),
          ),
        ],
      ),
    );
  }
}

/// フラッシュバックメインコンテンツ
class _FlashbackContent extends ConsumerWidget {
  final DailyFlashbackData data;
  final FlashbackSessionState session;

  const _FlashbackContent({required this.data, required this.session});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return Column(
      children: [
        // ヘッダー
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(
                Icons.replay_circle_filled,
                color: theme.colorScheme.primary,
                size: 28,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '今日のフラッシュバック',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${session.currentIndex + 1} / ${data.items.length}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.hintColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // プログレスバー
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: data.items.isNotEmpty
                  ? session.currentIndex / data.items.length
                  : 0,
              minHeight: 6,
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
            ),
          ),
        ),

        const Divider(height: 24),

        // カードスワイパー
        Expanded(
          child: FlashbackCardSwiper(
            memos: data.memos,
            items: data.items.sublist(session.currentIndex),
            onRating: (memoId, rating) {
              ref
                  .read(flashbackSessionProvider.notifier)
                  .rateCard(memoId, rating);
            },
            onMemoTap: (memo) {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => MemoDetailScreen(memo: memo)),
              );
            },
            onComplete: () {
              ref.read(flashbackSessionProvider.notifier).markCompleted();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('🎉 今日のフラッシュバックを完了しました！'),
                  duration: Duration(seconds: 3),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// エラー状態
class _ErrorState extends StatelessWidget {
  final Object error;
  final VoidCallback onRetry;

  const _ErrorState({required this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: colorScheme.error),
            const SizedBox(height: 16),
            Text(
              'フラッシュバックの読み込みに失敗しました',
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('再試行'),
            ),
          ],
        ),
      ),
    );
  }
}

/// 完了状態
class _CompletedState extends StatelessWidget {
  final VoidCallback onRestart;

  const _CompletedState({required this.onRestart});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer.withValues(
                  alpha: 0.3,
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.celebration,
                size: 64,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              '🎉 完了！',
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '今日のフラッシュバックを完了しました',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.hintColor,
              ),
            ),
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: onRestart,
              icon: const Icon(Icons.refresh),
              label: const Text('もう一度'),
            ),
          ],
        ),
      ),
    );
  }
}
