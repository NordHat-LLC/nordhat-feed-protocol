# NordHat Feed Protocol Scope Guide

This directory is the NordHat Feed Protocol: an application-independent contract
for describing and exchanging animal feeds. It is published on its own at
`https://github.com/NordHat-LLC/nordhat-feed-protocol` and is also developed in
place inside the NordHat monorepo. Both are the same directory, kept in sync with
`git subtree` — never a submodule, never a worktree, never a nested `.git`.

Read [GOVERNANCE.md](GOVERNANCE.md) for decision principles and
[CONTRIBUTING.md](CONTRIBUTING.md) for the workflow and the exact sync commands.

## Hard boundaries

- Code under `lib/` must not import Flutter, a consuming application package, a
  database, catalog, ration, entitlement, UI or backend.
- The JSON Schema V1 and the Dart implementation are one contract in two forms.
  Change both in the same commit and keep round-trip coverage green.
- Unknown units, bases, methods, qualifiers and protocol versions fail closed.
  Never add a silent fallback, a default unit or an implicit conversion.
- External formats (ICAR, GS1) stay at the edges as adapters and never become
  authoritative models.
- Operational concepts — dose, ration share, price, stock, farm, licensing —
  belong to consumers, not to this record.
- An incompatible change requires a new protocol version. V1 is never rewritten
  in place.
- Do not add a generic adapter framework, an adapter registry, or a preemptive
  multi-language package structure.

## Validation

```sh
dart pub get
dart format --output=none --set-exit-if-changed .
dart analyze
dart test
```

## Authorship

All artifacts here are published in the name of NordHat. Never add authorship,
co-authorship, ownership or maintainer credit for development tooling of any
kind, and never add trailers or badges attributing this work to a tool.
