import 'package:drift/drift.dart';

/// Memos table for SQLite
class Memos extends Table {
  // Primary key
  TextColumn get id => text()();

  // Content
  TextColumn get title => text()();
  TextColumn get messagesJson => text()(); // JSON array of messages
  TextColumn get summary => text().nullable()();

  // AI Summary
  BoolColumn get isSummaryGenerated =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get summaryGeneratedAt => dateTime().nullable()();

  // Source info
  TextColumn get platform => text()(); // copilot, claude, etc.
  TextColumn get client => text()(); // vscode, desktop, browser
  TextColumn get sessionId => text().nullable()();
  TextColumn get model => text().nullable()();
  TextColumn get workspacePath => text().nullable()();

  // Timestamps
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get capturedAt => dateTime()();

  // Organization
  TextColumn get tagsJson =>
      text().withDefault(const Constant('[]'))(); // JSON array
  TextColumn get color => text().withDefault(const Constant('none'))();
  BoolColumn get isPinned => boolean().withDefault(const Constant(false))();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();

  // Sync
  TextColumn get syncStatus => text().withDefault(const Constant('local'))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Tags table for efficient tag querying
class Tags extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().unique()();
  IntColumn get usageCount => integer().withDefault(const Constant(0))();
}

/// Junction table for memo-tag relationships
class MemoTags extends Table {
  TextColumn get memoId => text().references(Memos, #id)();
  IntColumn get tagId => integer().references(Tags, #id)();

  @override
  Set<Column> get primaryKey => {memoId, tagId};
}

/// Flashback cards for spaced repetition (FSRS)
@DataClassName('FlashbackCardEntry')
class FlashbackCards extends Table {
  // Primary key - references memo
  TextColumn get memoId => text()();

  // FSRS parameters
  DateTimeColumn get due => dateTime()();
  RealColumn get stability => real().withDefault(const Constant(0.0))();
  RealColumn get difficulty => real().withDefault(const Constant(0.5))();
  IntColumn get elapsedDays => integer().withDefault(const Constant(0))();
  IntColumn get scheduledDays => integer().withDefault(const Constant(0))();
  IntColumn get reps => integer().withDefault(const Constant(0))();
  IntColumn get lapses => integer().withDefault(const Constant(0))();

  // Card state: newCard, learning, review, relearning
  TextColumn get state => text().withDefault(const Constant('newCard'))();

  // Timestamps
  DateTimeColumn get lastReview => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {memoId};
}

/// Review logs for analytics and debugging
@DataClassName('ReviewLogEntry')
class ReviewLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get memoId => text()();
  DateTimeColumn get reviewedAt => dateTime()();
  IntColumn get rating => integer()(); // 1=again, 2=hard, 3=good, 4=easy
  TextColumn get stateBefore => text()();
  TextColumn get stateAfter => text()();
  IntColumn get elapsedDays => integer().withDefault(const Constant(0))();
  IntColumn get scheduledDays => integer().withDefault(const Constant(0))();
  RealColumn get stability => real().withDefault(const Constant(0.0))();
  RealColumn get difficulty => real().withDefault(const Constant(0.5))();
}

// ===== Memory Agent Tables =====

/// ユーザーに関する事実（Facts）テーブル
///
/// Mem0パターンに基づくSelf-editing Memoryの永続化層。
/// 会話から自動抽出された情報を保存し、ユーザープロファイル構築に使用。
@DataClassName('MemoryFactEntry')
class MemoryFacts extends Table {
  /// 一意識別子（UUID）
  TextColumn get id => text()();

  /// 事実の内容（"ダークモードを好む"）
  TextColumn get content => text()();

  /// カテゴリ（preference, personal, work, interest, skill, goal, other）
  TextColumn get category => text()();

  /// 信頼度スコア（0.0-1.0）
  RealColumn get confidence => real()();

  /// 抽出元のメモID
  TextColumn get sourceMemoryId => text().nullable()();

  /// 抽出元のテキスト（文脈保持用）
  TextColumn get sourceText => text().nullable()();

  /// ユーザーによる検証済みフラグ
  BoolColumn get isVerified => boolean().withDefault(const Constant(false))();

  /// 重要度スコア（Temporal Decay計算に使用）
  RealColumn get importanceScore => real().withDefault(const Constant(1.0))();

  /// 最終参照日時（Temporal Decay計算用）
  DateTimeColumn get lastAccessedAt => dateTime().nullable()();

  /// プライバシーフラグ（センシティブ情報）
  BoolColumn get isSensitive => boolean().withDefault(const Constant(false))();

  /// アーカイブフラグ（非表示だが削除はしない）
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();

  /// 作成日時
  DateTimeColumn get createdAt => dateTime()();

  /// 更新日時
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// ベクトル埋め込み（Embeddings）テーブル
///
/// Gemini Embedding APIで生成されたベクトルを保存し、
/// セマンティック検索に使用する。
@DataClassName('MemoryEmbeddingEntry')
class MemoryEmbeddings extends Table {
  /// 一意識別子（UUID）
  TextColumn get id => text()();

  /// 参照先のメモID
  TextColumn get memoryId => text()();

  /// 埋め込み対象のテキスト（要約 or 全文）
  TextColumn get sourceText => text()();

  /// ベクトル（JSON配列として保存）
  TextColumn get vectorJson => text()();

  /// ベクトルの次元数（768 for text-embedding-004）
  IntColumn get dimensions => integer()();

  /// 使用したモデル名
  TextColumn get model =>
      text().withDefault(const Constant('text-embedding-004'))();

  /// 作成日時
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// メモ間リンク（Knowledge Graph）テーブル
///
/// Graphitiパターンに基づくTemporal Knowledge Graphの実装。
@DataClassName('MemoryLinkEntry')
class MemoryLinks extends Table {
  /// 一意識別子（UUID）
  TextColumn get id => text()();

  /// ソースメモID
  TextColumn get sourceMemoryId => text()();

  /// ターゲットメモID
  TextColumn get targetMemoryId => text()();

  /// 関係タイプ
  TextColumn get relationType => text()();

  /// 関係の強度（0.0-1.0）
  RealColumn get strength => real()();

  /// 共有エンティティ（JSON配列）
  TextColumn get sharedEntitiesJson =>
      text().withDefault(const Constant('[]'))();

  /// AI生成フラグ
  BoolColumn get isAutoGenerated =>
      boolean().withDefault(const Constant(true))();

  /// 作成日時
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// エンティティ（固有名詞・概念）テーブル
@DataClassName('MemoryEntityEntry')
class MemoryEntities extends Table {
  /// 一意識別子（UUID）
  TextColumn get id => text()();

  /// エンティティ名
  TextColumn get name => text()();

  /// 正規化された名前（検索用、小文字）
  TextColumn get normalizedName => text()();

  /// エンティティタイプ
  TextColumn get entityType => text()();

  /// 関連するメモIDリスト（JSON配列）
  TextColumn get memoryIdsJson => text().withDefault(const Constant('[]'))();

  /// 出現回数
  IntColumn get mentionCount => integer().withDefault(const Constant(1))();

  /// 最初に出現した日時
  DateTimeColumn get firstSeenAt => dateTime()();

  /// 最後に出現した日時
  DateTimeColumn get lastSeenAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {normalizedName, entityType},
  ];
}
