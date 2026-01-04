import 'package:freezed_annotation/freezed_annotation.dart';

part 'summarization_result.freezed.dart';
part 'summarization_result.g.dart';

/// AI要約の結果
@freezed
abstract class SummarizationResult with _$SummarizationResult {
  const factory SummarizationResult({
    /// 生成されたタイトル
    required String title,

    /// 生成された要約
    required String summary,

    /// 使用したトークン数（入力）
    @Default(0) int inputTokens,

    /// 使用したトークン数（出力）
    @Default(0) int outputTokens,

    /// 生成にかかった時間（ミリ秒）
    @Default(0) int durationMs,
  }) = _SummarizationResult;

  factory SummarizationResult.fromJson(Map<String, dynamic> json) =>
      _$SummarizationResultFromJson(json);
}

/// 要約処理の状態
enum SummarizationState {
  /// アイドル状態
  idle,

  /// 要約生成中
  summarizing,

  /// 完了
  completed,

  /// エラー
  error,
}

/// 一括要約の進捗
class BatchSummarizationProgress {
  const BatchSummarizationProgress({
    this.state = SummarizationState.idle,
    this.current = 0,
    this.total = 0,
    this.currentMemoTitle,
    this.error,
  });

  final SummarizationState state;
  final int current;
  final int total;
  final String? currentMemoTitle;
  final String? error;

  double get progressPercent => total > 0 ? current / total : 0.0;

  bool get isActive =>
      state == SummarizationState.summarizing ||
      state == SummarizationState.completed;

  BatchSummarizationProgress copyWith({
    SummarizationState? state,
    int? current,
    int? total,
    String? currentMemoTitle,
    String? error,
  }) {
    return BatchSummarizationProgress(
      state: state ?? this.state,
      current: current ?? this.current,
      total: total ?? this.total,
      currentMemoTitle: currentMemoTitle ?? this.currentMemoTitle,
      error: error ?? this.error,
    );
  }
}
