import 'package:synapse_core/src/models/memory_fact.dart';

/// メモリファクトの永続化層インターフェース
///
/// ユーザーに関する事実（Facts）のCRUD操作を定義。
/// Mem0パターンに基づくSelf-editing Memoryの基盤。
abstract class MemoryFactRepository {
  // ===== 基本CRUD操作 =====

  /// 全ての事実を取得
  Future<List<MemoryFact>> getAll();

  /// IDで事実を取得
  Future<MemoryFact?> getById(String id);

  /// 事実を保存（作成または更新）
  Future<void> save(MemoryFact fact);

  /// 複数の事実を一括保存
  Future<void> saveAll(List<MemoryFact> facts);

  /// 事実を削除
  Future<void> delete(String id);

  // ===== フィルタリング =====

  /// カテゴリで事実を取得
  Future<List<MemoryFact>> getByCategory(FactCategory category);

  /// メモIDに関連する事実を取得
  Future<List<MemoryFact>> getBySourceMemoryId(String memoryId);

  /// 検証済みの事実のみ取得
  Future<List<MemoryFact>> getVerified();

  /// アーカイブされていない事実を取得
  Future<List<MemoryFact>> getActive();

  /// センシティブでない事実を取得
  Future<List<MemoryFact>> getNonSensitive();

  /// ソースメモIDに関連する事実が存在するか確認
  Future<bool> hasFactsFromSource(String sourceMemoryId);

  /// ソースメモIDに関連する事実を削除（再抽出用）
  Future<void> deleteBySourceMemoryId(String sourceMemoryId);

  // ===== 検索 =====

  /// テキスト検索
  Future<List<MemoryFact>> search(String query);

  // ===== 更新操作 =====

  /// 検証ステータスを更新
  Future<void> updateVerified(String id, {required bool isVerified});

  /// アーカイブステータスを更新
  Future<void> updateArchived(String id, {required bool isArchived});

  /// 重要度スコアを更新
  Future<void> updateImportanceScore(String id, double score);

  /// 最終アクセス日時を更新（Temporal Decay用）
  Future<void> touchLastAccessed(String id);

  // ===== 統計 =====

  /// 総件数を取得
  Future<int> getCount();

  /// カテゴリ別件数を取得
  Future<Map<FactCategory, int>> getCountByCategory();

  // ===== Stream =====

  /// 全ての事実の変更を監視
  Stream<List<MemoryFact>> watchAll();

  /// カテゴリ別に変更を監視
  Stream<List<MemoryFact>> watchByCategory(FactCategory category);
}
