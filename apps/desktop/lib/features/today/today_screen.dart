import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:synapse_ui/synapse_ui.dart';

import '../memo_detail/memo_detail_screen.dart';

/// Desktop版 Today ダッシュボード
///
/// SharedTodayScreen を使用してプラットフォーム固有の
/// ナビゲーションを注入
class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final memosAsync = ref.watch(memosStreamProvider);
    final flashbackAsync = ref.watch(dailyFlashbackProvider);

    return memosAsync.when(
      loading: () => SharedTodayScreen(
        memos: const [],
        flashbackItemCount: 0,
        isLoading: true,
        onStartFlashback: () {},
        onMemoTap: (_) {},
      ),
      error: (error, stack) => SharedTodayScreen(
        memos: const [],
        flashbackItemCount: 0,
        error: error,
        onStartFlashback: () {},
        onMemoTap: (_) {},
      ),
      data: (memos) {
        final flashbackCount = flashbackAsync.value?.items.length ?? 0;
        final memoryStats = ref.watch(memoryStatisticsProvider).value;

        return SharedTodayScreen(
          memos: memos,
          flashbackItemCount: flashbackCount,
          memoryStatistics: memoryStats,
          onMemoryStatisticsTap: () {
            // Memory Settings 画面へ遷移
            ref
                .read(homeDestinationProvider.notifier)
                .set(HomeDestination.memory);
          },
          onStartFlashback: () {
            ref
                .read(homeDestinationProvider.notifier)
                .set(HomeDestination.flashback);
          },
          onMemoTap: (memo) {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => MemoDetailScreen(memo: memo)),
            );
          },
        );
      },
    );
  }
}
