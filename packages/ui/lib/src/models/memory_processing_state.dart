import 'package:flutter/foundation.dart';

/// メモ処理状態を表すデータモデル
///
/// メモリエージェントの処理進捗をUIに表示するために使用
@immutable
class MemoryProcessingState {
  const MemoryProcessingState({
    this.isProcessing = false,
    this.currentMemoId,
    this.currentStep = MemoryProcessingStep.idle,
    this.progress = 0,
    this.factsExtracted = 0,
    this.linksCreated = 0,
    this.errorMessage,
  });

  const MemoryProcessingState.idle()
    : isProcessing = false,
      currentMemoId = null,
      currentStep = MemoryProcessingStep.idle,
      progress = 0,
      factsExtracted = 0,
      linksCreated = 0,
      errorMessage = null;

  const MemoryProcessingState.processing({
    required this.currentMemoId,
    required this.currentStep,
    this.progress = 0,
  }) : isProcessing = true,
       factsExtracted = 0,
       linksCreated = 0,
       errorMessage = null;

  /// 処理中かどうか
  final bool isProcessing;

  /// 処理中のメモID
  final String? currentMemoId;

  /// 現在の処理ステップ
  final MemoryProcessingStep currentStep;

  /// 進捗率 (0.0-1.0)
  final double progress;

  /// 抽出されたファクト数
  final int factsExtracted;

  /// 作成されたリンク数
  final int linksCreated;

  /// エラーメッセージ
  final String? errorMessage;

  /// エラー状態か
  bool get hasError => errorMessage != null;

  /// 完了状態か
  bool get isCompleted =>
      !isProcessing && currentStep == MemoryProcessingStep.completed;

  MemoryProcessingState copyWith({
    bool? isProcessing,
    String? currentMemoId,
    MemoryProcessingStep? currentStep,
    double? progress,
    int? factsExtracted,
    int? linksCreated,
    String? errorMessage,
  }) {
    return MemoryProcessingState(
      isProcessing: isProcessing ?? this.isProcessing,
      currentMemoId: currentMemoId ?? this.currentMemoId,
      currentStep: currentStep ?? this.currentStep,
      progress: progress ?? this.progress,
      factsExtracted: factsExtracted ?? this.factsExtracted,
      linksCreated: linksCreated ?? this.linksCreated,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MemoryProcessingState &&
        other.isProcessing == isProcessing &&
        other.currentMemoId == currentMemoId &&
        other.currentStep == currentStep &&
        other.progress == progress &&
        other.factsExtracted == factsExtracted &&
        other.linksCreated == linksCreated &&
        other.errorMessage == errorMessage;
  }

  @override
  int get hashCode => Object.hash(
    isProcessing,
    currentMemoId,
    currentStep,
    progress,
    factsExtracted,
    linksCreated,
    errorMessage,
  );
}

/// メモリ処理ステップ
enum MemoryProcessingStep {
  idle,
  extracting,
  embedding,
  linking,
  completed,
  error,
}

/// 処理ステップの表示名を取得する拡張
extension MemoryProcessingStepExtension on MemoryProcessingStep {
  String get displayName {
    switch (this) {
      case MemoryProcessingStep.idle:
        return '待機中';
      case MemoryProcessingStep.extracting:
        return '事実を抽出中...';
      case MemoryProcessingStep.embedding:
        return '埋め込みを生成中...';
      case MemoryProcessingStep.linking:
        return 'リンクを作成中...';
      case MemoryProcessingStep.completed:
        return '完了';
      case MemoryProcessingStep.error:
        return 'エラー';
    }
  }

  /// 進捗率の目安
  double get progressHint {
    switch (this) {
      case MemoryProcessingStep.idle:
        return 0;
      case MemoryProcessingStep.extracting:
        return 0.3;
      case MemoryProcessingStep.embedding:
        return 0.6;
      case MemoryProcessingStep.linking:
        return 0.9;
      case MemoryProcessingStep.completed:
        return 1;
      case MemoryProcessingStep.error:
        return 0;
    }
  }
}
