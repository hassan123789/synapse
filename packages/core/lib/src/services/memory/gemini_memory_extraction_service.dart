import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;
import 'package:synapse_core/src/models/memory_fact.dart';
import 'package:synapse_core/src/models/message.dart';
import 'package:synapse_core/src/services/memory/memory_extraction_service.dart';
import 'package:synapse_core/src/utils/logger/logging.dart';
import 'package:uuid/uuid.dart';

/// Gemini API を使用した事実抽出サービス実装
///
/// 会話テキストからユーザーに関する事実（Facts）を自動抽出する。
/// Mem0パターンに基づくSelf-editing Memory システム。
///
/// ## 使用モデル
/// - gemini-3-flash-preview: 1Mトークンコンテキスト、$0.50/$3.00 per 1M
///
/// ## 抽出アルゴリズム
/// 1. 会話テキストを前処理（ノイズ除去）
/// 2. Gemini API で JSON 形式の事実リストを抽出
/// 3. 信頼度スコアに基づいてフィルタリング
/// 4. 既存事実との統合（Self-editing）
class GeminiMemoryExtractionService implements MemoryExtractionService {
  GeminiMemoryExtractionService({
    required this.apiKey,
    this.model = 'gemini-3-flash-preview',
    http.Client? httpClient,
    this.minConfidence = 0.6,
  }) : _httpClient = httpClient ?? http.Client();

  final String apiKey;
  final String model;
  final http.Client _httpClient;
  final double minConfidence;

  static const _baseUrl =
      'https://generativelanguage.googleapis.com/v1beta/models';

  static const _uuid = Uuid();

  static const _logger = Logger(
    'GeminiMemoryExtractionService',
    category: LogCategory.network,
  );

  /// リトライ設定
  static const _maxRetries = 3;
  static const _initialDelayMs = 1000;

  final _random = Random();

  /// JSON Schema for Structured Output（事実抽出用）
  static const Map<String, Object> _factExtractionSchema = {
    'type': 'OBJECT',
    'properties': {
      'facts': {
        'type': 'ARRAY',
        'items': {
          'type': 'OBJECT',
          'properties': {
            'content': {
              'type': 'STRING',
              'description': '抽出された事実（例: "ダークモードを好む"）',
            },
            'category': {
              'type': 'STRING',
              'enum': [
                'preference',
                'personal',
                'work',
                'interest',
                'skill',
                'goal',
                'other',
              ],
              'description': '事実のカテゴリ',
            },
            'confidence': {
              'type': 'NUMBER',
              'description': '信頼度スコア（0.0-1.0）',
            },
            'source_text': {
              'type': 'STRING',
              'description': '抽出元の会話テキスト（短く引用）',
            },
          },
          'required': ['content', 'category', 'confidence'],
        },
        'description': 'ユーザーに関する事実のリスト',
      },
    },
    'required': ['facts'],
  };

  @override
  Future<bool> isAvailable() async {
    return apiKey.isNotEmpty;
  }

  @override
  Future<List<MemoryFact>> extractFacts(
    List<Message> messages, {
    String? sourceMemoryId,
  }) async {
    if (messages.isEmpty) return [];

    // メッセージをテキストに変換
    final text = messages
        .map((m) {
          final role = m.role == MessageRole.user ? 'User' : 'AI';
          return '$role: ${m.content}';
        })
        .join('\n\n');

    return extractFactsFromText(text, sourceMemoryId: sourceMemoryId);
  }

  @override
  Future<List<MemoryFact>> extractFactsFromText(
    String text, {
    String? sourceMemoryId,
  }) async {
    if (text.trim().isEmpty) return [];

    final prompt = _buildExtractionPrompt(text);

    try {
      final response = await _callWithRetry(() => _callGeminiAPI(prompt));
      final facts = _parseFactsResponse(response, sourceMemoryId);

      _logger.info(
        'Facts extracted',
        data: {
          'inputLength': text.length,
          'factsCount': facts.length,
          'sourceMemoryId': sourceMemoryId,
        },
      );

      return facts;
    } catch (e, stackTrace) {
      _logger.error(
        'Failed to extract facts',
        error: e,
        stackTrace: stackTrace,
      );
      return [];
    }
  }

  @override
  Future<FactMergeResult> mergeWithExisting(
    List<MemoryFact> newFacts,
    List<MemoryFact> existingFacts,
  ) async {
    final added = <MemoryFact>[];
    final updated = <FactUpdate>[];
    final conflicts = <FactConflict>[];
    final unchanged = <MemoryFact>[];

    for (final newFact in newFacts) {
      // 同じカテゴリの既存事実を探す
      final similar = _findSimilarFact(newFact, existingFacts);

      if (similar == null) {
        // 新規追加
        added.add(newFact);
      } else if (_isContradicting(newFact, similar)) {
        // 矛盾を検出
        conflicts.add(
          FactConflict(
            existingFact: similar,
            newFact: newFact,
            conflictReason: '同じカテゴリで異なる内容を検出',
          ),
        );
      } else if (_shouldUpdate(newFact, similar)) {
        // 更新
        updated.add(
          FactUpdate(
            oldFact: similar,
            newFact: newFact.copyWith(id: similar.id),
            changeReason: 'より高い信頼度の情報を検出',
          ),
        );
      } else {
        unchanged.add(similar);
      }
    }

    return FactMergeResult(
      addedFacts: added,
      updatedFacts: updated,
      conflictingFacts: conflicts,
      unchangedFacts: unchanged,
    );
  }

  /// 事実抽出用プロンプトを構築
  String _buildExtractionPrompt(String text) {
    return '''
あなたはユーザープロファイル抽出の専門家です。
以下の会話から、ユーザーに関する事実（Facts）を抽出してください。

## 抽出ルール
1. ユーザー（User）の発言から事実を抽出する
2. AIの発言は文脈理解のみに使用する
3. 推測ではなく、明示的に述べられた情報のみを抽出
4. 各事実は1つの独立した情報として記録
5. 信頼度は発言の明確さに基づいて0.0-1.0で評価

## カテゴリ
- preference: 好み・嗜好（"ダークモードが好き"）
- personal: 個人情報（"東京在住"）
- work: 仕事関連（"Flutter開発者"）
- interest: 興味・関心（"機械学習に興味がある"）
- skill: スキル・能力（"Python歴3年"）
- goal: 目標（"アプリをリリースしたい"）
- other: その他

## 会話テキスト
$text

## 出力形式
JSON形式で事実のリストを出力してください。
''';
  }

  /// Gemini API 呼び出し
  Future<Map<String, dynamic>> _callGeminiAPI(String prompt) async {
    final url = '$_baseUrl/$model:generateContent?key=$apiKey';

    final response = await _httpClient.post(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'contents': [
          {
            'parts': [
              {'text': prompt},
            ],
          },
        ],
        'generationConfig': {
          'temperature': 0.2,
          'topP': 0.8,
          'maxOutputTokens': 4096,
          'responseMimeType': 'application/json',
          'responseSchema': _factExtractionSchema,
        },
      }),
    );

    if (response.statusCode == 429) {
      throw _RateLimitException('Rate limit exceeded');
    }

    if (response.statusCode != 200) {
      throw _ApiException(
        'API request failed',
        statusCode: response.statusCode,
        body: response.body,
      );
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final candidates = json['candidates'] as List?;
    if (candidates == null || candidates.isEmpty) {
      throw _ApiException('No candidates in response', body: response.body);
    }

    final candidate = candidates[0] as Map<String, dynamic>;
    final content = candidate['content'] as Map<String, dynamic>?;
    final parts = content?['parts'] as List<dynamic>?;
    if (parts == null || parts.isEmpty) {
      throw _ApiException('No parts in response', body: response.body);
    }

    final text = (parts[0] as Map<String, dynamic>)['text'] as String?;
    if (text == null) {
      throw _ApiException('No text in response', body: response.body);
    }

    return jsonDecode(text) as Map<String, dynamic>;
  }

  /// レスポンスをパースして MemoryFact リストに変換
  List<MemoryFact> _parseFactsResponse(
    Map<String, dynamic> response,
    String? sourceMemoryId,
  ) {
    final factsJson = response['facts'] as List<dynamic>?;
    if (factsJson == null) return [];

    final now = DateTime.now();
    final results = <MemoryFact>[];

    for (final factJson in factsJson) {
      final fact = factJson as Map<String, dynamic>;
      final confidence = (fact['confidence'] as num?)?.toDouble() ?? 0.5;

      // 信頼度が閾値未満はスキップ
      if (confidence < minConfidence) continue;

      final categoryStr = fact['category'] as String? ?? 'other';
      final category = _parseCategory(categoryStr);

      results.add(
        MemoryFact(
          id: _uuid.v4(),
          content: fact['content'] as String? ?? '',
          category: category,
          confidence: confidence,
          sourceMemoryId: sourceMemoryId,
          sourceText: fact['source_text'] as String?,
          createdAt: now,
          updatedAt: now,
        ),
      );
    }

    return results;
  }

  /// カテゴリ文字列をEnumに変換
  FactCategory _parseCategory(String categoryStr) {
    switch (categoryStr.toLowerCase()) {
      case 'preference':
        return FactCategory.preference;
      case 'personal':
        return FactCategory.personal;
      case 'work':
        return FactCategory.work;
      case 'interest':
        return FactCategory.interest;
      case 'skill':
        return FactCategory.skill;
      case 'goal':
        return FactCategory.goal;
      default:
        return FactCategory.other;
    }
  }

  /// 類似する事実を検索
  MemoryFact? _findSimilarFact(
    MemoryFact newFact,
    List<MemoryFact> existingFacts,
  ) {
    // 同じカテゴリで内容が類似するものを探す
    for (final existing in existingFacts) {
      if (existing.category == newFact.category) {
        // 簡易的な類似度チェック（将来的にはEmbeddingで比較）
        final similarity = _calculateTextSimilarity(
          newFact.content,
          existing.content,
        );
        if (similarity > 0.7) {
          return existing;
        }
      }
    }
    return null;
  }

  /// 矛盾チェック
  bool _isContradicting(MemoryFact newFact, MemoryFact existingFact) {
    // 同じカテゴリで内容が明らかに異なる場合
    final similarity = _calculateTextSimilarity(
      newFact.content,
      existingFact.content,
    );
    return similarity < 0.3 && newFact.category == existingFact.category;
  }

  /// 更新すべきかどうか
  bool _shouldUpdate(MemoryFact newFact, MemoryFact existingFact) {
    return newFact.confidence > existingFact.confidence;
  }

  /// テキスト類似度を計算（簡易版）
  double _calculateTextSimilarity(String textA, String textB) {
    final wordsA = textA.toLowerCase().split(RegExp(r'\s+'));
    final wordsB = textB.toLowerCase().split(RegExp(r'\s+'));

    final intersection = wordsA.where(wordsB.contains).toSet().length;
    final union = {...wordsA, ...wordsB}.length;

    return union > 0 ? intersection / union : 0.0;
  }

  /// Exponential Backoff でリトライ
  Future<T> _callWithRetry<T>(Future<T> Function() apiCall) async {
    for (var attempt = 0; attempt < _maxRetries; attempt++) {
      try {
        return await apiCall();
      } on _RateLimitException {
        if (attempt < _maxRetries - 1) {
          final delay = _initialDelayMs * pow(2, attempt).toInt();
          final jitter = _random.nextInt(delay);
          await Future<void>.delayed(Duration(milliseconds: delay + jitter));
        } else {
          rethrow;
        }
      }
    }
    throw Exception('Max retries exceeded');
  }
}

class _RateLimitException implements Exception {
  _RateLimitException(this.message);
  final String message;
}

class _ApiException implements Exception {
  _ApiException(this.message, {this.statusCode, this.body});
  final String message;
  final int? statusCode;
  final String? body;
}
