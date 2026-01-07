import 'package:freezed_annotation/freezed_annotation.dart';

part 'memory_embedding.freezed.dart';
part 'memory_embedding.g.dart';

/// メモのベクトル埋め込み（Embedding）
///
/// Gemini Embedding API で生成されたベクトルを保存し、
/// セマンティック検索に使用する。
///
/// ## ベクトル次元
/// - Gemini text-embedding-004: 768次元
/// - カスタム設定で256/512/1024も可能
@freezed
abstract class MemoryEmbedding with _$MemoryEmbedding {
  const factory MemoryEmbedding({
    /// 一意識別子
    required String id,

    /// 参照先のメモID
    required String memoryId,

    /// 埋め込み対象のテキスト（要約 or 全文）
    required String sourceText,

    /// ベクトル（Float32のリスト）
    required List<double> vector,

    /// ベクトルの次元数
    required int dimensions,

    /// 作成日時
    required DateTime createdAt,

    /// 使用したモデル名
    @Default('text-embedding-004') String model,
  }) = _MemoryEmbedding;

  factory MemoryEmbedding.fromJson(Map<String, dynamic> json) =>
      _$MemoryEmbeddingFromJson(json);
}

/// 検索結果
@freezed
abstract class MemorySearchResult with _$MemorySearchResult {
  const factory MemorySearchResult({
    /// マッチしたメモID
    required String memoryId,

    /// 類似度スコア（0.0-1.0）
    required double similarityScore,

    /// マッチしたテキスト（プレビュー用）
    required String matchedText,

    /// ハイライト位置（オプション）
    List<HighlightRange>? highlights,
  }) = _MemorySearchResult;

  factory MemorySearchResult.fromJson(Map<String, dynamic> json) =>
      _$MemorySearchResultFromJson(json);
}

/// テキストハイライト範囲
@freezed
abstract class HighlightRange with _$HighlightRange {
  const factory HighlightRange({
    required int start,
    required int end,
  }) = _HighlightRange;

  factory HighlightRange.fromJson(Map<String, dynamic> json) =>
      _$HighlightRangeFromJson(json);
}
