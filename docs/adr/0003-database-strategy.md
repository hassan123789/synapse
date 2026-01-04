# ADR 0003: Drift for Local Database

## Status

Accepted

## Date

2024-01-20

## Context

Synapse needs local persistence for AI conversation memos with:

- Full-text search capability
- Reactive streams for UI updates
- Cross-platform support (Windows native, Web WASM)
- Type-safe queries

Options considered:

1. **Hive**: Fast but no SQL, limited querying
2. **Isar**: Good performance but Flutter-only
3. **sqflite**: Native only, no Web support
4. **Drift**: Type-safe ORM with SQL, multi-platform

## Decision

We will use **Drift** for local database with platform-specific implementations:

- **Desktop**: Native SQLite via `sqlite3_flutter_libs`
- **Web**: WASM SQLite via `drift/wasm.dart`

Schema design:

```dart
class Memos extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get messagesJson => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  BoolColumn get isPinned => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}
```

## Consequences

### Positive

- Type-safe queries with compile-time checking
- Reactive streams with `watch()` methods
- Migration support for schema changes
- Web and native from same codebase

### Negative

- Code generation required (build_runner)
- WASM setup complexity for Web
- Learning curve for Drift's query API

### Neutral

- JSON columns for nested data (messages, tags)

## References

- [Drift Documentation](https://drift.simonbinder.eu/)
- [Drift Web Support](https://drift.simonbinder.eu/web/)
