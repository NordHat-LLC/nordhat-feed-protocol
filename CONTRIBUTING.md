# Contributing

Thank you for your interest in the NordHat Feed Protocol. This repository is the
public authority for the protocol contract, the reference Dart implementation
and the released versions.

Please read [GOVERNANCE.md](GOVERNANCE.md) first — it states the decision
principles a change is judged against. NordHat is the final decision maker.

## Before you open a pull request

Open an issue describing the problem before writing code, especially for
anything that touches the wire format. Protocol changes are evaluated on
correctness for the protocol, not on the needs of one consuming application.

Changes that will not be accepted:

- importing an application framework, application package, database, UI,
  backend or entitlement system into `lib/`;
- silent conversion, silent defaulting or lenient parsing of unknown units,
  bases, methods, qualifiers or protocol versions;
- operational concepts — dose, ration share, price, stock, farm, licensing;
- a generic adapter framework, adapter registry or speculative multi-language
  structure;
- licensed manufacturer or laboratory nutritional data;
- any claim of ICAR or GS1 certification, endorsement, partnership or
  membership.

## Local development

Requires the Dart SDK (`^3.10.0`). No Flutter, no network, no credentials.

```sh
dart pub get
dart format --output=none --set-exit-if-changed .
dart analyze
dart test
```

All four must pass. CI runs exactly these, plus a schema validation step and a
boundary check that fails if `lib/` ever imports Flutter or a consuming
application.

If you change the wire format, change
`schema/nordhat-feed-record-v1.schema.json` and the Dart model in the same
commit, and keep the round-trip tests green. The schema and the implementation
are one contract in two forms.

## Commits and authorship

- Keep commits focal — one concern per commit.
- Use conventional-commit style subjects, for example
  `feat(protocol): ...`, `fix(adapter): ...`, `docs: ...`.
- Do not add authorship trailers crediting tooling. Contributions are credited
  to the people and organizations that submit them.

By submitting a contribution you agree that it is licensed under the Apache
License, Version 2.0, as stated in [LICENSE](LICENSE).

## Synchronizing with the NordHat monorepo

The reference implementation is developed inside a private NordHat monorepo
under the path `nordhat_feed_protocol/`, and this public repository is the
released form of exactly that directory. The two are kept in sync with
`git subtree`. The directory is **never** a submodule, a worktree or a nested
Git repository.

All commands below are run from the **root of the monorepo**, never from inside
`nordhat_feed_protocol/`.

Register the public repository once, as a normal remote:

```sh
git remote add nordhat-feed-protocol \
  https://github.com/NordHat-LLC/nordhat-feed-protocol.git
git fetch nordhat-feed-protocol
```

### Publish monorepo changes to this repository

```sh
git subtree push --prefix=nordhat_feed_protocol \
  nordhat-feed-protocol main
```

The equivalent two-step form, useful when you want to inspect the exported
history before pushing:

```sh
git subtree split --prefix=nordhat_feed_protocol -b protocol-publish
git push nordhat-feed-protocol protocol-publish:main
git branch -D protocol-publish
```

### Bring public changes back into the monorepo

```sh
git subtree pull --prefix=nordhat_feed_protocol \
  nordhat-feed-protocol main --squash
```

### Rules

- Only files under `nordhat_feed_protocol/` are ever exported.
- Never `git subtree add` this directory into the monorepo again — it is already
  present as plain tracked files.
- Never convert the directory to a submodule, and never create an extra
  worktree or checkout for it.
- Verify before pushing:

  ```sh
  git diff --cached --name-only   # must list only nordhat_feed_protocol/**
  git worktree list               # must list only the monorepo root
  ```

## Releasing

Releases are cut by NordHat from `main` after CI passes:

1. update `version:` in `pubspec.yaml`;
2. add the entry to [CHANGELOG.md](CHANGELOG.md);
3. tag `vX.Y.Z` and publish the GitHub release, stating the protocol version,
   the package version and the adapter coverage.

This package is not published to pub.dev or any other registry. Consumers depend
on it by Git reference or local path.
