import 'dart:async';

import 'package:synapse_core/src/models/ai_memo.dart';
import 'package:synapse_core/src/models/memory_embedding.dart';
import 'package:synapse_core/src/models/memory_fact.dart';
import 'package:synapse_core/src/models/memory_link.dart';
import 'package:synapse_core/src/repositories/memory_embedding_repository.dart';
import 'package:synapse_core/src/repositories/memory_entity_repository.dart';
import 'package:synapse_core/src/repositories/memory_fact_repository.dart';
import 'package:synapse_core/src/repositories/memory_link_repository.dart';
import 'package:synapse_core/src/services/memory/memory_embedding_service.dart';
import 'package:synapse_core/src/services/memory/memory_extraction_service.dart';
import 'package:synapse_core/src/utils/logger/logging.dart';

/// メモリエージェントの処理結果
class MemoryProcessingResult {
  const MemoryProcessingResult({
    required this.memoId,
    required this.extractedFacts,
    required this.newLinks,
    required this.newEntities,
    required this.mergeResult,
    required this.durationMs,
  });

  /// 処理対象のメモID
  final String memoId;

  /// 抽出された事実
  final List<MemoryFact> extractedFacts;

  /// 作成されたリンク
  final List<MemoryLink> newLinks;

  /// 抽出されたエンティティ
  final List<MemoryEntity> newEntities;

  /// 既存事実との統合結果
  final FactMergeResult? mergeResult;

  /// 処理時間（ミリ秒）
  final int durationMs;

  /// 成功したかどうか
  bool get isSuccess => extractedFacts.isNotEmpty || newLinks.isNotEmpty;

  /// 統計情報
  Map<String, dynamic> toStats() => {
    'memoId': memoId,
    'factsCount': extractedFacts.length,
    'linksCount': newLinks.length,
    'entitiesCount': newEntities.length,
    'hasConflicts': mergeResult?.conflictingFacts.isNotEmpty ?? false,
    'durationMs': durationMs,
  };
}

/// セマンティック検索結果
class MemoryRetrievalResult {
  const MemoryRetrievalResult({
    required this.query,
    required this.relevantFacts,
    required this.relatedMemories,
    required this.durationMs,
  });

  /// 検索クエリ
  final String query;

  /// 関連する事実（類似度順）
  final List<MemorySearchResult> relevantFacts;

  /// 関連するメモID
  final Set<String> relatedMemories;

  /// 処理時間（ミリ秒）
  final int durationMs;
}

/// メモリエージェントサービスのインターフェース
///
/// メモからの事実抽出、埋め込み生成、リンク作成を統合管理する
/// オーケストレーターサービス。
abstract class MemoryAgentService {
  /// メモを処理し、事実・埋め込み・リンクを抽出・保存
  ///
  /// [memo] 処理対象のメモ
  /// [autoSave] true の場合、抽出結果を自動保存
  /// [forceReprocess] true の場合、既に処理済みのメモも再処理（既存事実を削除）
  Future<MemoryProcessingResult> processMemo(
    AIMemo memo, {
    bool autoSave = true,
    bool forceReprocess = false,
  });

  /// 複数のメモをバッチ処理
  ///
  /// [memos] 処理対象のメモリスト
  /// [onProgress] 進捗コールバック
  Future<List<MemoryProcessingResult>> processMemosBatch(
    List<AIMemo> memos, {
    void Function(int current, int total)? onProgress,
  });

  /// セマンティック検索で関連記憶を取得
  ///
  /// [query] 検索クエリ
  /// [limit] 最大結果数
  /// [threshold] 類似度閾値
  Future<MemoryRetrievalResult> retrieveRelevantMemories(
    String query, {
    int limit = 10,
    double threshold = 0.7,
  });

  /// ユーザーコンテキストを生成（プロンプト用）
  ///
  /// [query] ユーザーの質問
  /// [maxFacts] 含める最大事実数
  /// [includeRecentFacts] 最近の事実を含めるか
  Future<String> generateUserContext(
    String query, {
    int maxFacts = 10,
    bool includeRecentFacts = true,
  });

  /// メモリ統計を取得
  Future<MemoryStatistics> getStatistics();

  /// サービスが利用可能かどうか
  Future<bool> isAvailable();
}

/// メモリ統計
class MemoryStatistics {
  const MemoryStatistics({
    required this.totalFacts,
    required this.factsByCategory,
    required this.totalLinks,
    required this.totalEntities,
    required this.totalEmbeddings,
    required this.verifiedFacts,
    required this.archivedFacts,
  });

  final int totalFacts;
  final Map<FactCategory, int> factsByCategory;
  final int totalLinks;
  final int totalEntities;
  final int totalEmbeddings;
  final int verifiedFacts;
  final int archivedFacts;

  /// カバレッジ率（全メモのうちメモリ化された割合）
  double coverageRate(int totalMemos) =>
      totalMemos > 0 ? totalFacts / totalMemos : 0.0;
}

/// メモリエージェントサービスの実装
///
/// Mem0, LangGraph, Graphiti パターンを統合した
/// 世界最高水準のメモリ管理システム。
class MemoryAgentServiceImpl implements MemoryAgentService {
  MemoryAgentServiceImpl({
    required MemoryExtractionService extractionService,
    required MemoryEmbeddingService embeddingService,
    required MemoryFactRepository factRepository,
    required MemoryEmbeddingRepository embeddingRepository,
    required MemoryLinkRepository linkRepository,
    required MemoryEntityRepository entityRepository,
  }) : _extractionService = extractionService,
       _embeddingService = embeddingService,
       _factRepository = factRepository,
       _embeddingRepository = embeddingRepository,
       _linkRepository = linkRepository,
       _entityRepository = entityRepository {
    _logger.info('MemoryAgentService initialized');
  }

  final MemoryExtractionService _extractionService;
  final MemoryEmbeddingService _embeddingService;
  final MemoryFactRepository _factRepository;
  final MemoryEmbeddingRepository _embeddingRepository;
  final MemoryLinkRepository _linkRepository;
  final MemoryEntityRepository _entityRepository;

  static const _logger = Logger('MemoryAgentService');

  @override
  Future<MemoryProcessingResult> processMemo(
    AIMemo memo, {
    bool autoSave = true,
    bool forceReprocess = false,
  }) async {
    final stopwatch = Stopwatch()..start();

    _logger.info('Processing memo', data: {'memoId': memo.id});

    try {
      // 0. 既に処理済みかチェック（Mem0パターン: Source ID Check）
      final alreadyProcessed = await _factRepository.hasFactsFromSource(
        memo.id,
      );

      if (alreadyProcessed && !forceReprocess) {
        _logger.info(
          'Memo already processed, skipping',
          data: {'memoId': memo.id},
        );
        stopwatch.stop();
        return MemoryProcessingResult(
          memoId: memo.id,
          extractedFacts: [],
          newLinks: [],
          newEntities: [],
          mergeResult: null,
          durationMs: stopwatch.elapsedMilliseconds,
        );
      }

      // 既に処理済みで再処理する場合は既存の事実を削除
      if (alreadyProcessed && forceReprocess) {
        _logger.info(
          'Force reprocessing: deleting existing facts',
          data: {'memoId': memo.id},
        );
        await _factRepository.deleteBySourceMemoryId(memo.id);
      }

      // 1. メッセージから事実を抽出
      // AIMemo の messages は既に Message 型なので変換不要
      final extractedFacts = await _extractionService.extractFacts(
        memo.messages,
        sourceMemoryId: memo.id,
      );

      _logger.debug(
        'Facts extracted',
        data: {'count': extractedFacts.length, 'memoId': memo.id},
      );

      // 2. 既存事実との統合（Self-editing Memory）
      FactMergeResult? mergeResult;
      if (extractedFacts.isNotEmpty) {
        final existingFacts = await _factRepository.getActive();
        mergeResult = await _extractionService.mergeWithExisting(
          extractedFacts,
          existingFacts,
        );
      }

      // 3. 事実から埋め込みを生成
      final factsToSave = mergeResult?.addedFacts ?? extractedFacts;
      if (factsToSave.isNotEmpty && autoSave) {
        await _factRepository.saveAll(factsToSave);

        // 事実テキストから埋め込み生成
        final embeddingItems = factsToSave
            .map((f) => (memoryId: f.id, text: f.content))
            .toList();
        final embeddings = await _embeddingService.generateEmbeddingsBatch(
          embeddingItems,
        );
        await _embeddingRepository.saveAll(embeddings);

        _logger.debug(
          'Embeddings generated',
          data: {'count': embeddings.length},
        );
      }

      // 4. エンティティ抽出と保存
      final newEntities = await _extractEntities(factsToSave, memo.id);
      if (newEntities.isNotEmpty && autoSave) {
        await _entityRepository.saveAll(newEntities);
      }

      // 5. リンク作成（関連メモの検出）
      final newLinks = await _createLinks(memo.id, factsToSave);
      if (newLinks.isNotEmpty && autoSave) {
        await _linkRepository.saveAll(newLinks);
      }

      stopwatch.stop();

      final result = MemoryProcessingResult(
        memoId: memo.id,
        extractedFacts: factsToSave,
        newLinks: newLinks,
        newEntities: newEntities,
        mergeResult: mergeResult,
        durationMs: stopwatch.elapsedMilliseconds,
      );

      _logger.info('Memo processed successfully', data: result.toStats());

      return result;
    } catch (e, stackTrace) {
      stopwatch.stop();
      _logger.error(
        'Failed to process memo',
        error: e,
        stackTrace: stackTrace,
        data: {'memoId': memo.id},
      );

      return MemoryProcessingResult(
        memoId: memo.id,
        extractedFacts: [],
        newLinks: [],
        newEntities: [],
        mergeResult: null,
        durationMs: stopwatch.elapsedMilliseconds,
      );
    }
  }

  @override
  Future<List<MemoryProcessingResult>> processMemosBatch(
    List<AIMemo> memos, {
    void Function(int current, int total)? onProgress,
  }) async {
    _logger.info('Starting batch processing', data: {'count': memos.length});

    final results = <MemoryProcessingResult>[];

    for (var i = 0; i < memos.length; i++) {
      onProgress?.call(i + 1, memos.length);

      final result = await processMemo(memos[i]);
      results.add(result);

      // レート制限を避けるため少し待機
      if (i < memos.length - 1) {
        await Future<void>.delayed(const Duration(milliseconds: 500));
      }
    }

    final successCount = results.where((r) => r.isSuccess).length;
    _logger.info(
      'Batch processing completed',
      data: {'total': memos.length, 'success': successCount},
    );

    return results;
  }

  @override
  Future<MemoryRetrievalResult> retrieveRelevantMemories(
    String query, {
    int limit = 10,
    double threshold = 0.7,
  }) async {
    final stopwatch = Stopwatch()..start();

    _logger.debug('Retrieving memories', data: {'query': query});

    // 全埋め込みを取得してセマンティック検索
    final allEmbeddings = await _embeddingRepository.getAll();
    final searchResults = await _embeddingService.search(
      query,
      embeddings: allEmbeddings,
      limit: limit,
      threshold: threshold,
    );

    // 関連メモIDを収集
    final relatedMemories = searchResults.map((r) => r.memoryId).toSet();

    stopwatch.stop();

    return MemoryRetrievalResult(
      query: query,
      relevantFacts: searchResults,
      relatedMemories: relatedMemories,
      durationMs: stopwatch.elapsedMilliseconds,
    );
  }

  @override
  Future<String> generateUserContext(
    String query, {
    int maxFacts = 10,
    bool includeRecentFacts = true,
  }) async {
    final buffer = StringBuffer();
    buffer.writeln('## ユーザーについて知っていること');
    buffer.writeln();

    // 1. クエリに関連する事実を取得
    final retrieval = await retrieveRelevantMemories(
      query,
      limit: maxFacts ~/ 2,
      threshold: 0.6,
    );

    if (retrieval.relevantFacts.isNotEmpty) {
      buffer.writeln('### 関連する事実');
      for (final result in retrieval.relevantFacts) {
        // 事実の内容を取得
        final fact = await _factRepository.getById(result.memoryId);
        if (fact != null) {
          buffer.writeln('- ${fact.content}');
        }
      }
      buffer.writeln();
    }

    // 2. 最近アクセスされた事実を含める
    if (includeRecentFacts) {
      final recentFacts = await _factRepository.getActive();
      final recentSorted = recentFacts.toList()
        ..sort(
          (a, b) => (b.lastAccessedAt ?? b.createdAt).compareTo(
            a.lastAccessedAt ?? a.createdAt,
          ),
        );

      final recentToInclude = recentSorted.take(maxFacts ~/ 2).toList();

      if (recentToInclude.isNotEmpty) {
        buffer.writeln('### 最近の記憶');
        for (final fact in recentToInclude) {
          buffer.writeln('- ${fact.content}');
        }
        buffer.writeln();
      }
    }

    // 3. 重要な事実（高スコア）を含める
    final importantFacts = await _factRepository.getVerified();
    final topImportant = importantFacts
        .where((f) => f.importanceScore >= 0.8)
        .take(3)
        .toList();

    if (topImportant.isNotEmpty) {
      buffer.writeln('### 重要な事実');
      for (final fact in topImportant) {
        buffer.writeln('- ${fact.content}');
      }
    }

    return buffer.toString();
  }

  @override
  Future<MemoryStatistics> getStatistics() async {
    final factCount = await _factRepository.getCount();
    final factsByCategory = await _factRepository.getCountByCategory();
    final linkCount = await _linkRepository.getCount();
    final entityCount = await _entityRepository.getCount();
    final embeddingCount = await _embeddingRepository.getCount();

    final verifiedFacts = await _factRepository.getVerified();
    final activeFacts = await _factRepository.getActive();
    final allFacts = await _factRepository.getAll();
    final archivedCount = allFacts.length - activeFacts.length;

    return MemoryStatistics(
      totalFacts: factCount,
      factsByCategory: factsByCategory,
      totalLinks: linkCount,
      totalEntities: entityCount,
      totalEmbeddings: embeddingCount,
      verifiedFacts: verifiedFacts.length,
      archivedFacts: archivedCount,
    );
  }

  @override
  Future<bool> isAvailable() async {
    try {
      final extractionAvailable = await _extractionService.isAvailable();
      final embeddingAvailable = await _embeddingService.isAvailable();
      return extractionAvailable && embeddingAvailable;
    } catch (e) {
      _logger.warning('Service availability check failed', data: {'error': e});
      return false;
    }
  }

  // ===== プライベートメソッド =====

  /// 事実からエンティティを抽出（簡略化版）
  ///
  /// 現在は空のリストを返す。将来的にはAIベースのエンティティ抽出を実装予定。
  /// TODO: Gemini API を使ってエンティティ抽出を実装
  Future<List<MemoryEntity>> _extractEntities(
    List<MemoryFact> facts,
    String memoId,
  ) async {
    // 現時点ではエンティティ抽出はスキップ
    // 将来的にはAIベースの固有表現抽出を実装
    return [];
  }

  /// 関連メモとのリンクを作成（カテゴリベース）
  ///
  /// 同じカテゴリの事実を持つメモ間にリンクを作成する。
  Future<List<MemoryLink>> _createLinks(
    String currentMemoId,
    List<MemoryFact> facts,
  ) async {
    final links = <MemoryLink>[];
    final now = DateTime.now();

    if (facts.isEmpty) return links;

    // 現在の事実のカテゴリを取得
    final currentCategories = facts.map((f) => f.category).toSet();

    // 既存事実と比較して関連リンクを作成
    final existingFacts = await _factRepository.getActive();
    final existingMemoIds = existingFacts
        .map((f) => f.sourceMemoryId)
        .where((id) => id != null && id != currentMemoId)
        .cast<String>()
        .toSet();

    for (final targetMemoId in existingMemoIds) {
      // ターゲットメモの事実のカテゴリを取得
      final targetFacts = existingFacts
          .where((f) => f.sourceMemoryId == targetMemoId)
          .toList();
      final targetCategories = targetFacts.map((f) => f.category).toSet();

      // 共有カテゴリを計算
      final sharedCategories = currentCategories.intersection(targetCategories);

      if (sharedCategories.isNotEmpty) {
        // 既存リンクがあるか確認
        final existingLink = await _linkRepository.getLinkBetween(
          currentMemoId,
          targetMemoId,
        );

        if (existingLink == null) {
          final link = MemoryLink(
            id: 'link_${now.millisecondsSinceEpoch}_${links.length}',
            sourceMemoryId: currentMemoId,
            targetMemoryId: targetMemoId,
            relationType: LinkRelationType.relatedTopic,
            strength: _calculateLinkStrength(sharedCategories.length),
            sharedEntities: sharedCategories.map((c) => c.name).toList(),
            createdAt: now,
          );
          links.add(link);
        }
      }
    }

    return links;
  }

  /// リンク強度を計算
  double _calculateLinkStrength(int sharedCount) {
    // 共有カテゴリ数に基づいて強度を計算
    // 1個: 0.3, 2個: 0.5, 3個: 0.7, 4個以上: 0.9
    if (sharedCount >= 4) return 0.9;
    if (sharedCount >= 3) return 0.7;
    if (sharedCount >= 2) return 0.5;
    return 0.3;
  }
}
