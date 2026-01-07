import 'dart:async';

import 'package:synapse_core/src/models/memory_fact.dart';
import 'package:synapse_core/src/models/message.dart';

/// メモリ抽出サービスのインターフェース
///
/// 会話テキストからユーザーに関する事実（Facts）を抽出する。
/// Mem0パターンに基づくSelf-editing Memory システム。
abstract class MemoryExtractionService {
  /// 会話メッセージから事実を抽出
  ///
  /// [messages] 会話メッセージのリスト
  /// [sourceMemoryId] 抽出元のメモID（オプション）
  ///
  /// Returns: 抽出された事実のリスト
  Future<List<MemoryFact>> extractFacts(
    List<Message> messages, {
    String? sourceMemoryId,
  });

  /// テキストから事実を抽出
  ///
  /// [text] 抽出対象のテキスト
  /// [sourceMemoryId] 抽出元のメモID（オプション）
  Future<List<MemoryFact>> extractFactsFromText(
    String text, {
    String? sourceMemoryId,
  });

  /// 既存の事実と新しい事実を統合（Self-editing）
  ///
  /// 矛盾する事実を検出し、新しい方を優先または確認を求める
  Future<FactMergeResult> mergeWithExisting(
    List<MemoryFact> newFacts,
    List<MemoryFact> existingFacts,
  );

  /// サービスが利用可能かどうか
  Future<bool> isAvailable();
}

/// 事実マージ結果
class FactMergeResult {
  FactMergeResult({
    required this.addedFacts,
    required this.updatedFacts,
    required this.conflictingFacts,
    required this.unchangedFacts,
  });

  /// 新しく追加された事実
  final List<MemoryFact> addedFacts;

  /// 更新された事実
  final List<FactUpdate> updatedFacts;

  /// 矛盾が検出された事実（要ユーザー確認）
  final List<FactConflict> conflictingFacts;

  /// 変更なしの事実
  final List<MemoryFact> unchangedFacts;

  /// 変更があったかどうか
  bool get hasChanges =>
      addedFacts.isNotEmpty ||
      updatedFacts.isNotEmpty ||
      conflictingFacts.isNotEmpty;
}

/// 事実の更新情報
class FactUpdate {
  FactUpdate({
    required this.oldFact,
    required this.newFact,
    required this.changeReason,
  });

  final MemoryFact oldFact;
  final MemoryFact newFact;
  final String changeReason;
}

/// 矛盾する事実
class FactConflict {
  FactConflict({
    required this.existingFact,
    required this.newFact,
    required this.conflictReason,
  });

  final MemoryFact existingFact;
  final MemoryFact newFact;
  final String conflictReason;
}
