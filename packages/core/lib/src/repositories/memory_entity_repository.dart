import 'package:synapse_core/src/models/memory_link.dart';

/// メモリエンティティの永続化層インターフェース
///
/// 会話から抽出されたエンティティ（固有名詞・概念）を管理。
/// Knowledge Graph構築の基盤。
abstract class MemoryEntityRepository {
  // ===== 基本CRUD操作 =====

  /// 全てのエンティティを取得
  Future<List<MemoryEntity>> getAll();

  /// IDでエンティティを取得
  Future<MemoryEntity?> getById(String id);

  /// 名前でエンティティを取得（正規化済み）
  Future<MemoryEntity?> getByName(String name, EntityType type);

  /// エンティティを保存
  Future<void> save(MemoryEntity entity);

  /// 複数のエンティティを一括保存
  Future<void> saveAll(List<MemoryEntity> entities);

  /// エンティティを削除
  Future<void> delete(String id);

  // ===== 検索 =====

  /// タイプでエンティティを取得
  Future<List<MemoryEntity>> getByType(EntityType type);

  /// メモIDに関連するエンティティを取得
  Future<List<MemoryEntity>> getByMemoryId(String memoryId);

  /// 名前で検索（部分一致）
  Future<List<MemoryEntity>> search(String query);

  // ===== メモとの関連付け =====

  /// エンティティにメモを関連付け
  Future<void> addMemoryId(String entityId, String memoryId);

  /// エンティティからメモの関連付けを削除
  Future<void> removeMemoryId(String entityId, String memoryId);

  /// 出現回数をインクリメント
  Future<void> incrementMentionCount(String entityId);

  // ===== トピック分析 =====

  /// 最も頻出するエンティティを取得
  Future<List<MemoryEntity>> getMostMentioned({int limit = 10});

  /// 最近出現したエンティティを取得
  Future<List<MemoryEntity>> getRecentlyMentioned({
    int limit = 10,
    Duration? within,
  });

  /// 2つ以上のメモに共通するエンティティを取得
  Future<List<MemoryEntity>> getSharedEntities(List<String> memoryIds);

  // ===== 統計 =====

  /// 総エンティティ数を取得
  Future<int> getCount();

  /// タイプ別の件数を取得
  Future<Map<EntityType, int>> getCountByType();

  // ===== メンテナンス =====

  /// 関連メモが0件のエンティティを削除
  Future<int> deleteUnused();

  // ===== Stream =====

  /// 全エンティティの変更を監視
  Stream<List<MemoryEntity>> watchAll();
}
