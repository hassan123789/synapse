# ADR 0001: Monorepo Structure with Melos

## Status

Accepted

## Date

2024-01-15

## Context

Synapse targets multiple platforms (Windows Desktop, Web) with shared business logic. We needed to decide how to organize the codebase:

1. **Single package**: Simple but leads to platform-specific code mixing with core logic
2. **Separate repositories**: Clean separation but difficult to maintain consistency
3. **Monorepo**: Single repository with multiple packages

## Decision

We will use a **monorepo structure managed by Melos** with the following layout:

```text
synapse/
├── apps/
│   ├── desktop/     # Windows MSIX app
│   └── web/         # PWA
├── packages/
│   ├── core/        # Pure Dart - models, services, logging
│   └── ui/          # Shared Flutter widgets
└── melos.yaml
```

Key principles:

- `packages/core` has **no Flutter dependency** - pure Dart only
- `packages/ui` contains platform-agnostic Flutter widgets
- Each app in `apps/` handles platform-specific concerns

## Consequences

### Positive

- Code reuse across platforms (estimated 80%+ shared code)
- Single source of truth for business logic
- Atomic commits across packages
- Simplified dependency management via Melos

### Negative

- Learning curve for Melos tooling
- Need to maintain workspace pubspec.yaml
- CI/CD complexity increases slightly

### Neutral

- Requires explicit exports in each package

## References

- [Melos Documentation](https://melos.invertase.dev/)
- [Very Good Ventures - Monorepo](https://verygood.ventures/blog/flutter-monorepo-melos)
