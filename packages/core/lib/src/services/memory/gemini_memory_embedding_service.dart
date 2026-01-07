import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;
import 'package:synapse_core/src/models/memory_embedding.dart';
import 'package:synapse_core/src/services/memory/memory_embedding_service.dart';
import 'package:synapse_core/src/utils/logger/logging.dart';
import 'package:uuid/uuid.dart';

/// Gemini Embedding API を使用したベクトル埋め込みサービス
///
/// テキストをベクトルに変換し、セマンティック検索を実現する。
///
/// ## 使用モデル
/// - text-embedding-004: 768次元、最大2048トークン
///
/// ## 特徴
/// - バッチ処理に対応（最大100テキスト/リクエスト）
/// - コサイン類似度ベースのセマンティック検索
/// - Rate Limit 対応（Exponential Backoff）
class GeminiMemoryEmbeddingService implements MemoryEmbeddingService {
  GeminiMemoryEmbeddingService({
    required this.apiKey,
    this.model = 'text-embedding-004',
    http.Client? httpClient,
  }) : _httpClient = httpClient ?? http.Client();

  final String apiKey;
  final String model;
  final http.Client _httpClient;

  /// text-embedding-004 の次元数
  int get dimensions => 768;

  static const _baseUrl =
      'https://generativelanguage.googleapis.com/v1beta/models';

  static const _logger = Logger(
    'GeminiMemoryEmbeddingService',
    category: LogCategory.network,
  );

  static const _uuid = Uuid();

  /// リトライ設定
  static const _maxRetries = 3;
  static const _initialDelayMs = 1000;

  /// バッチサイズ（Gemini API の制限）
  static const _maxBatchSize = 100;

  final _random = Random();

  @override
  Future<bool> isAvailable() async {
    return apiKey.isNotEmpty;
  }

  @override
  Future<MemoryEmbedding> generateEmbedding(
    String text, {
    required String memoryId,
  }) async {
    if (text.trim().isEmpty) {
      return MemoryEmbedding(
        id: _uuid.v4(),
        memoryId: memoryId,
        sourceText: text,
        vector: List<double>.filled(dimensions, 0),
        dimensions: dimensions,
        model: model,
        createdAt: DateTime.now(),
      );
    }

    try {
      final response = await _callWithRetry(() => _callEmbeddingAPI([text]));
      final vectors = _parseEmbeddingResponse(response);
      final vector = vectors.isNotEmpty
          ? vectors.first
          : List<double>.filled(dimensions, 0);

      return MemoryEmbedding(
        id: _uuid.v4(),
        memoryId: memoryId,
        sourceText: text,
        vector: vector,
        dimensions: dimensions,
        model: model,
        createdAt: DateTime.now(),
      );
    } catch (e, stackTrace) {
      _logger.error(
        'Failed to generate embedding',
        error: e,
        stackTrace: stackTrace,
      );
      // エラー時は空のベクトルを返す
      return MemoryEmbedding(
        id: _uuid.v4(),
        memoryId: memoryId,
        sourceText: text,
        vector: List<double>.filled(dimensions, 0),
        dimensions: dimensions,
        model: model,
        createdAt: DateTime.now(),
      );
    }
  }

  @override
  Future<List<MemoryEmbedding>> generateEmbeddingsBatch(
    List<({String memoryId, String text})> items,
  ) async {
    if (items.isEmpty) return [];

    final allEmbeddings = <MemoryEmbedding>[];
    final now = DateTime.now();

    // バッチ処理
    for (var i = 0; i < items.length; i += _maxBatchSize) {
      final batch = items.sublist(
        i,
        min(i + _maxBatchSize, items.length),
      );

      try {
        final texts = batch.map((item) => item.text).toList();
        final response = await _callWithRetry(
          () => _callEmbeddingAPI(texts),
        );
        final vectors = _parseEmbeddingResponse(response);

        for (var j = 0; j < batch.length; j++) {
          final item = batch[j];
          final vector = j < vectors.length
              ? vectors[j]
              : List<double>.filled(dimensions, 0);

          allEmbeddings.add(
            MemoryEmbedding(
              id: _uuid.v4(),
              memoryId: item.memoryId,
              sourceText: item.text,
              vector: vector,
              dimensions: dimensions,
              model: model,
              createdAt: now,
            ),
          );
        }
      } catch (e, stackTrace) {
        _logger.error(
          'Failed to generate embeddings batch',
          error: e,
          stackTrace: stackTrace,
          data: {'batchStart': i, 'batchSize': batch.length},
        );
        // エラー時は空のベクトルで埋める
        for (final item in batch) {
          allEmbeddings.add(
            MemoryEmbedding(
              id: _uuid.v4(),
              memoryId: item.memoryId,
              sourceText: item.text,
              vector: List<double>.filled(dimensions, 0),
              dimensions: dimensions,
              model: model,
              createdAt: now,
            ),
          );
        }
      }
    }

    return allEmbeddings;
  }

  @override
  Future<List<MemorySearchResult>> search(
    String query, {
    required List<MemoryEmbedding> embeddings,
    int limit = 10,
    double threshold = 0.7,
  }) async {
    if (embeddings.isEmpty) return [];

    // クエリのEmbeddingを生成
    final queryEmbedding = await generateEmbedding(query, memoryId: 'query');

    // 各候補との類似度を計算
    final results = <MemorySearchResult>[];

    for (final candidate in embeddings) {
      final similarity = cosineSimilarity(
        queryEmbedding.vector,
        candidate.vector,
      );

      if (similarity >= threshold) {
        results.add(
          MemorySearchResult(
            memoryId: candidate.memoryId,
            similarityScore: similarity,
            matchedText: candidate.sourceText,
            highlights: _findHighlights(query, candidate.sourceText),
          ),
        );
      }
    }

    // 類似度でソートしてlimit件を返す
    results.sort((a, b) => b.similarityScore.compareTo(a.similarityScore));

    return results.take(limit).toList();
  }

  @override
  double cosineSimilarity(List<double> vectorA, List<double> vectorB) {
    if (vectorA.length != vectorB.length || vectorA.isEmpty) {
      return 0;
    }

    var dotProduct = 0.0;
    var normA = 0.0;
    var normB = 0.0;

    for (var i = 0; i < vectorA.length; i++) {
      dotProduct += vectorA[i] * vectorB[i];
      normA += vectorA[i] * vectorA[i];
      normB += vectorB[i] * vectorB[i];
    }

    final denominator = sqrt(normA) * sqrt(normB);
    if (denominator == 0) return 0;

    return dotProduct / denominator;
  }

  /// Embedding API を呼び出す
  Future<Map<String, dynamic>> _callEmbeddingAPI(List<String> texts) async {
    final url = '$_baseUrl/$model:batchEmbedContents?key=$apiKey';

    final requests = texts.map((text) {
      return {
        'model': 'models/$model',
        'content': {
          'parts': [
            {'text': text},
          ],
        },
      };
    }).toList();

    final response = await _httpClient.post(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'requests': requests}),
    );

    if (response.statusCode == 429) {
      throw _RateLimitException('Rate limit exceeded');
    }

    if (response.statusCode != 200) {
      throw _ApiException(
        'API request failed',
        statusCode: response.statusCode,
        body: response.body,
      );
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  /// レスポンスをパースしてベクトルリストを返す
  List<List<double>> _parseEmbeddingResponse(Map<String, dynamic> response) {
    final embeddingsData = response['embeddings'] as List<dynamic>?;
    if (embeddingsData == null) {
      throw _ApiException('No embeddings in response');
    }

    return embeddingsData.map((e) {
      final embedding = e as Map<String, dynamic>;
      final values = embedding['values'] as List<dynamic>?;
      if (values == null) {
        return List<double>.filled(dimensions, 0);
      }
      return values.map((v) => (v as num).toDouble()).toList();
    }).toList();
  }

  /// ハイライト位置を検出
  List<HighlightRange> _findHighlights(String query, String sourceText) {
    final highlights = <HighlightRange>[];
    final queryWords = query
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((w) => w.length > 2);
    final sourceTextLower = sourceText.toLowerCase();

    for (final word in queryWords) {
      var index = 0;
      while (true) {
        index = sourceTextLower.indexOf(word, index);
        if (index < 0) break;

        highlights.add(HighlightRange(start: index, end: index + word.length));
        index += word.length;
      }
    }

    // 開始位置でソート
    highlights.sort((a, b) => a.start.compareTo(b.start));

    return highlights;
  }

  /// Exponential Backoff でリトライ
  Future<T> _callWithRetry<T>(Future<T> Function() apiCall) async {
    for (var attempt = 0; attempt < _maxRetries; attempt++) {
      try {
        return await apiCall();
      } on _RateLimitException {
        if (attempt < _maxRetries - 1) {
          final delay = _initialDelayMs * pow(2, attempt).toInt();
          final jitter = _random.nextInt(delay);
          await Future<void>.delayed(Duration(milliseconds: delay + jitter));
        } else {
          rethrow;
        }
      }
    }
    throw Exception('Max retries exceeded');
  }
}

class _RateLimitException implements Exception {
  _RateLimitException(this.message);
  final String message;
}

class _ApiException implements Exception {
  _ApiException(this.message, {this.statusCode, this.body});
  final String message;
  final int? statusCode;
  final String? body;
}
