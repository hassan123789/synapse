# ADR 0002: Riverpod for State Management

## Status

Accepted

## Date

2024-01-15

## Context

We need a state management solution that supports:

- Reactive data streams from SQLite database
- Dependency injection for repositories and services
- Easy testing and mocking
- Code generation for reduced boilerplate

Options considered:

1. **Provider**: Simple but lacks code generation
2. **Bloc**: Verbose, better for complex event-driven state
3. **Riverpod**: Modern, testable, supports code generation
4. **GetX**: Not recommended for production due to global state

## Decision

We will use **Riverpod** with `riverpod_generator` for state management.

Key patterns:

```dart
// StreamProvider for reactive database queries
final memosStreamProvider = StreamProvider<List<AIMemo>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.watchAllMemos();
});

// Notifier for complex state with actions
class SearchQueryNotifier extends Notifier<String> {
  Timer? _debounceTimer;

  @override
  String build() => '';

  void set(String query) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(Duration(milliseconds: 300), () {
      state = query;
    });
  }
}
```

## Consequences

### Positive

- Type-safe dependency injection
- Built-in support for async operations
- Excellent testing support with `ProviderContainer`
- Code generation reduces boilerplate
- Automatic disposal of resources

### Negative

- Additional build_runner dependency
- Learning curve for ref.watch vs ref.read
- Generated code increases build time

### Neutral

- Migration from Provider is straightforward

## References

- [Riverpod Documentation](https://riverpod.dev/)
- [Code with Andrea - Riverpod](https://codewithandrea.com/articles/flutter-state-management-riverpod/)
