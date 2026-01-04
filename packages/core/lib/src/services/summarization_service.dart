import 'package:synapse_core/src/models/ai_memo.dart';
import 'package:synapse_core/src/models/summarization_result.dart';

/// AIプロバイダーの種類
enum AIProvider {
  /// Google Gemini
  gemini,

  /// OpenAI
  openai,

  /// Anthropic Claude
  claude,

  /// ローカル Ollama
  ollama,
}

/// AI プロバイダー設定
class AIProviderConfig {
  const AIProviderConfig({
    required this.provider,
    required this.apiKey,
    this.model,
    this.baseUrl,
  });

  final AIProvider provider;
  final String apiKey;
  final String? model;
  final String? baseUrl;

  /// デフォルトのモデル名を取得
  String get effectiveModel {
    if (model != null && model!.isNotEmpty) return model!;
    return switch (provider) {
      AIProvider.gemini => 'gemini-3-flash-preview',
      AIProvider.openai => 'gpt-4o-mini',
      AIProvider.claude => 'claude-3-5-haiku-latest',
      AIProvider.ollama => 'llama3.2',
    };
  }

  /// API エンドポイントを取得
  String get effectiveBaseUrl {
    if (baseUrl != null && baseUrl!.isNotEmpty) return baseUrl!;
    return switch (provider) {
      AIProvider.gemini =>
        'https://generativelanguage.googleapis.com/v1beta/models',
      AIProvider.openai => 'https://api.openai.com/v1',
      AIProvider.claude => 'https://api.anthropic.com/v1',
      AIProvider.ollama => 'http://localhost:11434/api',
    };
  }
}

/// 要約サービスの抽象インターフェース
abstract class SummarizationService {
  /// 単一のメモを要約
  Future<SummarizationResult> summarize(AIMemo memo);

  /// 複数のメモを一括要約
  Stream<BatchSummarizationProgress> summarizeBatch(List<AIMemo> memos);

  /// 要約が利用可能かどうか
  Future<bool> isAvailable();

  /// API接続をテスト
  Future<bool> testConnection();
}
