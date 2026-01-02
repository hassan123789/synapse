import 'dart:math';
import 'package:synapse_core/src/models/flashback_card.dart';

/// Flashback（間隔反復）タイプ
enum FlashbackType {
  /// FSRS に基づく復習
  spacedRepetition,

  /// ランダム再発見
  serendipity,

  /// 1年前/1ヶ月前/1週間前の今日
  timeCapsule,

  /// セマンティック関連
  relatedDiscovery,
}

/// Daily Flashback に表示するアイテム
class FlashbackItem {

  const FlashbackItem({
    required this.memoId,
    required this.type,
    this.label,
    this.priority = 1.0,
  });
  /// メモID
  final String memoId;

  /// Flashback タイプ
  final FlashbackType type;

  /// 追加情報（例: "1年前の今日"）
  final String? label;

  /// 優先度スコア（並べ替え用）
  final double priority;
}

/// FSRS-6 ライクな間隔反復スケジューラ
///
/// 参考: https://github.com/open-spaced-repetition/fsrs4anki
class FlashbackService {

  FlashbackService({
    this.desiredRetention = 0.9,
    this.learningSteps = const [1, 10],
    this.enableFuzzing = true,
  });
  // FSRS パラメータ（デフォルト値）
  static const double _w0 = 0.4;
  static const double _w1 = 0.6;
  static const double _w2 = 2.4;
  static const double _w3 = 5.8;
  static const double _w4 = 4.93;
  static const double _w5 = 0.94;
  static const double _w6 = 0.86;
  static const double _w7 = 0.01;
  static const double _w8 = 1.49;
  static const double _w9 = 0.14;
  static const double _w10 = 0.94;
  static const double _w11 = 2.18;
  static const double _w12 = 0.05;
  static const double _w13 = 0.34;
  static const double _w14 = 1.26;
  static const double _w15 = 0.29;
  static const double _w16 = 2.61;
  static const double _w17 = 0;
  static const double _w18 = 0;
  static const double _w19 = 0;
  static const double _decay = -0.5;
  static const double _factor = 0.9;

  /// 目標記憶定着率 (0.0-1.0)
  final double desiredRetention;

  /// 学習ステップ（分）
  final List<int> learningSteps;

  /// ファジング有効化（日程の微調整）
  final bool enableFuzzing;

  final Random _random = Random();

  /// カードを復習し、次回のスケジュールを計算
  FlashbackCard reviewCard(FlashbackCard card, ReviewRating rating) {
    final now = DateTime.now();

    // 新規カードの初期化
    if (card.state == CardState.newCard) {
      return _processNewCard(card, rating, now);
    }

    // 学習中/再学習中カードの処理
    if (card.state == CardState.learning ||
        card.state == CardState.relearning) {
      return _processLearningCard(card, rating, now);
    }

    // 復習カードの処理
    return _processReviewCard(card, rating, now);
  }

  /// 新規カードの処理
  FlashbackCard _processNewCard(
    FlashbackCard card,
    ReviewRating rating,
    DateTime now,
  ) {
    final initialStability = _getInitialStability(rating);
    final initialDifficulty = _getInitialDifficulty(rating);

    if (rating == ReviewRating.again) {
      // 学習ステップの最初へ
      return card.copyWith(
        state: CardState.learning,
        stability: initialStability,
        difficulty: initialDifficulty,
        due: now.add(Duration(minutes: learningSteps[0])),
        lastReview: now,
        updatedAt: now,
        reps: 1,
      );
    }

    if (rating == ReviewRating.easy) {
      // 即座に復習状態へ
      final interval = _getNextInterval(initialStability);
      return card.copyWith(
        state: CardState.review,
        stability: initialStability,
        difficulty: initialDifficulty,
        due: _applyFuzzing(now.add(Duration(days: interval.round()))),
        scheduledDays: interval.round(),
        lastReview: now,
        updatedAt: now,
        reps: 1,
      );
    }

    // good/hard -> 学習ステップを進める
    final stepIndex = rating == ReviewRating.good ? 1 : 0;
    final step = stepIndex < learningSteps.length
        ? learningSteps[stepIndex]
        : learningSteps.last;

    return card.copyWith(
      state: CardState.learning,
      stability: initialStability,
      difficulty: initialDifficulty,
      due: now.add(Duration(minutes: step)),
      lastReview: now,
      updatedAt: now,
      reps: 1,
    );
  }

  /// 学習中カードの処理
  FlashbackCard _processLearningCard(
    FlashbackCard card,
    ReviewRating rating,
    DateTime now,
  ) {
    if (rating == ReviewRating.again) {
      // 学習ステップの最初へ戻る
      return card.copyWith(
        due: now.add(Duration(minutes: learningSteps[0])),
        lastReview: now,
        updatedAt: now,
        lapses: card.lapses + 1,
      );
    }

    if (rating == ReviewRating.easy || rating == ReviewRating.good) {
      // 復習状態へ卒業
      final newStability = _getNextStability(card, rating);
      final interval = _getNextInterval(newStability);

      return card.copyWith(
        state: CardState.review,
        stability: newStability,
        difficulty: _getNextDifficulty(card, rating),
        due: _applyFuzzing(now.add(Duration(days: interval.round()))),
        scheduledDays: interval.round(),
        lastReview: now,
        updatedAt: now,
        reps: card.reps + 1,
      );
    }

    // hard -> 学習ステップを継続
    return card.copyWith(
      due: now.add(Duration(minutes: learningSteps.last)),
      lastReview: now,
      updatedAt: now,
    );
  }

  /// 復習カードの処理
  FlashbackCard _processReviewCard(
    FlashbackCard card,
    ReviewRating rating,
    DateTime now,
  ) {
    final elapsedDays = card.lastReview != null
        ? now.difference(card.lastReview!).inDays
        : 0;

    if (rating == ReviewRating.again) {
      // 再学習状態へ
      return card.copyWith(
        state: CardState.relearning,
        stability: card.stability * _w11,
        due: now.add(Duration(minutes: learningSteps[0])),
        elapsedDays: elapsedDays,
        lastReview: now,
        updatedAt: now,
        lapses: card.lapses + 1,
      );
    }

    // 次の安定性を計算
    final newStability = _getNextStability(card, rating);
    final newDifficulty = _getNextDifficulty(card, rating);
    final interval = _getNextInterval(newStability);

    return card.copyWith(
      stability: newStability,
      difficulty: newDifficulty,
      due: _applyFuzzing(now.add(Duration(days: interval.round()))),
      elapsedDays: elapsedDays,
      scheduledDays: interval.round(),
      lastReview: now,
      updatedAt: now,
      reps: card.reps + 1,
    );
  }

  /// 初期安定性を取得
  double _getInitialStability(ReviewRating rating) {
    switch (rating) {
      case ReviewRating.again:
        return _w0;
      case ReviewRating.hard:
        return _w1;
      case ReviewRating.good:
        return _w2;
      case ReviewRating.easy:
        return _w3;
    }
  }

  /// 初期難易度を取得
  double _getInitialDifficulty(ReviewRating rating) {
    final g = rating.value;
    return (_w4 - (g - 3) * _w5).clamp(0.0, 1.0);
  }

  /// 次の安定性を計算
  double _getNextStability(FlashbackCard card, ReviewRating rating) {
    final s = card.stability;
    final d = card.difficulty;
    final r = _getRetrievability(card);
    final g = rating.value;

    if (rating == ReviewRating.again) {
      return _w11 *
          pow(d, -_w12) *
          (pow(s + 1, _w13) - 1) *
          exp((1 - r) * _w14);
    }

    final hardPenalty = rating == ReviewRating.hard ? _w15 : 1.0;
    final easyBonus = rating == ReviewRating.easy ? _w16 : 1.0;

    return s *
        (1 +
            exp(_w8) *
                (11 - d) *
                pow(s, -_w9) *
                (exp((1 - r) * _w10) - 1) *
                hardPenalty *
                easyBonus);
  }

  /// 次の難易度を計算
  double _getNextDifficulty(FlashbackCard card, ReviewRating rating) {
    final d = card.difficulty;
    final g = rating.value;
    return (d - _w6 * (g - 3)).clamp(0.0, 1.0);
  }

  /// 記憶定着率を取得
  double _getRetrievability(FlashbackCard card) {
    if (card.lastReview == null || card.stability == 0) return 1;

    final elapsed = DateTime.now().difference(card.lastReview!).inDays;
    return pow(1 + _factor * elapsed / card.stability, _decay).toDouble();
  }

  /// 次の復習間隔を計算
  double _getNextInterval(double stability) {
    return stability * (1 / _factor) * (pow(desiredRetention, 1 / _decay) - 1);
  }

  /// ファジング適用（±2日程度のランダム化）
  DateTime _applyFuzzing(DateTime date) {
    if (!enableFuzzing) return date;

    final fuzz = _random.nextInt(5) - 2; // -2 to +2 days
    return date.add(Duration(days: fuzz));
  }

  /// カードの想起確率を取得
  double getRetrievability(FlashbackCard card) {
    return _getRetrievability(card);
  }

  /// 今日復習すべきカードかどうか
  bool isDueToday(FlashbackCard card) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final cardDue = DateTime(card.due.year, card.due.month, card.due.day);
    return !cardDue.isAfter(today);
  }
}
