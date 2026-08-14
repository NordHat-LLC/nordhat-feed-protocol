# Changelog

All notable changes to this project are documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and
the package follows [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

The **protocol version** and the **package version** are independent. The
protocol version is carried inside every record as `protocolVersion` and is
`1.0.0` throughout this file.

## [0.1.0] - 2026-08-14

First public release of the NordHat Feed Protocol.

### Added

- `NordHatFeedRecordV1`, the authoritative record describing a feed: canonical
  `feedId` (UUID v4), `revision`, name, active flag, optional category and feed
  type, external identifiers, dry matter as fed, nutritional properties, source,
  issuer and timestamps.
- Explicit nutritional semantics on every property: concentration unit (`%`,
  `g/kg`, `mg/kg`, `IU/kg`), basis (`dryMatter`, `asFed`), analysis method
  (`declared`, `analyzed`, `derived`, `reference`) and value qualifier
  (`exact`, `typical`, `minimum`, `maximum`).
- `schema/nordhat-feed-record-v1.schema.json`, the JSON Schema 2020-12 form of
  the same contract, kept semantically equivalent to the Dart model and covered
  by round-trip tests.
- `IcarFeedAdapter`, projecting and importing the losslessly mappable ICAR ADE
  `FeedResource` core. Nutrient concentrations are omitted on export, and ICAR
  mass properties are rejected rather than reinterpreted as concentrations on
  import.
- Strict, fail-closed parsing: unknown units, bases, methods, qualifiers and
  protocol versions raise `FormatException`. No lenient mode, no default unit,
  no silent conversion.
- `examples/minimal-feed-record.json`, a complete valid V1 record.
- Apache-2.0 licensing, NOTICE with factual ICAR ADE attribution, and project
  governance, security and contribution documentation.
- Continuous integration running formatting, analysis, tests, schema validation
  and a boundary check that the package imports neither Flutter nor a consuming
  application.

### Notes

- Protocol version: `1.0.0` (V1).
- GS1/GDSN is a planned compatibility edge and is **not implemented** in this
  release.
- The package has no runtime dependencies and is not published to pub.dev or any
  other registry.

[0.1.0]: https://github.com/NordHat-LLC/nordhat-feed-protocol/releases/tag/v0.1.0
