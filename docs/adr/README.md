# Architecture Decision Records (ADR)

This directory contains Architecture Decision Records (ADRs) for the Synapse project.

## What is an ADR?

An Architecture Decision Record captures a significant architectural decision made along with its context and consequences.

## ADR Template

Each ADR should follow this structure:

1. **Title**: Short phrase describing the decision
2. **Status**: Proposed | Accepted | Deprecated | Superseded
3. **Context**: What is the issue that we're seeing that is motivating this decision?
4. **Decision**: What is the change that we're proposing and/or doing?
5. **Consequences**: What becomes easier or more difficult because of this change?

## Index

| ADR                                | Title                         | Status   | Date    |
| ---------------------------------- | ----------------------------- | -------- | ------- |
| [0001](0001-monorepo-structure.md) | Monorepo with Melos           | Accepted | 2024-01 |
| [0002](0002-state-management.md)   | Riverpod for State Management | Accepted | 2024-01 |
| [0003](0003-database-strategy.md)  | Drift for Local Database      | Accepted | 2024-01 |
| [0004](0004-fsrs-algorithm.md)     | FSRS for Spaced Repetition    | Accepted | 2024-06 |

## Creating a New ADR

1. Copy the template from `template.md`
2. Name it `NNNN-short-title.md` (where NNNN is the next number)
3. Fill in all sections
4. Add an entry to this README
5. Submit a PR for review

## References

- [ADR GitHub Organization](https://adr.github.io/)
- [Michael Nygard's original article](https://cognitect.com/blog/2011/11/15/documenting-architecture-decisions)
