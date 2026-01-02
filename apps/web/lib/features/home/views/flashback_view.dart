import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:synapse_ui/synapse_ui.dart';

import '../../../providers/memo_providers.dart';

/// Web版 フラッシュバックビュー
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
      loading: () => const _LoadingState(),
      error: (error, stack) => _ErrorState(
        error: error,
        onRetry: () => ref.invalidate(dailyFlashbackProvider),
      ),
      data: (data) {
        if (data.items.isEmpty) {
          return const _EmptyState();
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
}

/// フラッシュバックメインコンテンツ
class _FlashbackContent extends ConsumerWidget {
  final DailyFlashbackData data;
  final FlashbackSessionState session;

  const _FlashbackContent({required this.data, required this.session});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          // Progress Header
          _ProgressHeader(
            currentIndex: session.currentIndex,
            totalCount: data.items.length,
          ),

          const SizedBox(height: 32),

          // Card Area
          Expanded(
            child: FlashbackCardSwiper(
              memos: data.memos,
              items: data.items.sublist(session.currentIndex),
              onRating: (memoId, rating) {
                ref
                    .read(flashbackSessionProvider.notifier)
                    .rateCard(memoId, rating);
              },
              onComplete: () {
                ref.read(flashbackSessionProvider.notifier).markCompleted();
                _showCompletionSnackBar(context);
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showCompletionSnackBar(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('🎉 今日のフラッシュバック完了！'),
        duration: Duration(seconds: 3),
      ),
    );
  }
}

/// プログレスヘッダー
class _ProgressHeader extends StatelessWidget {
  final int currentIndex;
  final int totalCount;

  const _ProgressHeader({required this.currentIndex, required this.totalCount});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = totalCount > 0 ? currentIndex / totalCount : 0.0;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.replay_circle_filled, color: theme.colorScheme.primary),
            const SizedBox(width: 8),
            Text(
              'Daily Flashback',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  backgroundColor: theme.colorScheme.surfaceContainerHighest,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${currentIndex + 1} / $totalCount',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.hintColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// ローディング状態
class _LoadingState extends StatelessWidget {
  const _LoadingState();

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator());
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

/// 空状態
class _EmptyState extends StatelessWidget {
  const _EmptyState();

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
              '今日の復習はありません',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'メモを追加すると、ここに表示されます',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.hintColor,
              ),
              textAlign: TextAlign.center,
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
