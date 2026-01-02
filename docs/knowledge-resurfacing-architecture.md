# 🏆 Synapse 世界最高水準 知識再発見システム設計書

> **作成日**: 2026 年 1 月 2 日
> **バージョン**: 1.0
> **ステータス**: 設計提案

---

## 目次

1. [ビジョン](#1-ビジョン思考パートナーとしてのsynapse)
2. [競合分析](#2-競合分析2026年1月時点)
3. [6 つの柱](#3-6つの柱state-of-the-art-2026)
4. [技術スタック](#4-技術スタック2026年1月推奨)
5. [データベーススキーマ](#5-データベーススキーマ拡張案)
6. [実装ロードマップ](#6-実装ロードマップ)
7. [UX プロトタイプ](#7-uxプロトタイプ概念)
8. [差別化ポイント](#8-差別化ポイント競合との比較)

---

## 1. ビジョン：「思考パートナー」としての Synapse

### 解決する問題

> 「古い情報へのアクセスの労力を最小化し、忘却した情報もパッと見で見出しを見て思い出し、それにアクセスしようと思えれば古い情報でもデータに埋もれず情報資産として有効活用できる」

### 目標

ユーザーが「古い会話データ」を埋もれさせず、**ゼロ労力**で過去の知識を活用できる環境を構築する。

### キーコンセプト

- **Remembering is so yesterday** (Mem.ai): 覚えることから解放
- **Serendipitous Discovery**: 偶発的な再発見の喜び
- **Spaced Repetition**: 科学的な記憶定着
- **Context-Aware Surfacing**: 文脈に応じたプロアクティブ提示

---

## 2. 競合分析（2026 年 1 月時点）

### 主要プレイヤー

| 製品                   | 強み                                           | 弱点                           | Synapse が超える点                    |
| ---------------------- | ---------------------------------------------- | ------------------------------ | ------------------------------------- |
| **Readwise**           | Spaced Repetition + Daily Review               | 有料($8.99/月)、AI 会話非対応  | AI 会話特化 + FSRS-6 最新アルゴリズム |
| **Mem.ai 2.0**         | AI 自動整理 + Semantic Search + "Heads Up"機能 | オンライン必須、有料           | 完全ローカル優先 + プライバシー保証   |
| **Notion 3.0**         | AI Agents (20 分自律作業)、100M+ユーザー       | 重量級、汎用すぎる             | 軽量 + AI 会話専用最適化              |
| **Apple Intelligence** | Context-Aware + On-Device 処理                 | Apple 限定                     | クロスプラットフォーム + オープン     |
| **Anki**               | 強力な SRS (SM-2)                              | 急峻な学習曲線、手動カード作成 | 自動カード生成 + モダン UX            |

### Readwise 詳細分析

**Mastery アルゴリズム**:

- Half-life based decay algorithm（確率的半減期）
- 初期半減期: Soon=7 日、Later=14 日、Someday=28 日
- 想起確率 50%以下で Daily Review に再表示

**Daily Review 構造**:

1. 前半: 未処理ハイライト（ランダム再表示）
2. 後半: Mastery カード（間隔反復アルゴリズム）

**学び**: Tuning 機能（ソースごとの確率重み調整）は強力

### Mem.ai 2.0 詳細分析

**コア機能**:

- AI-Powered Organization: タグ不要の自動分類
- Mem Chat: ノートに基づく Q&A
- Smart Search: 自然言語クエリ
- Related Notes: 文脈関連ノート表示
- Collections: AI 自動グルーピング
- "Heads Up": 入力中の関連情報サーフェシング

**アーキテクチャ**:

- Pillar 1: Vector Databases for Semantic Search
- Pillar 2: Knowledge Graphs for Relationships

---

## 3. 6 つの柱（State-of-the-Art 2026）

### 🔮 Pillar 1: FSRS-6 間隔反復スケジューリング

#### なぜ FSRS？

- **SM-2（Anki）の後継**: より精密な記憶モデル
- **学術的裏付け**: IEEE TKDE / ACM KDD 査読済み論文
- **21 パラメータ**: DSR モデル（Difficulty, Stability, Retrievability）

#### FSRS vs 従来アルゴリズム

| 特性           | SM-2 (Anki) | Readwise         | FSRS-6          |
| -------------- | ----------- | ---------------- | --------------- |
| パラメータ数   | 少数固定    | 3 段階固定       | 21 パラメータ   |
| 適応性         | 低          | 中               | 高（機械学習）  |
| 忘却曲線モデル | 指数関数    | 半減期           | Power-law decay |
| ユーザー適応   | なし        | 手動チューニング | 自動最適化可能  |

#### 忘却曲線の数学モデル

```
R(t, S) = (1 + factor × t / S)^(-w₂₀)

where:
  R = 想起確率 (Retrievability)
  t = 経過時間
  S = 安定性 (Stability)
  factor, w₂₀ = 学習済みパラメータ
```

#### Dart 実装

```dart
// fsrs: ^2.0.1 (pub.dev)
import 'package:fsrs/fsrs.dart';

// スケジューラ初期化
final scheduler = Scheduler(
  parameters: [
    // 21個のモデルパラメータ（デフォルト値）
    0.2172, 1.1771, 3.2602, 16.1507, 7.0114, 0.57, 2.0966, 0.0069,
    1.5261, 0.112, 1.0178, 1.849, 0.1133, 0.3127, 2.2934, 0.2191,
    3.0004, 0.7536, 0.3332, 0.1437, 0.2,
  ],
  desiredRetention: 0.9, // 90%記憶保持率
  learningSteps: [Duration(minutes: 1), Duration(minutes: 10)],
  relearningSteps: [Duration(minutes: 10)],
  maximumInterval: 36500, // 約100年
  enableFuzzing: true, // ±数日のランダム化で集中防止
);

// カード作成
final card = Card(cardId: memoId);

// レビュー評価
// Rating.again (1) = 忘れた
// Rating.hard (2) = 苦労して思い出した
// Rating.good (3) = 少し考えて思い出した
// Rating.easy (4) = 即座に思い出した
final (:card, :reviewLog) = scheduler.reviewCard(card, Rating.good);

print("次回レビュー: ${card.due}");
print("想起確率: ${scheduler.getCardRetrievability(card)}");

// シリアライズ（DB保存用）
final cardMap = card.toMap();
final restoredCard = Card.fromMap(cardMap);
```

#### カード状態遷移

```
┌─────────────┐     Good/Easy     ┌─────────────┐
│   Learning  │ ──────────────── │   Review    │
│  (新規学習)  │                   │  (復習)     │
└─────────────┘                   └─────────────┘
       ↑                                 │
       │                                 │ Again
       │           ┌─────────────┐       │
       └────────── │ Relearning  │ ←─────┘
                   │ (再学習)     │
                   └─────────────┘
```

---

### 🔍 Pillar 2: Semantic Vector Search（ローカル優先）

#### 2026 年技術オプション

| 技術                      | 用途                      | プラットフォーム   | 成熟度            |
| ------------------------- | ------------------------- | ------------------ | ----------------- |
| **sqlite-vec**            | SQLite 拡張でベクトル検索 | 全プラットフォーム | ⭐⭐⭐⭐ 本番可能 |
| **ai_edge_rag**           | Flutter MediaPipe RAG     | Android 限定       | ⭐⭐ 2 ヶ月前公開 |
| **Gemma/Gecko embedding** | ローカル埋め込み生成      | GPU 推奨           | ⭐⭐⭐            |
| **Gemini API**            | クラウド埋め込み          | オンライン         | ⭐⭐⭐⭐⭐        |

#### Windows Desktop 戦略

```
┌─────────────────────────────────────────────────┐
│ Embedding Generation Options                    │
├─────────────────────────────────────────────────┤
│                                                 │
│ Option A: Gemini API (text-embedding-004)       │
│   ✅ 高品質768次元埋め込み                       │
│   ✅ 簡単な実装                                  │
│   ❌ インターネット必須                          │
│   ❌ API料金                                     │
│                                                 │
│ Option B: ONNX Runtime (all-MiniLM-L6-v2)       │
│   ✅ 完全オフライン                              │
│   ✅ 無料                                        │
│   ❌ モデルファイル配布必要（~80MB）             │
│   ❌ FFI実装が必要                               │
│                                                 │
│ Option C: Hybrid（推奨）                         │
│   ✅ 起動時にGemini APIで埋め込み生成            │
│   ✅ SQLiteにキャッシュ                          │
│   ✅ オフライン時はキャッシュ利用                │
│   ✅ ベストバランス                              │
│                                                 │
└─────────────────────────────────────────────────┘
```

#### ai_edge_rag パッケージ概要

```dart
// ai_edge_rag: ^0.0.1 (Android限定)
import 'package:ai_edge_rag/ai_edge_rag.dart';

final aiEdgeRag = AiEdgeRag.instance;

// LLM初期化
await aiEdgeRag.initialize(
  modelPath: '/path/to/model.task',
  maxTokens: 512,
  temperature: 0.7,
);

// 埋め込みモデル作成
await aiEdgeRag.createEmbeddingModel(
  tokenizerModelPath: '/path/to/tokenizer.model',
  embeddingModelPath: '/path/to/embedding.bin',
  modelType: EmbeddingModelType.gemma,
  vectorStore: VectorStore.sqlite, // 永続化
);

// ドキュメント追加（自動チャンキング）
await aiEdgeRag.memorizeChunkedText(
  conversationContent,
  chunkSize: 512,
  chunkOverlap: 50,
);

// RAG検索
final stream = aiEdgeRag.generateResponseAsync(
  'Flutterの状態管理について',
  topK: 3,
  minSimilarityScore: 0.3,
);
```

#### ベクトル類似度検索アルゴリズム

```
1. クエリテキスト → 埋め込みベクトル変換
2. 全メモ埋め込みとのコサイン類似度計算
3. 上位k件を返却

similarity(A, B) = (A · B) / (||A|| × ||B||)
```

---

### 📋 Pillar 3: Daily Flashback（毎日の再発見）

#### 構成要素

```
┌──────────────────────────────────────────────────────────┐
│                    DAILY FLASHBACK                       │
│                   「今日の振り返り」                      │
├──────────────────────────────────────────────────────────┤
│                                                          │
│ Section 1: 🎲 Serendipity Cards (3-5枚)                  │
│   └─ 完全ランダム再表示                                   │
│   └─ 「あ、こんな会話してた！」の驚き                     │
│   └─ 新鮮な視点での再発見                                 │
│                                                          │
│ Section 2: 📅 Time Capsule (2-3枚)                       │
│   └─ 「1年前の今日」                                     │
│   └─ 「1ヶ月前の今日」                                   │
│   └─ 「1週間前の今日」                                   │
│   └─ Facebookの「過去の思い出」方式                      │
│                                                          │
│ Section 3: 🧠 Spaced Repetition (FSRS-6) (3-5枚)         │
│   └─ ピン留め or 重要タグ付きメモ                        │
│   └─ 忘却曲線に基づく最適タイミング                      │
│   └─ ユーザーフィードバックで適応                        │
│                                                          │
│ Section 4: 🔗 Related Discovery (2-3枚)                  │
│   └─ 最近見たメモと意味的に関連                          │
│   └─ ベクトル類似度 > 0.7                                │
│   └─ 「これも関係あるかも？」                            │
│                                                          │
└──────────────────────────────────────────────────────────┘
```

#### 設計原則

1. **1 日 5 分**で完了できる量（8-12 枚）
2. **低摩擦**: 開くだけで始まる、タップ/スワイプで進む
3. **達成感**: プログレスバー、完了メッセージ
4. **柔軟性**: スキップ可能、後で見る

#### Readwise からの学び

- **Probability Tuning**: ソースごとの表示確率調整
- **Progressive Summarization**: ハイライト部分の段階的強調
- **Mastery Conversion**: パッシブ → アクティブリコール変換

---

### 📝 Pillar 4: AI Auto-Summary（自動要約）

#### 会話インポート時の自動処理パイプライン

```
┌──────────────────────────────────────────────────┐
│  Original Conversation                           │
│  (Copilot/Claude/ChatGPT からインポート)          │
│  └─ 2000-5000 tokens                             │
└──────────────────────────────────────────────────┘
                    ↓ LLM処理 (Gemini/GPT-4o-mini)
┌──────────────────────────────────────────────────┐
│  Auto-Generated Metadata                         │
├──────────────────────────────────────────────────┤
│                                                  │
│  📌 Title: "React Hooksの依存配列問題解決"        │
│     └─ 会話の本質を15文字以内で                   │
│                                                  │
│  📋 Summary: 3文要約                              │
│     └─ 何について / 何がわかった / 結論           │
│                                                  │
│  💡 Key Insights: 箇条書き3点                     │
│     └─ 最も重要な学び                             │
│                                                  │
│  🏷️ Tags: [react, hooks, useEffect, debugging]   │
│     └─ 自動生成タグ（英語、5個まで）              │
│                                                  │
│  ❓ Follow-up Questions: 未解決の疑問             │
│     └─ 次に調べるべきこと                         │
│                                                  │
│  🔗 Related Concepts:                             │
│     └─ 関連する概念/技術                          │
│                                                  │
└──────────────────────────────────────────────────┘
```

#### プロンプトテンプレート

```markdown
あなたは個人知識管理アシスタントです。以下の AI 会話を分析し、
将来の自分が素早く内容を思い出せるようにメタデータを生成してください。

## 出力形式（JSON）

{
"title": "15 文字以内の日本語タイトル",
"summary": "3 文以内の日本語要約",
"keyInsights": ["学び 1", "学び 2", "学び 3"],
"tags": ["tag1", "tag2", "tag3", "tag4", "tag5"],
"followUpQuestions": ["疑問 1", "疑問 2"],
"relatedConcepts": ["概念 1", "概念 2"]
}

## 会話内容

{conversation_content}
```

#### 段階的要約（Progressive Summarization）

```
Level 0: 原文
Level 1: AI生成要約（3文）
Level 2: ユーザー編集/ハイライト
Level 3: 1文エッセンス（ユーザー作成）
```

---

### 🌐 Pillar 5: Knowledge Graph Visualization

#### Mem.ai 2.0 アーキテクチャ参考

- **Vector Database**: 意味的類似性
- **Knowledge Graph**: 明示的関係性

#### Synapse Knowledge Graph 設計

```
┌─────────────────────────────────────────────────────────┐
│                   KNOWLEDGE GRAPH                        │
├─────────────────────────────────────────────────────────┤
│                                                         │
│  Nodes (ノード):                                         │
│    └─ 各メモ = 1ノード                                   │
│    └─ ノードサイズ = 閲覧回数/重要度                      │
│    └─ ノード色 = プラットフォーム or タグ                │
│                                                         │
│  Edges (エッジ):                                         │
│    └─ 同じタグ共有 (weight: 0.5)                         │
│    └─ セマンティック類似度 > 0.8 (weight: similarity)    │
│    └─ 同日作成 (weight: 0.3)                             │
│    └─ 同週作成 (weight: 0.2)                             │
│    └─ 明示的リンク (weight: 1.0)                         │
│    └─ 同プロジェクト (weight: 0.7)                       │
│                                                         │
│  Visualization:                                          │
│    └─ Force-directed layout                              │
│    └─ Zoom/Pan/Select                                    │
│    └─ クリックでメモ詳細表示                              │
│    └─ ホバーで関連ノードハイライト                        │
│                                                         │
└─────────────────────────────────────────────────────────┘
```

#### Flutter 実装オプション

```dart
// graphview: ^1.2.0
import 'package:graphview/graphview.dart';

final graph = Graph()..isTree = false;

// ノード追加
for (final memo in memos) {
  graph.addNode(Node.Id(memo.id));
}

// エッジ追加（類似度に基づく）
for (final (memo1, memo2, similarity) in similarities) {
  if (similarity > 0.8) {
    graph.addEdge(
      Node.Id(memo1.id),
      Node.Id(memo2.id),
      paint: Paint()..strokeWidth = similarity * 3,
    );
  }
}

// Force-directed layout
final algorithm = FruchtermanReingoldAlgorithm();
```

#### ユースケース

1. **俯瞰表示**: 「自分の知識マップ」を可視化
2. **クラスター発見**: 「React と Flutter の知識が多い」
3. **ギャップ発見**: 「この分野の知識が薄い」
4. **関連ナビゲーション**: グラフをたどって探索

---

### 🔔 Pillar 6: Proactive Contextual Surfacing

#### Apple Intelligence / Context-Aware UX 参考

**2024-2025 年トレンド**:

- Context-Aware UX: ユーザー状況に応じた動的適応
- Predictive Intelligence: 行動予測による先回り提案
- Ambient Intelligence: 環境全体での知能統合

#### Synapse 実装

| トリガー             | アクション           | 詳細                                                |
| -------------------- | -------------------- | --------------------------------------------------- |
| **新メモ作成時**     | 関連メモ提案         | 「関連する過去の会話があります」トースト通知        |
| **検索入力中**       | Heads-Up 表示        | 入力キーワードに関連するメモをインライン表示        |
| **週次ダイジェスト** | サマリー通知         | 「今週のハイライト: 5 件の新しい学び」              |
| **長期未閲覧**       | リマインダー         | 「忘れていませんか？」30 日以上未閲覧のピン付きメモ |
| **類似質問検出**     | 過去回答表示         | 同じ質問を以前 AI に聞いていた場合に通知            |
| **起動時**           | Daily Flashback 招待 | 「今日のフラッシュバックを見ますか？」              |

#### 実装パターン

```dart
// 新メモ作成時の関連メモ検索
Future<void> onMemoCreated(Memo newMemo) async {
  final embedding = await generateEmbedding(newMemo.content);
  final related = await findSimilarMemos(embedding, topK: 3, threshold: 0.8);

  if (related.isNotEmpty) {
    showToast(
      '関連する過去の会話が ${related.length} 件あります',
      action: ToastAction(
        label: '見る',
        onPressed: () => showRelatedMemos(related),
      ),
    );
  }
}

// 類似質問検出
Future<void> onSearchQuery(String query) async {
  final embedding = await generateEmbedding(query);
  final similar = await findSimilarQuestions(embedding);

  if (similar.isNotEmpty && similar.first.similarity > 0.9) {
    showInlineSuggestion(
      '以前同じ質問をしました: "${similar.first.title}"',
    );
  }
}
```

---

## 4. 技術スタック（2026 年 1 月推奨）

### 新規依存関係

```yaml
# pubspec.yaml 追加
dependencies:
  # 間隔反復 (FSRS-6)
  fsrs: ^2.0.1

  # ベクトル検索（sqlite-vec拡張）
  # sqlite3_flutter_libs: ^0.5.0 経由でカスタムビルド

  # LLM API (埋め込み生成 + 要約)
  google_generative_ai: ^0.4.0 # Gemini
  # または
  openai_dart: ^0.3.0 # OpenAI

  # グラフ可視化
  graphview: ^1.2.0

  # デスクトップ通知
  local_notifier: ^0.1.0 # Windows/macOS/Linux

  # スケジューリング
  workmanager: ^0.5.0 # バックグラウンドタスク
```

### モバイル追加（将来）

```yaml
# On-device RAG (Android)
ai_edge_rag: ^0.0.1

# On-device LLM
ai_edge: ^0.0.1
```

### 開発ツール

```yaml
dev_dependencies:
  # テスト
  mocktail: ^1.0.0

  # パフォーマンス測定
  benchmark_harness: ^2.0.0
```

---

## 5. データベーススキーマ拡張案

### 新規テーブル

```dart
// packages/core または各アプリのtables.dart

// 1. FSRS スケジュール状態
class SpacedRepetitionCards extends Table {
  // メモへの参照
  IntColumn get memoId => integer().references(Memos, #id)();

  // FSRS状態
  RealColumn get stability => real().withDefault(const Constant(0))();
  RealColumn get difficulty => real().withDefault(const Constant(0))();
  IntColumn get state => integer().withDefault(const Constant(0))();
  // 0=New, 1=Learning, 2=Review, 3=Relearning

  // スケジュール
  DateTimeColumn get due => dateTime()();
  DateTimeColumn get lastReview => dateTime().nullable()();

  // 統計
  IntColumn get reps => integer().withDefault(const Constant(0))();
  IntColumn get lapses => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {memoId};
}

// 2. レビュー履歴
class ReviewLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get memoId => integer().references(Memos, #id)();

  DateTimeColumn get reviewedAt => dateTime()();
  IntColumn get rating => integer()();  // 1=Again, 2=Hard, 3=Good, 4=Easy

  // レビュー時の状態（分析用）
  RealColumn get stabilityBefore => real().nullable()();
  RealColumn get stabilityAfter => real().nullable()();
  IntColumn get scheduledDays => integer().nullable()();
  IntColumn get elapsedDays => integer().nullable()();
}

// 3. ベクトル埋め込み
class MemoEmbeddings extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get memoId => integer().references(Memos, #id)();

  // 埋め込みベクトル (768次元 float32 = 3072 bytes)
  BlobColumn get embedding => blob()();

  // チャンク情報（長い会話を分割）
  TextColumn get chunkText => text()();
  IntColumn get chunkIndex => integer().withDefault(const Constant(0))();

  // メタデータ
  TextColumn get embeddingModel => text().withDefault(const Constant('text-embedding-004'))();
  DateTimeColumn get createdAt => dateTime()();
}

// 4. AI生成メタデータ
class AiMetadata extends Table {
  IntColumn get memoId => integer().references(Memos, #id)();

  // 自動生成フィールド
  TextColumn get generatedTitle => text().nullable()();
  TextColumn get summary => text().nullable()();
  TextColumn get keyInsights => text().nullable()();  // JSON array
  TextColumn get autoTags => text().nullable()();      // JSON array
  TextColumn get followUpQuestions => text().nullable()();  // JSON array
  TextColumn get relatedConcepts => text().nullable()();    // JSON array

  // 生成メタ
  TextColumn get llmModel => text().nullable()();
  DateTimeColumn get generatedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {memoId};
}

// 5. Daily Flashback履歴
class FlashbackHistory extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get date => dateTime()();

  // 表示されたメモ
  TextColumn get shownMemoIds => text()();  // JSON array

  // ユーザー反応
  TextColumn get userResponses => text()();  // JSON: {memoId: "remembered"|"forgot"|"skipped"}

  // 完了状態
  BoolColumn get completed => boolean().withDefault(const Constant(false))();
}

// 6. メモ間リンク（Knowledge Graph用）
class MemoLinks extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get sourceMemoId => integer().references(Memos, #id)();
  IntColumn get targetMemoId => integer().references(Memos, #id)();

  // リンク種別
  TextColumn get linkType => text()();
  // 'manual', 'semantic', 'same_tag', 'same_project', 'temporal'

  // 強度（0.0-1.0）
  RealColumn get weight => real().withDefault(const Constant(0.5))();

  DateTimeColumn get createdAt => dateTime()();
}
```

### インデックス追加

```dart
// database.dart

@DriftDatabase(tables: [
  Memos,
  SpacedRepetitionCards,
  ReviewLogs,
  MemoEmbeddings,
  AiMetadata,
  FlashbackHistory,
  MemoLinks,
])
class AppDatabase extends _$AppDatabase {
  // ...
}

// マイグレーションでインデックス作成
// CREATE INDEX idx_srs_due ON spaced_repetition_cards(due);
// CREATE INDEX idx_embeddings_memo ON memo_embeddings(memo_id);
// CREATE INDEX idx_links_source ON memo_links(source_memo_id);
// CREATE INDEX idx_links_target ON memo_links(target_memo_id);
```

---

## 6. 実装ロードマップ

### Phase 1: 基礎（4 週間）

| 週  | 機能               | 詳細                                      | 優先度 |
| --- | ------------------ | ----------------------------------------- | ------ |
| 1-2 | Daily Flashback UI | ランダム + Time Capsule 表示              | 🔴 高  |
| 3-4 | FSRS-6 統合        | `fsrs` パッケージ導入、SRS カードテーブル | 🔴 高  |

### Phase 2: AI 強化（4 週間）

| 週  | 機能               | 詳細                            | 優先度 |
| --- | ------------------ | ------------------------------- | ------ |
| 5   | AI Auto-Summary    | Gemini API 連携、メタデータ生成 | 🟡 中  |
| 6-7 | Vector Embedding   | 埋め込み生成 + SQLite 保存      | 🟡 中  |
| 8   | Semantic Search UI | ベクトル検索インターフェース    | 🟡 中  |

### Phase 3: 可視化（3 週間）

| 週   | 機能                | 詳細                | 優先度 |
| ---- | ------------------- | ------------------- | ------ |
| 9-10 | Knowledge Graph     | グラフ構築 + 可視化 | 🟢 低  |
| 11   | Proactive Surfacing | 通知システム        | 🟢 低  |

### Phase 4: 最適化（2 週間）

| 週  | 機能           | 詳細                               | 優先度 |
| --- | -------------- | ---------------------------------- | ------ |
| 12  | パフォーマンス | 埋め込みキャッシュ、バッチ処理     | 🟡 中  |
| 13  | UX 改善        | ユーザーテスト、フィードバック反映 | 🟡 中  |

---

## 7. UX プロトタイプ概念

### Daily Flashback 画面

```
┌─────────────────────────────────────────┐
│  ☀️ おはようございます                    │
│  今日の Flashback: 8枚                   │
│                                         │
│  ┌─────────────────────────────────┐   │
│  │  🎲 Serendipity                  │   │
│  │                                  │   │
│  │  "Rustの所有権システムについて"    │   │
│  │  2024/08/15 with Copilot        │   │
│  │                                  │   │
│  │  💡 所有権は参照の安全性を       │   │
│  │  コンパイル時に保証する仕組み。   │   │
│  │  借用チェッカーが...             │   │
│  │                                  │   │
│  │  ← もう一度    覚えてる →        │   │
│  └─────────────────────────────────┘   │
│                                         │
│  ●○○○○○○○                            │
│  1/8                                    │
│                                         │
│  [スキップ] [すべて完了]                 │
└─────────────────────────────────────────┘
```

### メモ詳細画面（AI 強化版）

```
┌─────────────────────────────────────────┐
│  ← Back                    ⋮ Menu      │
├─────────────────────────────────────────┤
│                                         │
│  📌 React Hooksの依存配列問題           │
│  2024/12/15 · Copilot · 5min read      │
│                                         │
│  ┌─────────────────────────────────┐   │
│  │  📋 AI Summary                   │   │
│  │  useEffectの依存配列に関する     │   │
│  │  ベストプラクティスを学んだ。    │   │
│  │  ESLintルールの理由も理解。      │   │
│  └─────────────────────────────────┘   │
│                                         │
│  💡 Key Insights                        │
│  • 依存配列は必ず全ての依存を含める     │
│  • useCallbackで関数をメモ化            │
│  • exhaustive-depsルールを無効化しない  │
│                                         │
│  🏷️ react · hooks · useEffect          │
│                                         │
│  🔗 Related (3)                         │
│  ├─ "useCallbackの使い方"              │
│  ├─ "React再レンダリング最適化"         │
│  └─ "カスタムHooks設計"                 │
│                                         │
│  [📖 Full Conversation]                 │
│                                         │
└─────────────────────────────────────────┘
```

### Knowledge Graph 画面

```
┌─────────────────────────────────────────┐
│  🌐 Knowledge Graph                     │
│  Showing: 156 memos · 423 connections   │
├─────────────────────────────────────────┤
│                                         │
│      [React]                            │
│        /  \                             │
│    [Hooks] [Redux]                      │
│      |       |                          │
│  [useEffect][Zustand]                   │
│                  \                      │
│              [Flutter]──[Riverpod]      │
│                  |                      │
│              [Drift]                    │
│                                         │
│  ─────────────────────────────────────  │
│  Filter: All | React | Flutter | Rust   │
│  View: Graph | List | Timeline          │
└─────────────────────────────────────────┘
```

### Semantic Search 画面

```
┌─────────────────────────────────────────┐
│  🔍 "状態管理のベストプラクティス"       │
│                                         │
│  ┌─────────────────────────────────┐   │
│  │  Semantic Results (5)           │   │
│  └─────────────────────────────────┘   │
│                                         │
│  📄 "Riverpodの設計パターン"            │
│     Similarity: 94%                     │
│     2024/11/20 · Flutter               │
│                                         │
│  📄 "Reduxの正しい使い方"               │
│     Similarity: 89%                     │
│     2024/10/15 · React                 │
│                                         │
│  📄 "Zustand vs Redux比較"              │
│     Similarity: 85%                     │
│     2024/09/30 · React                 │
│                                         │
│  📄 "BLoC パターン入門"                 │
│     Similarity: 78%                     │
│     2024/08/10 · Flutter               │
│                                         │
│  📄 "MobX の反応性"                     │
│     Similarity: 72%                     │
│     2024/07/05 · React                 │
│                                         │
└─────────────────────────────────────────┘
```

---

## 8. 差別化ポイント（競合との比較）

| 特徴                    | Readwise       | Mem.ai 2.0   | Notion 3.0 | Anki      | **Synapse** |
| ----------------------- | -------------- | ------------ | ---------- | --------- | ----------- |
| AI 会話専用             | ❌             | ❌           | ❌         | ❌        | ✅          |
| FSRS-6 最新アルゴリズム | ❌ (Half-life) | ❌           | ❌         | ❌ (SM-2) | ✅          |
| 完全ローカル優先        | ❌             | ❌           | ❌         | ✅        | ✅          |
| 無料                    | $8.99/月       | 有料         | Freemium   | ✅        | ✅          |
| Windows Desktop         | ❌             | ❌ (Web/iOS) | ✅         | ✅        | ✅          |
| Semantic Search         | ❌             | ✅           | ✅         | ❌        | ✅          |
| Knowledge Graph         | ❌             | ✅           | ❌         | ❌        | ✅          |
| 日本語最適化            | △              | △            | ○          | △         | ✅          |
| 自動カード生成          | △              | ✅           | ❌         | ❌        | ✅          |
| Proactive Surfacing     | ✅             | ✅           | ✅         | ❌        | ✅          |

---

## 9. 成功指標（KPI）

### ユーザーエンゲージメント

| 指標                   | 目標   | 測定方法                             |
| ---------------------- | ------ | ------------------------------------ |
| Daily Flashback 完了率 | > 70%  | 開始したセッションのうち完了した割合 |
| 週間アクティブ日数     | > 5 日 | 週に何日 Synapse を開いたか          |
| 平均セッション時間     | > 3 分 | アプリ使用時間                       |
| メモ再訪問率           | > 30%  | 作成後 30 日以内に再度閲覧された割合 |

### 知識定着

| 指標             | 目標    | 測定方法                              |
| ---------------- | ------- | ------------------------------------- |
| SRS カード正解率 | > 85%   | Good/Easy 評価の割合                  |
| 平均想起間隔     | > 14 日 | FSRS の Stability 中央値              |
| 関連発見率       | > 20%   | Semantic 検索から別メモへ遷移した割合 |

---

## 10. リスクと軽減策

| リスク                     | 影響         | 軽減策                                            |
| -------------------------- | ------------ | ------------------------------------------------- |
| 埋め込み生成コスト         | API 料金     | ハイブリッド方式（キャッシュ活用）                |
| オフライン時の機能制限     | UX 低下      | ローカルキャッシュ + グレースフルデグラデーション |
| LLM 要約品質               | 不正確な情報 | ユーザー編集可能 + 原文常に閲覧可能               |
| 大量メモ時のパフォーマンス | 遅延         | ページネーション + インデックス最適化             |
| sqlite-vec Windows 対応    | 技術的障壁   | カスタム FFI ビルド or 代替ライブラリ             |

---

## 11. 参考文献・リソース

### 学術論文

- FSRS Algorithm: IEEE TKDE / ACM KDD
- Ebbinghaus Forgetting Curve (1885)
- Spaced Repetition Research

### 製品・サービス

- [Readwise](https://readwise.io) - Highlight Review
- [Mem.ai](https://mem.ai) - AI Knowledge Management
- [Notion](https://notion.so) - AI Workspace
- [Anki](https://apps.ankiweb.net) - Spaced Repetition
- [Obsidian](https://obsidian.md) - Knowledge Graph

### 技術ドキュメント

- [fsrs (pub.dev)](https://pub.dev/packages/fsrs) - Dart FSRS 実装
- [ai_edge_rag (pub.dev)](https://pub.dev/packages/ai_edge_rag) - Flutter RAG
- [sqlite-vec](https://github.com/asg017/sqlite-vec) - Vector Search Extension
- [FSRS Algorithm Wiki](https://github.com/open-spaced-repetition/fsrs4anki/wiki/The-Algorithm)

### UX/デザイン

- Context-Aware UX Design Patterns
- Apple Intelligence Human Interface Guidelines
- Progressive Summarization (Tiago Forte)

---

## 12. 次のアクション

1. **Phase 1 開始**: Daily Flashback UI 実装
2. **FSRS 統合**: `fsrs: ^2.0.1` パッケージ導入
3. **DB スキーマ更新**: 新テーブル追加マイグレーション作成
4. **プロトタイプ**: Flashback カード表示のモックアップ

---

> **Note**: この設計書は 2026 年 1 月時点の技術調査に基づいています。
> 実装時には最新のパッケージバージョンと機能を確認してください。
