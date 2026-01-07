import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:synapse_core/synapse_core.dart';

import 'package:synapse_ui/src/widgets/flashback_card_swiper.dart';

/// 共通 Flashback View
///
/// Daily Flashback機能を提供し、FSRS-6アルゴリズムに基づいた
/// 間隔反復学習をサポートします。
///
/// ## 使用方法
/// ```dart
/// SharedFlashbackView(
///   flashbackData: ref.watch(dailyFlashbackProvider),
///   sessionState: ref.watch(flashbackSessionProvider),
///   onRate: (memoId, rating) => ref.read(flashbackSessionProvider.notifier).rateCard(memoId, rating),
///   onReset: () => ref.read(flashbackSessionProvider.notifier).reset(),
///   onComplete: () => ref.read(flashbackSessionProvider.notifier).markCompleted(),
///   onRetry: () => ref.invalidate(dailyFlashbackProvider),
///   onMemoTap: (memo) => Navigator.push(context, ...),
/// )
/// ```
class SharedFlashbackView extends StatelessWidget {
  /// Flashback データ（AsyncValue）
  final AsyncValue<DailyFlashbackData> flashbackData;

  /// セッション状態
  final FlashbackSessionState sessionState;

  /// カードを評価した時のコールバック
  final void Function(String memoId, ReviewRating rating) onRate;

  /// セッションをリセットする時のコールバック
  final VoidCallback onReset;

  /// セッション完了時のコールバック
  final VoidCallback onComplete;

  /// データ再取得時のコールバック
  final VoidCallback onRetry;

  /// メモをタップした時のコールバック（任意、Desktop用）
  final void Function(AIMemo memo)? onMemoTap;

  const SharedFlashbackView({
    required this.flashbackData,
    required this.sessionState,
    required this.onRate,
    required this.onReset,
    required this.onComplete,
    required this.onRetry,
    super.key,
    this.onMemoTap,
  });

  @override
  Widget build(BuildContext context) {
    return flashbackData.when(
      loading: () => const _LoadingState(),
      error: (error, stack) => _ErrorState(error: error, onRetry: onRetry),
      data: (data) {
        if (data.items.isEmpty) {
          return const _EmptyState();
        }

        // セッション完了
        if (sessionState.currentIndex >= data.items.length ||
            sessionState.isCompleted) {
          return _CompletedState(onRestart: onReset);
        }

        return _FlashbackContent(
          data: data,
          session: sessionState,
          onRate: onRate,
          onComplete: onComplete,
          onMemoTap: onMemoTap,
        );
      },
    );
  }
}

/// フラッシュバックメインコンテンツ
class _FlashbackContent extends StatelessWidget {
  final DailyFlashbackData data;
  final FlashbackSessionState session;
  final void Function(String memoId, ReviewRating rating) onRate;
  final VoidCallback onComplete;
  final void Function(AIMemo memo)? onMemoTap;

  const _FlashbackContent({
    required this.data,
    required this.session,
    required this.onRate,
    required this.onComplete,
    this.onMemoTap,
  });

  @override
  Widget build(BuildContext context) {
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
              onRating: onRate,
              onMemoTap: onMemoTap,
              onComplete: () {
                onComplete();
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
