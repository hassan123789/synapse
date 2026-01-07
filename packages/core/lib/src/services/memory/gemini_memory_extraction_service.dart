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

  /// JSON Schema for CRUD Decision（Mem0パターン）
  static const Map<String, Object> _crudDecisionSchema = {
    'type': 'OBJECT',
    'properties': {
      'decisions': {
        'type': 'ARRAY',
        'items': {
          'type': 'OBJECT',
          'properties': {
            'action': {
              'type': 'STRING',
              'enum': ['ADD', 'UPDATE', 'DELETE', 'NONE'],
              'description': '実行するアクション',
            },
            'new_fact_index': {
              'type': 'INTEGER',
              'description': '新しい事実のインデックス（ADDまたはUPDATE時）',
            },
            'existing_fact_id': {
              'type': 'STRING',
              'description': '既存事実のID（UPDATEまたはDELETE時）',
            },
            'merged_content': {
              'type': 'STRING',
              'description': 'UPDATE時の統合された内容',
            },
            'reason': {
              'type': 'STRING',
              'description': '判定理由',
            },
          },
          'required': ['action', 'reason'],
        },
        'description': 'CRUD判定結果のリスト',
      },
    },
    'required': ['decisions'],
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
    // 既存事実が空の場合は全て新規追加
    if (existingFacts.isEmpty) {
      return FactMergeResult(
        addedFacts: newFacts,
        updatedFacts: [],
        conflictingFacts: [],
        unchangedFacts: [],
      );
    }

    // 新しい事実が空の場合は何もしない
    if (newFacts.isEmpty) {
      return FactMergeResult(
        addedFacts: [],
        updatedFacts: [],
        conflictingFacts: [],
        unchangedFacts: [],
      );
    }

    try {
      // AI-Driven CRUD判定（Mem0パターン）
      final decisions = await _getCrudDecisions(newFacts, existingFacts);
      return _processCrudDecisions(decisions, newFacts, existingFacts);
    } catch (e) {
      _logger.warning(
        'AI CRUD decision failed, falling back to heuristics',
        error: e,
      );
      // フォールバック: ヒューリスティック判定
      return _heuristicMerge(newFacts, existingFacts);
    }
  }

  /// AI-Driven CRUD判定を実行
  Future<List<_CrudDecision>> _getCrudDecisions(
    List<MemoryFact> newFacts,
    List<MemoryFact> existingFacts,
  ) async {
    final prompt = _buildCrudDecisionPrompt(newFacts, existingFacts);
    final url = Uri.parse('$_baseUrl/$model:generateContent?key=$apiKey');

    final response = await _callWithRetry(() async {
      return _httpClient.post(
        url,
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
            'responseMimeType': 'application/json',
            'responseSchema': _crudDecisionSchema,
            'temperature': 0.1, // 低めで一貫性を重視
          },
        }),
      );
    });

    final json = _extractJsonFromResponse(response);
    return _parseCrudDecisions(json);
  }

  /// Gemini APIレスポンスからJSONを抽出
  Map<String, dynamic> _extractJsonFromResponse(http.Response response) {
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

  /// CRUD判定レスポンスをパース
  List<_CrudDecision> _parseCrudDecisions(Map<String, dynamic> response) {
    final decisionsJson = response['decisions'] as List<dynamic>?;
    if (decisionsJson == null) return [];

    return decisionsJson.map((d) {
      final decision = d as Map<String, dynamic>;
      return _CrudDecision(
        action: _CrudAction.fromString(decision['action'] as String? ?? 'NONE'),
        newFactIndex: decision['new_fact_index'] as int?,
        existingFactId: decision['existing_fact_id'] as String?,
        mergedContent: decision['merged_content'] as String?,
        reason: decision['reason'] as String? ?? '',
      );
    }).toList();
  }

  /// CRUD判定結果を処理
  FactMergeResult _processCrudDecisions(
    List<_CrudDecision> decisions,
    List<MemoryFact> newFacts,
    List<MemoryFact> existingFacts,
  ) {
    final added = <MemoryFact>[];
    final updated = <FactUpdate>[];
    final conflicts = <FactConflict>[];
    final unchanged = <MemoryFact>[];
    final deletedIds = <String>{};

    for (final decision in decisions) {
      switch (decision.action) {
        case _CrudAction.add:
          if (decision.newFactIndex != null &&
              decision.newFactIndex! < newFacts.length) {
            added.add(newFacts[decision.newFactIndex!]);
            _logger.debug('ADD: ${newFacts[decision.newFactIndex!].content}');
          }

        case _CrudAction.update:
          final existingFact = existingFacts.firstWhere(
            (f) => f.id == decision.existingFactId,
            orElse: () => throw StateError('Existing fact not found'),
          );
          if (decision.newFactIndex != null &&
              decision.newFactIndex! < newFacts.length) {
            final newFact = newFacts[decision.newFactIndex!];
            final mergedContent = decision.mergedContent ?? newFact.content;
            updated.add(
              FactUpdate(
                oldFact: existingFact,
                newFact: newFact.copyWith(
                  id: existingFact.id,
                  content: mergedContent,
                ),
                changeReason: decision.reason,
              ),
            );
            _logger.debug('UPDATE: ${existingFact.content} -> $mergedContent');
          }

        case _CrudAction.delete:
          if (decision.existingFactId != null) {
            deletedIds.add(decision.existingFactId!);
            final existingFact = existingFacts.firstWhere(
              (f) => f.id == decision.existingFactId,
              orElse: () => throw StateError('Existing fact not found'),
            );
            // DELETE + 新しい事実がある場合はconflict扱い
            if (decision.newFactIndex != null &&
                decision.newFactIndex! < newFacts.length) {
              conflicts.add(
                FactConflict(
                  existingFact: existingFact,
                  newFact: newFacts[decision.newFactIndex!],
                  conflictReason: decision.reason,
                ),
              );
              _logger.debug(
                'CONFLICT: ${existingFact.content} vs ${newFacts[decision.newFactIndex!].content}',
              );
            }
          }

        case _CrudAction.none:
          // 重複として無視
          if (decision.newFactIndex != null &&
              decision.newFactIndex! < newFacts.length) {
            _logger.debug(
              'NONE (duplicate): ${newFacts[decision.newFactIndex!].content}',
            );
          }
          if (decision.existingFactId != null) {
            final existingFact = existingFacts.firstWhere(
              (f) => f.id == decision.existingFactId,
              orElse: () => throw StateError('Existing fact not found'),
            );
            unchanged.add(existingFact);
          }
      }
    }

    return FactMergeResult(
      addedFacts: added,
      updatedFacts: updated,
      conflictingFacts: conflicts,
      unchangedFacts: unchanged,
    );
  }

  /// フォールバック: ヒューリスティック判定
  FactMergeResult _heuristicMerge(
    List<MemoryFact> newFacts,
    List<MemoryFact> existingFacts,
  ) {
    final added = <MemoryFact>[];
    final updated = <FactUpdate>[];
    final conflicts = <FactConflict>[];
    final unchanged = <MemoryFact>[];

    for (final newFact in newFacts) {
      final similar = _findSimilarFact(newFact, existingFacts);

      if (similar == null) {
        added.add(newFact);
      } else if (_isContradicting(newFact, similar)) {
        conflicts.add(
          FactConflict(
            existingFact: similar,
            newFact: newFact,
            conflictReason: '同じカテゴリで異なる内容を検出',
          ),
        );
      } else if (_shouldUpdate(newFact, similar)) {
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

  /// CRUD判定用プロンプトを構築（Mem0パターン）
  ///
  /// 参考: https://github.com/mem0ai/mem0/blob/main/mem0/configs/prompts.py
  String _buildCrudDecisionPrompt(
    List<MemoryFact> newFacts,
    List<MemoryFact> existingFacts,
  ) {
    // 新しい事実をインデックス付きで整形
    final newFactsText = newFacts
        .asMap()
        .entries
        .map((e) {
          return '[${e.key}] ${e.value.content} (category: ${e.value.category.name}, confidence: ${e.value.confidence.toStringAsFixed(2)})';
        })
        .join('\n');

    // 既存事実をID付きで整形
    final existingFactsText = existingFacts
        .map((f) {
          return '[${f.id}] ${f.content} (category: ${f.category.name})';
        })
        .join('\n');

    return '''
あなたはメモリシステムの管理者です。新しく抽出された事実と既存の事実を比較し、各事実についてCRUD操作を決定してください。

## 判定基準（Mem0パターン）

1. **ADD**: 新しい事実が既存のどの事実とも重複しない場合
2. **UPDATE**: 新しい事実が既存の事実を更新・拡張する場合
   - 例: "Pythonが得意" → "Python歴5年で機械学習が専門"
   - 意味的に同じ事柄のより詳細な情報
3. **DELETE**: 新しい事実が既存の事実と矛盾し、既存を無効化する場合
   - 例: "東京在住" → "大阪に引っ越した"
4. **NONE**: 新しい事実が既存の事実と完全に重複する場合
   - 例: "ダークモードが好き" ≈ "暗いテーマを好む"（言い回しが違うだけ）

## 重要ルール
- 表現が異なるだけで同じ意味の事実は**重複**と判断してNONE
- 同じカテゴリ内で相反する情報がある場合はDELETE + ADD
- 情報の追加・詳細化はUPDATEとして統合する
- 矛盾検出は慎重に（異なるコンテキストの可能性を考慮）

## 既存の事実
$existingFactsText

## 新しく抽出された事実
$newFactsText

各新しい事実について、適切なアクションを決定してください。
''';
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

/// CRUD操作の種類（Mem0パターン）
enum _CrudAction {
  add,
  update,
  delete,
  none
  ;

  static _CrudAction fromString(String value) {
    switch (value.toUpperCase()) {
      case 'ADD':
        return _CrudAction.add;
      case 'UPDATE':
        return _CrudAction.update;
      case 'DELETE':
        return _CrudAction.delete;
      default:
        return _CrudAction.none;
    }
  }
}

/// CRUD判定結果
class _CrudDecision {
  _CrudDecision({
    required this.action,
    required this.reason,
    this.newFactIndex,
    this.existingFactId,
    this.mergedContent,
  });

  final _CrudAction action;
  final int? newFactIndex;
  final String? existingFactId;
  final String? mergedContent;
  final String reason;
}
