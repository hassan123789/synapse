import 'dart:async';

import 'package:synapse_core/src/models/memory_embedding.dart';

/// メモリ埋め込みサービスのインターフェース
///
/// Gemini Embedding API を使用してテキストをベクトル化し、
/// セマンティック検索を可能にする。
abstract class MemoryEmbeddingService {
  /// テキストからベクトル埋め込みを生成
  ///
  /// [text] 埋め込み対象のテキスト
  /// [memoryId] 参照先のメモID
  ///
  /// Returns: 生成された埋め込み
  Future<MemoryEmbedding> generateEmbedding(
    String text, {
    required String memoryId,
  });

  /// 複数テキストのバッチ埋め込み生成
  ///
  /// [items] (memoryId, text) のリスト
  ///
  /// Returns: 生成された埋め込みのリスト
  Future<List<MemoryEmbedding>> generateEmbeddingsBatch(
    List<({String memoryId, String text})> items,
  );

  /// セマンティック検索
  ///
  /// [query] 検索クエリ
  /// [embeddings] 検索対象の埋め込みリスト
  /// [limit] 最大結果数
  /// [threshold] 類似度閾値（0.0-1.0）
  ///
  /// Returns: 類似度順にソートされた検索結果
  Future<List<MemorySearchResult>> search(
    String query, {
    required List<MemoryEmbedding> embeddings,
    int limit = 10,
    double threshold = 0.7,
  });

  /// 2つのベクトル間のコサイン類似度を計算
  double cosineSimilarity(List<double> vectorA, List<double> vectorB);

  /// サービスが利用可能かどうか
  Future<bool> isAvailable();
}
