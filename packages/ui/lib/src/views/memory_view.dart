import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:synapse_core/synapse_core.dart';

import 'package:synapse_ui/src/providers/ai_providers.dart';
import 'package:synapse_ui/src/views/memory_settings_screen.dart';

/// UI層のLogger
final _logger = Logger.ui('MemoryView');

/// 全ファクトを監視するProvider
final allFactsStreamProvider = StreamProvider<List<MemoryFact>>((ref) {
  final factRepo = ref.watch(memoryFactRepoProvider);
  return factRepo.watchAll();
});

/// 共通 Memory 画面
///
/// MemorySettingsScreen を使用してユーザーの
/// 蓄積された知識（Facts）を管理。
/// Desktop/Web 両方で共有。
class MemoryView extends ConsumerWidget {
  /// ソースメモタップ時のコールバック
  /// sourceMemoryId を受け取り、該当メモの詳細画面へ遷移する
  final void Function(String memoId)? onSourceMemoTap;

  const MemoryView({super.key, this.onSourceMemoTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final factsAsync = ref.watch(allFactsStreamProvider);
    final statsAsync = ref.watch(memoryStatisticsProvider);

    return factsAsync.when(
      loading: () => MemorySettingsScreen(
        facts: const [],
        isLoading: true,
        statistics: statsAsync.value,
      ),
      error: (error, stack) {
        _logger.error(
          'Failed to load facts',
          data: {'error': error.toString()},
        );
        return Scaffold(
          appBar: AppBar(title: const Text('Memory')),
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 48,
                  color: Theme.of(context).colorScheme.error,
                ),
                const SizedBox(height: 16),
                Text('読み込みエラー: $error'),
              ],
            ),
          ),
        );
      },
      data: (facts) {
        return MemorySettingsScreen(
          facts: facts,
          statistics: statsAsync.value,
          onVerifyFact: (fact, {required bool isVerified}) async {
            _logger.info(
              'Verifying fact',
              data: {'factId': fact.id, 'isVerified': isVerified},
            );
            final factRepo = ref.read(memoryFactRepoProvider);
            await factRepo.updateVerified(fact.id, isVerified: isVerified);
            ref.invalidate(allFactsStreamProvider);
            ref.invalidate(memoryStatisticsProvider);
          },
          onDeleteFact: (fact) async {
            _logger.info('Deleting fact', data: {'factId': fact.id});
            final factRepo = ref.read(memoryFactRepoProvider);
            await factRepo.delete(fact.id);
            ref.invalidate(allFactsStreamProvider);
            ref.invalidate(memoryStatisticsProvider);

            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('知識を削除しました'),
                  duration: Duration(seconds: 2),
                ),
              );
            }
          },
          onArchiveFact: (fact, {required bool isArchived}) async {
            _logger.info(
              'Archiving fact',
              data: {'factId': fact.id, 'isArchived': isArchived},
            );
            final factRepo = ref.read(memoryFactRepoProvider);
            await factRepo.updateArchived(fact.id, isArchived: isArchived);
            ref.invalidate(allFactsStreamProvider);
          },
          onFactTap: (fact) {
            _logger.debug('Fact tapped', data: {'factId': fact.id});
            // ソースメモへ遷移
            if (fact.sourceMemoryId != null && onSourceMemoTap != null) {
              onSourceMemoTap!(fact.sourceMemoryId!);
            }
          },
        );
      },
    );
  }
}
