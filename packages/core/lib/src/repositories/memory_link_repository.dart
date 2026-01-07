import 'package:synapse_core/src/models/memory_link.dart';

/// メモリリンクの永続化層インターフェース
///
/// メモ間の関係（Knowledge Graph）を管理。
/// Graphitiパターンに基づくTemporal Knowledge Graphの基盤。
abstract class MemoryLinkRepository {
  // ===== 基本CRUD操作 =====

  /// IDでリンクを取得
  Future<MemoryLink?> getById(String id);

  /// リンクを保存
  Future<void> save(MemoryLink link);

  /// 複数のリンクを一括保存
  Future<void> saveAll(List<MemoryLink> links);

  /// リンクを削除
  Future<void> delete(String id);

  // ===== グラフ探索 =====

  /// メモから出発するリンクを取得（outbound）
  Future<List<MemoryLink>> getOutboundLinks(String memoryId);

  /// メモに到達するリンクを取得（inbound）
  Future<List<MemoryLink>> getInboundLinks(String memoryId);

  /// メモに関連する全てのリンクを取得（双方向）
  Future<List<MemoryLink>> getAllLinksForMemory(String memoryId);

  /// 2つのメモ間のリンクを取得
  Future<MemoryLink?> getLinkBetween(
    String sourceMemoryId,
    String targetMemoryId,
  );

  /// 関係タイプでリンクを取得
  Future<List<MemoryLink>> getByRelationType(LinkRelationType relationType);

  // ===== 関係強度 =====

  /// 強度が閾値以上のリンクを取得
  Future<List<MemoryLink>> getStrongLinks({double minStrength = 0.7});

  /// リンクの強度を更新
  Future<void> updateStrength(String id, double strength);

  // ===== Knowledge Graph分析 =====

  /// 共有エンティティが多いリンクを取得
  Future<List<MemoryLink>> getLinksWithSharedEntities(int minSharedCount);

  /// 矛盾するリンクを取得（要解決）
  Future<List<MemoryLink>> getContradictingLinks();

  // ===== 統計 =====

  /// 総リンク数を取得
  Future<int> getCount();

  /// 関係タイプ別の件数を取得
  Future<Map<LinkRelationType, int>> getCountByRelationType();

  // ===== メンテナンス =====

  /// メモIDに関連するリンクを全て削除
  Future<int> deleteByMemoryId(String memoryId);

  /// 孤立したリンクを削除（参照先メモが存在しない）
  Future<int> deleteOrphaned();
}
