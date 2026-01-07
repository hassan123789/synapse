import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:synapse_core/synapse_core.dart';
import 'package:synapse_ui/src/models/memory_processing_state.dart';

/// Abstract database interface for AI providers
/// This allows each app to provide its own database implementation.
abstract class AIDatabaseInterface {
  Future<List<AIMemo>> getAllMemos();
  Future<void> upsertMemo(AIMemo memo);
}

// ============================================================================
// Storage Keys
// ============================================================================

const _kAiProviderKey = 'ai_provider';
const _kAiApiKey = 'ai_api_key';
const _kAiModelKey = 'ai_model';
const _kAutoSummarizeKey = 'auto_summarize_enabled';
const _kAutoMemoryCreationKey = 'auto_memory_creation_enabled';

// ============================================================================
// Secure Storage
// ============================================================================

const _secureStorage = FlutterSecureStorage();

// ============================================================================
// AI Provider State
// ============================================================================

/// AI プロバイダーの設定状態
class AIConfigState {
  const AIConfigState({
    this.provider = AIProvider.gemini,
    this.apiKey,
    this.model,
    this.autoSummarize = true,
    this.autoMemoryCreation = false,
    this.isLoading = false,
    this.error,
  });

  final AIProvider provider;
  final String? apiKey;
  final String? model;
  final bool autoSummarize;

  /// インポート時に自動でメモリ（事実・エンティティ）を作成するか
  final bool autoMemoryCreation;
  final bool isLoading;
  final String? error;

  bool get hasApiKey => apiKey != null && apiKey!.isNotEmpty;

  AIConfigState copyWith({
    AIProvider? provider,
    String? apiKey,
    String? model,
    bool? autoSummarize,
    bool? autoMemoryCreation,
    bool? isLoading,
    String? error,
  }) {
    return AIConfigState(
      provider: provider ?? this.provider,
      apiKey: apiKey ?? this.apiKey,
      model: model ?? this.model,
      autoSummarize: autoSummarize ?? this.autoSummarize,
      autoMemoryCreation: autoMemoryCreation ?? this.autoMemoryCreation,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

// ============================================================================
// AI Config Notifier
// ============================================================================

class AIConfigNotifier extends Notifier<AIConfigState> {
  static const _logger = Logger('AIConfigNotifier');

  @override
  AIConfigState build() {
    _loadConfig();
    return const AIConfigState(isLoading: true);
  }

  Future<void> _loadConfig() async {
    try {
      final providerStr = await _secureStorage.read(key: _kAiProviderKey);
      final apiKey = await _secureStorage.read(key: _kAiApiKey);
      final model = await _secureStorage.read(key: _kAiModelKey);
      final autoSummarizeStr = await _secureStorage.read(
        key: _kAutoSummarizeKey,
      );
      final autoMemoryCreationStr = await _secureStorage.read(
        key: _kAutoMemoryCreationKey,
      );

      final provider = providerStr != null
          ? AIProvider.values.firstWhere(
              (p) => p.name == providerStr,
              orElse: () => AIProvider.gemini,
            )
          : AIProvider.gemini;

      final autoSummarize = autoSummarizeStr != 'false';
      final autoMemoryCreation = autoMemoryCreationStr == 'true';

      state = AIConfigState(
        provider: provider,
        apiKey: apiKey,
        model: model,
        autoSummarize: autoSummarize,
        autoMemoryCreation: autoMemoryCreation,
      );

      _logger.info(
        'AI config loaded',
        data: {
          'provider': provider.name,
          'hasApiKey': apiKey != null && apiKey.isNotEmpty,
          'autoSummarize': autoSummarize,
          'autoMemoryCreation': autoMemoryCreation,
        },
      );
    } catch (e, stackTrace) {
      _logger.error(
        'Failed to load AI config',
        error: e,
        stackTrace: stackTrace,
      );
      state = AIConfigState(error: e.toString());
    }
  }

  Future<void> setProvider(AIProvider provider) async {
    await _secureStorage.write(key: _kAiProviderKey, value: provider.name);
    state = state.copyWith(provider: provider);
    _logger.info('AI provider changed', data: {'provider': provider.name});
  }

  Future<void> setApiKey(String apiKey) async {
    await _secureStorage.write(key: _kAiApiKey, value: apiKey);
    state = state.copyWith(apiKey: apiKey);
    _logger.info('API key saved', data: {'length': apiKey.length});
  }

  Future<void> setModel(String? model) async {
    if (model != null) {
      await _secureStorage.write(key: _kAiModelKey, value: model);
    } else {
      await _secureStorage.delete(key: _kAiModelKey);
    }
    state = state.copyWith(model: model);
  }

  Future<void> setAutoSummarize({required bool enabled}) async {
    await _secureStorage.write(
      key: _kAutoSummarizeKey,
      value: enabled.toString(),
    );
    state = state.copyWith(autoSummarize: enabled);
    _logger.info('Auto summarize changed', data: {'enabled': enabled});
  }

  /// 自動メモリ作成の有効/無効を設定
  Future<void> setAutoMemoryCreation({required bool enabled}) async {
    await _secureStorage.write(
      key: _kAutoMemoryCreationKey,
      value: enabled.toString(),
    );
    state = state.copyWith(autoMemoryCreation: enabled);
    _logger.info('Auto memory creation changed', data: {'enabled': enabled});
  }

  Future<void> clearApiKey() async {
    await _secureStorage.delete(key: _kAiApiKey);
    state = state.copyWith();
    _logger.info('API key cleared');
  }

  Future<bool> testConnection() async {
    if (!state.hasApiKey) return false;

    state = state.copyWith(isLoading: true);

    try {
      // 循環依存を避けるため、直接サービスを作成
      final service = GeminiSummarizationService(
        apiKey: state.apiKey!,
        model: state.model ?? 'gemini-3-flash-preview',
      );

      final result = await service.testConnection();
      state = state.copyWith(
        isLoading: false,
        error: result ? null : '接続テストに失敗しました',
      );
      return result;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }
}

// ============================================================================
// Providers
// ============================================================================

/// AI設定のプロバイダー
final aiConfigProvider = NotifierProvider<AIConfigNotifier, AIConfigState>(
  AIConfigNotifier.new,
);

/// 要約サービスのプロバイダー
final summarizationServiceProvider = Provider<SummarizationService?>((ref) {
  final config = ref.watch(aiConfigProvider);

  if (!config.hasApiKey) return null;

  // 現在は Gemini のみサポート
  return GeminiSummarizationService(
    apiKey: config.apiKey!,
    model: config.model ?? 'gemini-3-flash-preview',
  );
});

// ============================================================================
// Memory Agent Services
// ============================================================================

/// メモリ抽出サービスのプロバイダー
/// APIキーがない場合は null を返す
final memoryExtractionServiceProvider = Provider<MemoryExtractionService?>((
  ref,
) {
  final config = ref.watch(aiConfigProvider);

  if (!config.hasApiKey) return null;

  return GeminiMemoryExtractionService(
    apiKey: config.apiKey!,
    model: config.model ?? 'gemini-3-flash-preview',
  );
});

/// メモリ埋め込みサービスのプロバイダー
/// APIキーがない場合は null を返す
final memoryEmbeddingServiceProvider = Provider<MemoryEmbeddingService?>((ref) {
  final config = ref.watch(aiConfigProvider);

  if (!config.hasApiKey) return null;

  return GeminiMemoryEmbeddingService(
    apiKey: config.apiKey!,
  );
});

// ============================================================================
// Memory Repository Providers (must be overridden by each app)
// ============================================================================

/// MemoryFact Repository - must be overridden by each app
final memoryFactRepoProvider = Provider<MemoryFactRepository>((ref) {
  throw UnimplementedError(
    "memoryFactRepoProvider must be overridden in the app's ProviderScope",
  );
});

/// MemoryEmbedding Repository - must be overridden by each app
final memoryEmbeddingRepoProvider = Provider<MemoryEmbeddingRepository>((ref) {
  throw UnimplementedError(
    "memoryEmbeddingRepoProvider must be overridden in the app's ProviderScope",
  );
});

/// MemoryLink Repository - must be overridden by each app
final memoryLinkRepoProvider = Provider<MemoryLinkRepository>((ref) {
  throw UnimplementedError(
    "memoryLinkRepoProvider must be overridden in the app's ProviderScope",
  );
});

/// MemoryEntity Repository - must be overridden by each app
final memoryEntityRepoProvider = Provider<MemoryEntityRepository>((ref) {
  throw UnimplementedError(
    "memoryEntityRepoProvider must be overridden in the app's ProviderScope",
  );
});

/// メモに関連するファクトを取得するProvider（共通）
// ignore: specify_nonobvious_property_types
final relatedFactsProvider = FutureProvider.family<List<MemoryFact>, String>((
  ref,
  memoId,
) async {
  final factRepo = ref.watch(memoryFactRepoProvider);
  return factRepo.getBySourceMemoryId(memoId);
});

// ============================================================================
// Memory Agent Service
// ============================================================================

/// メモリエージェントサービスのプロバイダー
/// APIキーとリポジトリが設定されている場合にのみ利用可能
final memoryAgentServiceProvider = Provider<MemoryAgentService?>((ref) {
  final extractionService = ref.watch(memoryExtractionServiceProvider);
  final embeddingService = ref.watch(memoryEmbeddingServiceProvider);

  if (extractionService == null || embeddingService == null) return null;

  try {
    final factRepo = ref.watch(memoryFactRepoProvider);
    final embeddingRepo = ref.watch(memoryEmbeddingRepoProvider);
    final linkRepo = ref.watch(memoryLinkRepoProvider);
    final entityRepo = ref.watch(memoryEntityRepoProvider);

    return MemoryAgentServiceImpl(
      extractionService: extractionService,
      embeddingService: embeddingService,
      factRepository: factRepo,
      embeddingRepository: embeddingRepo,
      linkRepository: linkRepo,
      entityRepository: entityRepo,
    );
  } catch (e) {
    // Repository が override されていない場合
    return null;
  }
});

/// メモリ統計のプロバイダー
final memoryStatisticsProvider = FutureProvider<MemoryStatistics?>((ref) async {
  final service = ref.watch(memoryAgentServiceProvider);
  if (service == null) return null;
  return service.getStatistics();
});

// ============================================================================
// Memory Processing State
// ============================================================================

/// メモリ処理状態を管理するNotifier
class MemoryProcessingNotifier extends Notifier<MemoryProcessingState> {
  static const _logger = Logger('MemoryProcessingNotifier');

  @override
  MemoryProcessingState build() {
    return const MemoryProcessingState.idle();
  }

  /// 処理開始
  void startProcessing(String memoId) {
    state = MemoryProcessingState.processing(
      currentMemoId: memoId,
      currentStep: MemoryProcessingStep.extracting,
    );
    _logger.debug('Memory processing started', data: {'memoId': memoId});
  }

  /// ステップ更新
  void updateStep(MemoryProcessingStep step, {double? progress}) {
    state = state.copyWith(
      currentStep: step,
      progress: progress ?? step.progressHint,
    );
  }

  /// 処理完了
  void complete({int factsExtracted = 0, int linksCreated = 0}) {
    state = MemoryProcessingState(
      currentMemoId: state.currentMemoId,
      currentStep: MemoryProcessingStep.completed,
      progress: 1,
      factsExtracted: factsExtracted,
      linksCreated: linksCreated,
    );
    _logger.info(
      'Memory processing completed',
      data: {
        'memoId': state.currentMemoId,
        'factsExtracted': factsExtracted,
        'linksCreated': linksCreated,
      },
    );
  }

  /// エラー発生
  void setError(String message) {
    state = state.copyWith(
      isProcessing: false,
      currentStep: MemoryProcessingStep.error,
      errorMessage: message,
    );
    _logger.error('Memory processing error', data: {'message': message});
  }

  /// リセット
  void reset() {
    state = const MemoryProcessingState.idle();
  }
}

/// メモリ処理状態のプロバイダー
final memoryProcessingProvider =
    NotifierProvider<MemoryProcessingNotifier, MemoryProcessingState>(
      MemoryProcessingNotifier.new,
    );

/// Database provider - must be overridden by each app
/// Each app provides its own database implementation via ProviderScope.
final aiDatabaseProvider = Provider<AIDatabaseInterface>((ref) {
  throw UnimplementedError(
    "aiDatabaseProvider must be overridden in the app's ProviderScope",
  );
});

/// 未要約メモ数のプロバイダー
final unsummarizedMemoCountProvider = FutureProvider<int>((ref) async {
  final db = ref.watch(aiDatabaseProvider);
  final allMemos = await db.getAllMemos();
  return allMemos.where((m) => !m.isSummaryGenerated).length;
});

// ============================================================================
// Batch Summarization
// ============================================================================

/// 一括要約の状態を管理する Notifier
class BatchSummarizationProgressNotifier
    extends Notifier<BatchSummarizationProgress> {
  @override
  BatchSummarizationProgress build() {
    return const BatchSummarizationProgress();
  }

  void update(BatchSummarizationProgress progress) {
    state = progress;
  }

  void reset() {
    state = const BatchSummarizationProgress();
  }
}

/// 一括要約の状態
final batchSummarizationProgressProvider =
    NotifierProvider<
      BatchSummarizationProgressNotifier,
      BatchSummarizationProgress
    >(BatchSummarizationProgressNotifier.new);

/// 一括要約を実行するサービス
class BatchSummarizationNotifier extends AsyncNotifier<void> {
  static const _logger = Logger(
    'BatchSummarizationNotifier',
  );

  @override
  Future<void> build() async {}

  Future<int> summarizeUnsummarized() async {
    final service = ref.read(summarizationServiceProvider);
    if (service == null) {
      throw Exception('要約サービスが利用できません');
    }

    final db = ref.read(aiDatabaseProvider);
    final allMemos = await db.getAllMemos();
    final unsummarized = allMemos.where((m) => !m.isSummaryGenerated).toList();

    if (unsummarized.isEmpty) {
      _logger.info('No unsummarized memos found');
      return 0;
    }

    return _summarizeMemos(unsummarized, service, db);
  }

  /// 全メモを再要約（既に要約済みも含む）
  Future<int> summarizeAll() async {
    final service = ref.read(summarizationServiceProvider);
    if (service == null) {
      throw Exception('要約サービスが利用できません');
    }

    final db = ref.read(aiDatabaseProvider);
    final allMemos = await db.getAllMemos();

    if (allMemos.isEmpty) {
      _logger.info('No memos found');
      return 0;
    }

    // キャッシュをクリア（再要約なので新しく生成する）
    if (service is GeminiSummarizationService) {
      service.clearCache();
    }

    return _summarizeMemos(allMemos, service, db);
  }

  /// メモリストを要約する共通処理
  Future<int> _summarizeMemos(
    List<AIMemo> memos,
    SummarizationService service,
    AIDatabaseInterface db,
  ) async {
    _logger.info('Starting batch summarization', data: {'count': memos.length});

    var successCount = 0;

    // 各メモを順番に要約
    for (var i = 0; i < memos.length; i++) {
      final memo = memos[i];

      ref
          .read(batchSummarizationProgressProvider.notifier)
          .update(
            BatchSummarizationProgress(
              state: SummarizationState.summarizing,
              current: i,
              total: memos.length,
              currentMemoTitle: memo.title,
            ),
          );

      try {
        final result = await service.summarize(memo);
        final updatedMemo = memo.copyWith(
          title: result.title,
          summary: result.summary,
          isSummaryGenerated: true,
          summaryGeneratedAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        await db.upsertMemo(updatedMemo);
        successCount++;

        _logger.debug(
          'Memo summarized',
          data: {'memoId': memo.id, 'newTitle': result.title},
        );
      } catch (e) {
        _logger.warning(
          'Failed to summarize memo',
          data: {'memoId': memo.id, 'error': e.toString()},
        );
        // エラーでも続行
      }

      // レート制限を避けるため少し待機
      if (i < memos.length - 1) {
        await Future<void>.delayed(const Duration(milliseconds: 500));
      }
    }

    ref
        .read(batchSummarizationProgressProvider.notifier)
        .update(
          BatchSummarizationProgress(
            state: SummarizationState.completed,
            current: memos.length,
            total: memos.length,
          ),
        );

    // Provider を更新
    ref.invalidate(unsummarizedMemoCountProvider);

    _logger.info(
      'Batch summarization completed',
      data: {'successCount': successCount, 'total': memos.length},
    );

    return successCount;
  }

  Future<SummarizationResult?> summarizeSingle(AIMemo memo) async {
    final service = ref.read(summarizationServiceProvider);
    if (service == null) {
      throw Exception('要約サービスが利用できません');
    }

    _logger.info('Summarizing single memo', data: {'memoId': memo.id});

    try {
      final result = await service.summarize(memo);
      final db = ref.read(aiDatabaseProvider);

      final updatedMemo = memo.copyWith(
        title: result.title,
        summary: result.summary,
        isSummaryGenerated: true,
        summaryGeneratedAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await db.upsertMemo(updatedMemo);
      ref.invalidate(unsummarizedMemoCountProvider);

      _logger.info(
        'Single memo summarization completed',
        data: {
          'memoId': memo.id,
          'newTitle': result.title,
          'durationMs': result.durationMs,
        },
      );

      return result;
    } catch (e, stackTrace) {
      _logger.error(
        'Failed to summarize memo',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }
}

final batchSummarizationProvider =
    AsyncNotifierProvider<BatchSummarizationNotifier, void>(
      BatchSummarizationNotifier.new,
    );

// ============================================================================
// Unified Memo Processing (Summarization + Memory Agent)
// ============================================================================

/// 統合メモ処理を実行するサービス
///
/// 要約とメモリ抽出を組み合わせて実行し、
/// [memoryProcessingProvider] の状態を自動更新する。
class UnifiedMemoProcessingNotifier extends AsyncNotifier<void> {
  static const _logger = Logger('UnifiedMemoProcessingNotifier');

  @override
  Future<void> build() async {}

  /// 単一メモを処理（要約 + メモリ抽出）
  ///
  /// [memo] 処理対象のメモ
  /// [skipSummary] 要約をスキップ（既に要約済みの場合など）
  /// [skipMemory] メモリ抽出をスキップ
  Future<void> processMemo(
    AIMemo memo, {
    bool skipSummary = false,
    bool skipMemory = false,
  }) async {
    final memoryNotifier = ref.read(memoryProcessingProvider.notifier);

    try {
      memoryNotifier.startProcessing(memo.id);

      // 1. 要約処理
      if (!skipSummary && !memo.isSummaryGenerated) {
        memoryNotifier.updateStep(
          MemoryProcessingStep.extracting,
          progress: 0.1,
        );

        final summarizationNotifier = ref.read(
          batchSummarizationProvider.notifier,
        );
        await summarizationNotifier.summarizeSingle(memo);
      }

      // 2. メモリエージェント処理
      if (!skipMemory) {
        final memoryAgent = ref.read(memoryAgentServiceProvider);
        if (memoryAgent != null) {
          memoryNotifier.updateStep(
            MemoryProcessingStep.extracting,
            progress: 0.3,
          );
          final result = await memoryAgent.processMemo(memo);

          memoryNotifier.updateStep(
            MemoryProcessingStep.embedding,
            progress: 0.6,
          );
          // 埋め込みは processMemo 内で処理済み

          memoryNotifier.updateStep(
            MemoryProcessingStep.linking,
            progress: 0.9,
          );
          // リンクも processMemo 内で処理済み

          memoryNotifier.complete(
            factsExtracted: result.extractedFacts.length,
            linksCreated: result.newLinks.length,
          );

          _logger.info(
            'Memo processed',
            data: {
              'memoId': memo.id,
              'facts': result.extractedFacts.length,
              'links': result.newLinks.length,
            },
          );
        } else {
          // メモリエージェントが利用不可の場合はそのまま完了
          memoryNotifier.complete();
        }
      } else {
        memoryNotifier.complete();
      }

      // 統計を更新
      ref.invalidate(memoryStatisticsProvider);
    } catch (e, stackTrace) {
      _logger.error('Failed to process memo', error: e, stackTrace: stackTrace);
      memoryNotifier.setError(e.toString());
      rethrow;
    }
  }

  /// 複数メモをバッチ処理
  Future<int> processMemosBatch(
    List<AIMemo> memos, {
    bool skipSummary = false,
    bool skipMemory = false,
  }) async {
    var successCount = 0;

    for (final memo in memos) {
      try {
        await processMemo(
          memo,
          skipSummary: skipSummary,
          skipMemory: skipMemory,
        );
        successCount++;

        // レート制限を避けるため待機
        await Future<void>.delayed(const Duration(milliseconds: 300));
      } catch (e) {
        // 個別エラーは続行
        _logger.warning(
          'Memo processing failed, continuing',
          data: {'memoId': memo.id, 'error': e.toString()},
        );
      }
    }

    // 最終状態をリセット
    ref.read(memoryProcessingProvider.notifier).reset();
    ref.invalidate(memoryStatisticsProvider);

    return successCount;
  }
}

/// 統合メモ処理のプロバイダー
final unifiedMemoProcessingProvider =
    AsyncNotifierProvider<UnifiedMemoProcessingNotifier, void>(
      UnifiedMemoProcessingNotifier.new,
    );
