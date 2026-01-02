import 'package:freezed_annotation/freezed_annotation.dart';

part 'flashback_card.freezed.dart';
part 'flashback_card.g.dart';

/// FSRS Card State
enum CardState {
  /// 新規カード - まだ学習していない
  newCard,

  /// 学習中 - 初回の学習ステップ中
  learning,

  /// 復習 - 通常の間隔反復復習
  review,

  /// 再学習中 - 復習で忘れた後の再学習
  relearning,
}

/// Flashback (Spaced Repetition) カードモデル
///
/// FSRSアルゴリズムに基づく間隔反復学習カード
@freezed
abstract class FlashbackCard with _$FlashbackCard {
  const factory FlashbackCard({
    /// メモID（外部キー）
    required String memoId,

    /// 次回復習予定日
    required DateTime due,

    /// 作成日
    required DateTime createdAt,

    /// 更新日
    required DateTime updatedAt,

    /// 安定性 (Stability) - 記憶の安定度
    /// 高いほど忘れにくい
    @Default(0.0) double stability,

    /// 難易度 (Difficulty) - このカードの難しさ
    /// 0.0-1.0の範囲
    @Default(0.5) double difficulty,

    /// 経過日数 (Elapsed Days)
    @Default(0) int elapsedDays,

    /// スケジュール日数 (Scheduled Days)
    @Default(0) int scheduledDays,

    /// 復習回数
    @Default(0) int reps,

    /// 連続正解回数
    @Default(0) int lapses,

    /// カード状態
    @Default(CardState.newCard) CardState state,

    /// 最終復習日
    DateTime? lastReview,
  }) = _FlashbackCard;

  factory FlashbackCard.fromJson(Map<String, dynamic> json) =>
      _$FlashbackCardFromJson(json);

  /// 新規カードを作成
  factory FlashbackCard.create({required String memoId}) {
    final now = DateTime.now();
    return FlashbackCard(
      memoId: memoId,
      due: now, // 即座に復習可能
      createdAt: now,
      updatedAt: now,
    );
  }
}

/// 復習評価
enum ReviewRating {
  /// 完全に忘れた
  again(1),

  /// 苦労して思い出した
  hard(2),

  /// 少し考えて思い出した
  good(3),

  /// 即座に思い出した
  easy(4)
  ;

  const ReviewRating(this.value);
  final int value;
}

/// 復習ログ
@freezed
abstract class ReviewLog with _$ReviewLog {
  const factory ReviewLog({
    required String memoId,
    required DateTime reviewedAt,
    required ReviewRating rating,

    /// 復習前の状態
    required CardState stateBefore,

    /// 復習後の状態
    required CardState stateAfter,

    /// 前回からの経過日数
    @Default(0) int elapsedDays,

    /// 次回までのスケジュール日数
    @Default(0) int scheduledDays,

    /// 復習時の安定性
    @Default(0.0) double stability,

    /// 復習時の難易度
    @Default(0.5) double difficulty,
  }) = _ReviewLog;

  factory ReviewLog.fromJson(Map<String, dynamic> json) =>
      _$ReviewLogFromJson(json);
}
