# Governance

## Ownership

The NordHat Feed Protocol is owned and maintained by NordHat. NordHat is the
final decision maker on the protocol contract, the reference implementation and
the release process.

The protocol is published openly under Apache-2.0 so that it can be implemented
and depended upon by anyone. Open licensing is not shared ownership.

## Independence

The protocol is not owned by, and does not depend on, any consuming application.
MilkTune is the first consumer, not the authority. A change is never accepted
because one application needs it; it is accepted because it is correct for the
protocol.

The reference package must never import an application framework, an
application package, a database, a UI layer, a billing or entitlement system, or
a backend service.

## Decision principles

1. **Fail closed.** Unknown units, bases, methods, qualifiers or protocol
   versions are rejected. Silent fallback and silent conversion are defects.
2. **ICAR first.** Where ICAR ADE is semantically sufficient, follow it. Add a
   NordHat extension only for a demonstrated gap.
3. **Minimum surface.** No speculative abstraction, no adapter framework, no
   registry, no preemptive multi-language architecture. A second structure is
   created only when a second real implementation exists.
4. **Intrinsic only.** The record describes the feed. Dose, ration share, price,
   stock, farm and licensing belong to consumers.
5. **Schema and implementation stay equivalent.** The JSON Schema and the Dart
   model are one contract in two forms, covered by round-trip tests.

## Changing the protocol

- **Backwards-compatible clarification** — documentation, tests, error messages,
  or an optional field that older readers can ignore. Released as a package
  minor or patch version; the protocol version does not change.
- **Incompatible change** — removing or repurposing a field, changing a
  constraint, changing an enum's meaning. This requires a **new protocol
  version**. V1 is never rewritten in place, and existing V1 records must remain
  readable by a V1 reader forever.

Any change that would make a previously valid V1 record invalid, or a previously
invalid record silently valid, is an incompatible change.

## Releases

Releases are cut by NordHat from the `main` branch after CI passes. Each release
states the protocol version, the package version and the adapter coverage.

## Attribution

All releases, changelog entries, documentation and metadata are published in the
name of NordHat. Tooling used during development is not credited as an author,
co-author, maintainer or owner of this project.
