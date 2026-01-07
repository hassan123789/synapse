import 'package:drift/drift.dart';

/// Memos table for SQLite
class Memos extends Table {
  // Primary key
  TextColumn get id => text()();

  // Content
  TextColumn get title => text()();
  TextColumn get messagesJson => text()(); // JSON array of messages
  TextColumn get summary => text().nullable()();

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
@DataClassName('MemoryFactEntry')
class MemoryFacts extends Table {
  TextColumn get id => text()();
  TextColumn get content => text()();
  TextColumn get category => text()();
  RealColumn get confidence => real()();
  TextColumn get sourceMemoryId => text().nullable()();
  TextColumn get sourceText => text().nullable()();
  BoolColumn get isVerified => boolean().withDefault(const Constant(false))();
  RealColumn get importanceScore => real().withDefault(const Constant(1.0))();
  DateTimeColumn get lastAccessedAt => dateTime().nullable()();
  BoolColumn get isSensitive => boolean().withDefault(const Constant(false))();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// ベクトル埋め込み（Embeddings）テーブル
@DataClassName('MemoryEmbeddingEntry')
class MemoryEmbeddings extends Table {
  TextColumn get id => text()();
  TextColumn get memoryId => text()();
  TextColumn get sourceText => text()();
  TextColumn get vectorJson => text()();
  IntColumn get dimensions => integer()();
  TextColumn get model =>
      text().withDefault(const Constant('text-embedding-004'))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// メモ間リンク（Knowledge Graph）テーブル
@DataClassName('MemoryLinkEntry')
class MemoryLinks extends Table {
  TextColumn get id => text()();
  TextColumn get sourceMemoryId => text()();
  TextColumn get targetMemoryId => text()();
  TextColumn get relationType => text()();
  RealColumn get strength => real()();
  TextColumn get sharedEntitiesJson =>
      text().withDefault(const Constant('[]'))();
  BoolColumn get isAutoGenerated =>
      boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// エンティティ（固有名詞・概念）テーブル
@DataClassName('MemoryEntityEntry')
class MemoryEntities extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get normalizedName => text()();
  TextColumn get entityType => text()();
  TextColumn get memoryIdsJson => text().withDefault(const Constant('[]'))();
  IntColumn get mentionCount => integer().withDefault(const Constant(1))();
  DateTimeColumn get firstSeenAt => dateTime()();
  DateTimeColumn get lastSeenAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {normalizedName, entityType},
  ];
}
