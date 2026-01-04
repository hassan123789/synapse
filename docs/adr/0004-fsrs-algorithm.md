# ADR 0004: FSRS Algorithm for Spaced Repetition

## Status

Accepted

## Date

2024-06-15

## Context

The Daily Flashback feature needs a spaced repetition algorithm to:

- Schedule review of past AI conversations
- Adapt to user's recall performance
- Balance learning efficiency with user experience

Options considered:

1. **SM-2 (SuperMemo 2)**: Classic algorithm, widely used
2. **SM-17/18**: More complex, requires more data
3. **FSRS (Free Spaced Repetition Scheduler)**: Modern, evidence-based
4. **Leitner System**: Simple box-based, less adaptive

## Decision

We will implement **FSRS (Free Spaced Repetition Scheduler)** v5 for the Daily Flashback feature.

Key components:

```dart
class FlashbackCard {
  final String memoId;
  final DateTime due;
  final double stability;    // Memory stability
  final double difficulty;   // Item difficulty
  final CardState state;     // New, Learning, Review, Relearning
  final int reps;
  final int lapses;
}

enum ReviewRating {
  again(1),  // Complete failure
  hard(2),   // Significant difficulty
  good(3),   // Correct with some effort
  easy(4),   // Effortless recall
}
```

## Consequences

### Positive

- Evidence-based algorithm with published research
- Adapts to individual learning patterns
- More efficient than SM-2 (fewer reviews needed)
- Simple 4-button rating interface

### Negative

- More complex implementation than Leitner
- Requires tracking additional card metadata
- Optimal parameters may need tuning

### Neutral

- Cards need initial "learning" phase before spaced intervals

## References

- [FSRS Algorithm Paper](https://github.com/open-spaced-repetition/fsrs4anki/wiki/The-Algorithm)
- [FSRS v5 Specification](https://github.com/open-spaced-repetition/fsrs-rs)
- [Comparison with SM-2](https://github.com/open-spaced-repetition/fsrs4anki/wiki/Comparison-with-Anki-and-SuperMemo)
