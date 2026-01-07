import 'package:synapse_core/src/models/memory_embedding.dart';

/// メモリエンベディングの永続化層インターフェース
///
/// ベクトル埋め込みの保存・検索を担当。
/// セマンティック検索の基盤。
abstract class MemoryEmbeddingRepository {
  // ===== 基本CRUD操作 =====

  /// 全てのエンベディングを取得
  Future<List<MemoryEmbedding>> getAll();

  /// IDでエンベディングを取得
  Future<MemoryEmbedding?> getById(String id);

  /// メモIDでエンベディングを取得
  Future<MemoryEmbedding?> getByMemoryId(String memoryId);

  /// エンベディングを保存
  Future<void> save(MemoryEmbedding embedding);

  /// 複数のエンベディングを一括保存
  Future<void> saveAll(List<MemoryEmbedding> embeddings);

  /// エンベディングを削除
  Future<void> delete(String id);

  /// メモIDでエンベディングを削除
  Future<void> deleteByMemoryId(String memoryId);

  // ===== セマンティック検索 =====

  /// ベクトル類似度検索
  ///
  /// [queryVector] 検索クエリのベクトル
  /// [limit] 返す結果の最大数
  /// [similarityThreshold] 類似度の閾値（0.0-1.0）
  Future<List<MemorySearchResult>> searchSimilar(
    List<double> queryVector, {
    int limit = 10,
    double similarityThreshold = 0.7,
  });

  /// メモIDリストに絞った類似度検索
  Future<List<MemorySearchResult>> searchSimilarInMemories(
    List<double> queryVector,
    List<String> memoryIds, {
    int limit = 10,
    double similarityThreshold = 0.7,
  });

  // ===== バッチ操作 =====

  /// エンベディングが存在しないメモIDを取得
  Future<List<String>> getMissingMemoryIds(List<String> memoryIds);

  /// 全エンベディングの件数を取得
  Future<int> getCount();

  // ===== メンテナンス =====

  /// 孤立したエンベディングを削除（参照先メモが存在しない）
  Future<int> deleteOrphaned();
}
