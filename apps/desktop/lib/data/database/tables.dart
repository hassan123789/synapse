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
  TextColumn get platform => text()(); // copilot, claudeDesktop, etc.
  TextColumn get client => text()(); // vscode, desktop, browser
  TextColumn get sessionId => text().nullable()();
  TextColumn get model => text().nullable()();
  TextColumn get workspacePath => text().nullable()();

  // Timestamps
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get capturedAt => dateTime()();

  // Organization
  TextColumn get tagsJson => text().withDefault(const Constant('[]'))(); // JSON array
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
