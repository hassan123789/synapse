import 'package:freezed_annotation/freezed_annotation.dart';

part 'memory_fact.freezed.dart';
part 'memory_fact.g.dart';

/// ユーザーに関する事実（Fact）
///
/// 会話から自動抽出された情報で、ユーザープロファイルを構築するために使用される。
/// Mem0パターンに基づくSelf-editing Memory システムの基盤。
///
/// ## カテゴリ例
/// - `preference`: ユーザーの好み（"ダークモードを好む"）
/// - `personal`: 個人情報（"東京在住"）
/// - `work`: 仕事関連（"Flutter開発者"）
/// - `interest`: 興味・関心（"AI/MLに興味"）
/// - `skill`: スキル（"Python経験3年"）
/// - `goal`: 目標（"アプリをリリースしたい"）
@freezed
abstract class MemoryFact with _$MemoryFact {
  const factory MemoryFact({
    /// 一意識別子
    required String id,

    /// 事実の内容（"ダークモードを好む"）
    required String content,

    /// カテゴリ（preference, personal, work, interest, skill, goal）
    required FactCategory category,

    /// 信頼度スコア（0.0-1.0）
    /// AI抽出時の確信度を表す
    required double confidence,

    /// 作成日時
    required DateTime createdAt,

    /// 更新日時
    required DateTime updatedAt,

    /// 抽出元のメモID（nullable）
    String? sourceMemoryId,

    /// 抽出元の会話テキスト（nullable）
    String? sourceText,

    /// ユーザーによる検証済みフラグ
    @Default(false) bool isVerified,

    /// 重要度スコア（時間減衰に使用）
    @Default(1.0) double importanceScore,

    /// 最終参照日時（Temporal Decay計算用）
    DateTime? lastAccessedAt,

    /// プライバシーフラグ（センシティブ情報）
    @Default(false) bool isSensitive,

    /// アーカイブフラグ（非表示だが削除はしない）
    @Default(false) bool isArchived,
  }) = _MemoryFact;

  factory MemoryFact.fromJson(Map<String, dynamic> json) =>
      _$MemoryFactFromJson(json);
}

/// 事実のカテゴリ
@JsonEnum()
enum FactCategory {
  /// ユーザーの好み・嗜好
  @JsonValue('preference')
  preference,

  /// 個人情報（居住地、年齢など）
  @JsonValue('personal')
  personal,

  /// 仕事・職業関連
  @JsonValue('work')
  work,

  /// 興味・関心
  @JsonValue('interest')
  interest,

  /// スキル・能力
  @JsonValue('skill')
  skill,

  /// 目標・やりたいこと
  @JsonValue('goal')
  goal,

  /// その他
  @JsonValue('other')
  other,
}

/// Factカテゴリの表示名を取得する拡張
extension FactCategoryExtension on FactCategory {
  String get displayName {
    switch (this) {
      case FactCategory.preference:
        return '好み';
      case FactCategory.personal:
        return '個人情報';
      case FactCategory.work:
        return '仕事';
      case FactCategory.interest:
        return '興味';
      case FactCategory.skill:
        return 'スキル';
      case FactCategory.goal:
        return '目標';
      case FactCategory.other:
        return 'その他';
    }
  }

  String get emoji {
    switch (this) {
      case FactCategory.preference:
        return '💡';
      case FactCategory.personal:
        return '👤';
      case FactCategory.work:
        return '💼';
      case FactCategory.interest:
        return '🎯';
      case FactCategory.skill:
        return '🛠️';
      case FactCategory.goal:
        return '🚀';
      case FactCategory.other:
        return '📝';
    }
  }
}
