import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:synapse_ui/synapse_ui.dart'
    hide flashbackSessionProvider, FlashbackSessionNotifier;

import '../../../providers/memo_providers.dart';

/// Web版 フラッシュバックビュー（共通Viewをラップ）
class FlashbackView extends ConsumerWidget {
  const FlashbackView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final flashbackData = ref.watch(dailyFlashbackProvider);
    final sessionState = ref.watch(flashbackSessionProvider);

    return SharedFlashbackView(
      flashbackData: flashbackData,
      sessionState: sessionState,
      onRate: (memoId, rating) {
        ref.read(flashbackSessionProvider.notifier).rateCard(memoId, rating);
      },
      onReset: () {
        ref.read(flashbackSessionProvider.notifier).reset();
      },
      onComplete: () {
        ref.read(flashbackSessionProvider.notifier).markCompleted();
      },
      onRetry: () {
        ref.invalidate(dailyFlashbackProvider);
      },
    );
  }
}
