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

/// 未処理メモ数を取得するProvider
final unprocessedMemoCountProvider = FutureProvider<int>((ref) async {
  final db = ref.watch(aiDatabaseProvider);
  final allMemos = await db.getAllMemos();
  final factRepo = ref.watch(memoryFactRepoProvider);

  // ファクトが抽出されているメモIDを取得
  final allFacts = await factRepo.getAll();
  final processedMemoIds = allFacts
      .map((f) => f.sourceMemoryId)
      .whereType<String>()
      .toSet();

  // 未処理メモ数
  return allMemos.where((m) => !processedMemoIds.contains(m.id)).length;
});

/// メモリ分析状態
class MemoryAnalysisState {
  final bool isAnalyzing;
  final double progress;
  final int totalMemos;
  final int processedMemos;
  final String? error;

  const MemoryAnalysisState({
    this.isAnalyzing = false,
    this.progress = 0.0,
    this.totalMemos = 0,
    this.processedMemos = 0,
    this.error,
  });

  MemoryAnalysisState copyWith({
    bool? isAnalyzing,
    double? progress,
    int? totalMemos,
    int? processedMemos,
    String? error,
  }) {
    return MemoryAnalysisState(
      isAnalyzing: isAnalyzing ?? this.isAnalyzing,
      progress: progress ?? this.progress,
      totalMemos: totalMemos ?? this.totalMemos,
      processedMemos: processedMemos ?? this.processedMemos,
      error: error,
    );
  }
}

/// メモリ分析状態のNotifier
class MemoryAnalysisNotifier extends Notifier<MemoryAnalysisState> {
  @override
  MemoryAnalysisState build() => const MemoryAnalysisState();

  void start(int totalMemos) {
    state = MemoryAnalysisState(
      isAnalyzing: true,
      totalMemos: totalMemos,
    );
  }

  void updateProgress(int processedMemos) {
    final progress = state.totalMemos > 0
        ? processedMemos / state.totalMemos
        : 0.0;
    state = state.copyWith(
      processedMemos: processedMemos,
      progress: progress,
    );
  }

  void complete() {
    state = state.copyWith(isAnalyzing: false, progress: 1);
  }

  void setError(String error) {
    state = state.copyWith(isAnalyzing: false, error: error);
  }

  void reset() {
    state = const MemoryAnalysisState();
  }
}

final memoryAnalysisProvider =
    NotifierProvider<MemoryAnalysisNotifier, MemoryAnalysisState>(
      MemoryAnalysisNotifier.new,
    );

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

  Future<void> _startAnalysis(WidgetRef ref, BuildContext context) async {
    final db = ref.read(aiDatabaseProvider);
    final factRepo = ref.read(memoryFactRepoProvider);
    final analysisNotifier = ref.read(memoryAnalysisProvider.notifier);

    try {
      // 未処理メモを取得
      final allMemos = await db.getAllMemos();
      final allFacts = await factRepo.getAll();
      final processedMemoIds = allFacts
          .map((f) => f.sourceMemoryId)
          .whereType<String>()
          .toSet();

      final unprocessedMemos = allMemos
          .where((m) => !processedMemoIds.contains(m.id))
          .toList();

      if (unprocessedMemos.isEmpty) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('すべてのメモは処理済みです')),
          );
        }
        return;
      }

      _logger.info(
        'Starting memory analysis',
        data: {'memoCount': unprocessedMemos.length},
      );

      analysisNotifier.start(unprocessedMemos.length);

      // UnifiedMemoProcessingNotifier を使用してバッチ処理
      final processor = ref.read(unifiedMemoProcessingProvider.notifier);
      var processedCount = 0;

      for (final memo in unprocessedMemos) {
        try {
          await processor.processMemo(
            memo,
            skipSummary: true, // サマリーは既存の処理で行われている
          );
          processedCount++;
          analysisNotifier.updateProgress(processedCount);

          // レート制限を避けるため待機
          await Future<void>.delayed(const Duration(milliseconds: 500));
        } catch (e) {
          _logger.warning(
            'Failed to process memo, continuing',
            data: {'memoId': memo.id, 'error': e.toString()},
          );
        }
      }

      analysisNotifier.complete();
      ref.invalidate(allFactsStreamProvider);
      ref.invalidate(memoryStatisticsProvider);
      ref.invalidate(unprocessedMemoCountProvider);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$processedCount 件のメモを分析しました'),
            backgroundColor: Colors.green,
          ),
        );
      }

      _logger.info(
        'Memory analysis completed',
        data: {'processedCount': processedCount},
      );
    } catch (e, stackTrace) {
      _logger.error(
        'Memory analysis failed',
        error: e,
        stackTrace: stackTrace,
      );
      analysisNotifier.setError(e.toString());

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('分析エラー: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final factsAsync = ref.watch(allFactsStreamProvider);
    final statsAsync = ref.watch(memoryStatisticsProvider);
    final unprocessedCountAsync = ref.watch(unprocessedMemoCountProvider);
    final analysisState = ref.watch(memoryAnalysisProvider);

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
        final unprocessedCount = unprocessedCountAsync.value ?? 0;

        return MemorySettingsScreen(
          facts: facts,
          statistics: statsAsync.value,
          isAnalyzing: analysisState.isAnalyzing,
          analysisProgress: analysisState.progress,
          totalMemosToAnalyze: unprocessedCount > 0 ? unprocessedCount : null,
          onStartAnalysis: unprocessedCount > 0
              ? () => _startAnalysis(ref, context)
              : null,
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
