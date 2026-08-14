# NordHat Feed Protocol

Open protocol for interoperable animal-feed identity and nutritional
composition, based on ICAR ADE and extended for explicit concentration units and
nutritional basis.

- Protocol namespace: `org.nordhat.feed`
- Protocol version: `1.0.0` (V1)
- Reference package: `nordhat_feed_protocol` `0.1.0` (Dart)
- License: Apache-2.0
- Authored and maintained by NordHat

## The problem

Animal-feed data moves between farms, laboratories, advisors, manufacturers and
software as numbers without semantics. A value such as `18.5` for crude protein
is meaningless on its own: it can be a percentage or grams per kilogram, it can
be expressed on a dry-matter or an as-fed basis, it can be a laboratory result
or a label declaration, and it can be an exact figure, a typical figure or a
regulatory minimum. Systems that exchange feed data without carrying those
distinctions silently produce wrong rations and wrong costs.

ICAR ADE solves identity and resource structure well, but its `FeedProperty`
units are mass units and do not carry nutritional basis. That gap is exactly
where ration errors are introduced.

The NordHat Feed Protocol closes the gap. It defines one authoritative,
serializable record for what a feed *is*, in which every nutritional value
carries its unit, its basis, the method that produced it and the qualifier that
bounds it. Unknown units, bases, methods and qualifiers fail closed; nothing is
inferred and nothing is silently converted.

## The NordHat record is the authority

`NordHatFeedRecordV1` is the authoritative definition of a feed. A consuming
application keeps only operational wrappers around it — catalog entry, ration
line, dose, stock, pricing — and never maintains a second authoritative
nutritional composition.

External formats live at the edges and are connected by adapters. They never
become authoritative models, repositories or tables:

```text
ICAR ── adapter ──┐
                  ├─> nordhat_feed_protocol -> MilkTune
GS1 ── adapter ───┘
```

Adapters are compiled into the consuming application and run locally on the
device. Independence of code does not require a server, a network or a remote
registry.

### Relationship to ICAR

ICAR ADE is used as the open base. Where ICAR ADE is semantically sufficient,
this protocol reuses its names and structures. NordHat additions exist only for
demonstrated nutritional gaps:

- concentration units `%`, `g/kg`, `mg/kg`, `IU/kg`;
- nutritional basis: dry matter or as fed;
- analysis method: declared, analyzed, derived or reference;
- value qualifier: exact, typical, minimum or maximum;
- external identity as `scheme` + `value`;
- revision and provenance.

`IcarFeedAdapter` projects only the losslessly mappable ICAR `FeedResource`
core. It deliberately omits nutrient concentrations on export, and on import it
refuses to treat ICAR mass properties as concentrations. Missing composition
must be supplied explicitly in NordHat form, or the import stays an incomplete
draft for human review in the consuming application.

### The future GS1 edge

GS1 identifiers — GTIN, GS1 Digital Link, SKU — are external aliases carried in
`externalIdentifiers`. They never replace the canonical `feedId`. GS1/GDSN
remains a planned compatibility edge with **no productive implementation in this
release**.

## Units and bases

| Field | Accepted values |
| --- | --- |
| `unit` | `%`, `g/kg`, `mg/kg`, `IU/kg` |
| `basis` | `dryMatter`, `asFed` |
| `method` | `declared`, `analyzed`, `derived`, `reference` |
| `qualifier` | `exact`, `typical`, `minimum`, `maximum` |

`dryMatterPercentAsFed` carries the dry matter of the feed itself, in the
interval `(0, 100]`. It is what makes a dry-matter value and an as-fed value
comparable. The protocol never converts between bases on your behalf.

## Identity

`feedId` is a UUID v4 and is the stable canonical identity of a feed. It is
required, validated, and independent of any external catalog.

External identifiers — GTIN, laboratory sample ids, manufacturer SKUs,
regulatory registrations — are recorded as `{ "scheme": ..., "value": ... }`
entries in `externalIdentifiers`. They are aliases. They are never the identity.

`revision` is a positive integer that increments when the composition changes.
A consumer that stores a computation must reference both the `feedId` and the
exact `revision` used.

## Intrinsic feed versus operational dose

The record describes the feed itself and nothing else:

| Intrinsic to the feed (in this protocol) | Operational use (out of scope) |
| --- | --- |
| identity, name, category, feed type | dose per animal |
| dry matter | share of the ration |
| nutritional properties with unit, basis, method, qualifier | price, stock, commercial offer |
| external identifiers | farm, herd, application, planning |
| revision, source, issuer, timestamps | application licensing and entitlement |

Two farms feeding the same soybean meal share one intrinsic record. Their doses,
rations and costs are entirely their own, and reference the record by `feedId`
and `revision`.

## Minimal JSON

A complete, valid V1 record — also available as
[`examples/minimal-feed-record.json`](examples/minimal-feed-record.json):

```json
{
  "protocol": "org.nordhat.feed",
  "protocolVersion": "1.0.0",
  "feedId": "8b1f3d24-9c5e-4a7b-b2d1-0e6f4a8c7d31",
  "revision": 1,
  "name": "Soybean meal 48",
  "active": true,
  "category": "concentrate",
  "externalIdentifiers": [
    { "scheme": "nordhat.example", "value": "SBM-48" }
  ],
  "dryMatterPercentAsFed": 88.5,
  "properties": [
    {
      "propertyIdentifier": {
        "scheme": "org.nordhat.feed.property",
        "value": "crudeProtein"
      },
      "name": "Crude protein",
      "value": 48,
      "unit": "%",
      "basis": "dryMatter",
      "method": "analyzed",
      "qualifier": "typical"
    }
  ],
  "source": "nordhat.example",
  "sourceId": "SBM-48",
  "issuer": "NordHat",
  "createdAt": "2026-08-14T00:00:00.000Z",
  "revisedAt": "2026-08-14T00:00:00.000Z"
}
```

The serialized contract is
[`schema/nordhat-feed-record-v1.schema.json`](schema/nordhat-feed-record-v1.schema.json)
(JSON Schema 2020-12). The Dart implementation and the JSON Schema are kept
semantically equivalent and are covered by round-trip tests.

## Using the Dart package

This package is not published to pub.dev. Depend on it from Git or from a local
path:

```yaml
dependencies:
  nordhat_feed_protocol:
    git:
      url: https://github.com/NordHat-LLC/nordhat-feed-protocol.git
      ref: v0.1.0
```

```dart
import 'dart:convert';

import 'package:nordhat_feed_protocol/nordhat_feed_protocol.dart';

final record = NordHatFeedRecordV1.fromJson(
  jsonDecode(source) as Map<String, dynamic>,
);

print(record.feedId);
print(record.properties.first.unit.wireValue); // %

// Round-trips back to the same wire form.
final wire = jsonEncode(record.toJson());

// Losslessly mappable ICAR FeedResource core, without concentrations.
final icarCore = IcarFeedAdapter.toCoreResourceJson(record);
```

Invalid input throws `FormatException`. There is no lenient mode, no default
unit and no silent fallback.

## Local validation

```sh
dart pub get
dart format --output=none --set-exit-if-changed .
dart analyze
dart test
```

Everything runs locally and offline. The package has no runtime dependencies and
requires no network, service or credential.

## Versioning

Three versions evolve independently:

- **Protocol version** — `1.0.0`, carried in every record as `protocolVersion`.
  V1 is stable. An incompatible change requires a new protocol version; V1 is
  never rewritten in place. A record whose `protocol` or `protocolVersion` is not
  recognized is rejected rather than best-effort parsed.
- **Package version** — semantic versioning, starting at `0.1.0`. While the
  package is below `1.0.0`, its Dart API may still change; the V1 wire format
  will not.
- **Consumer versions** — application and storage schema versions are the
  consumer's own concern and are not coupled to either of the above.

## Current limits

This release is deliberately narrow:

- the ICAR adapter covers the `FeedResource` core only, and does not import
  nutrient concentrations;
- GS1/GDSN is not implemented;
- there is no network layer, remote registry, catalog service, marketplace,
  digital signature or federation;
- no adapter registry, plugin framework or multi-language SDK matrix exists —
  a second package structure will be created only when a second real
  implementation exists;
- no licensed manufacturer or laboratory nutritional data is distributed here.

## Standing and independence

NordHat is **not** certified by, endorsed by, accredited by, partnered with or
institutionally associated with ICAR or GS1. This project makes no claim of
conformance certification, membership or official status with either
organization. Those names appear only to identify the external standards this
protocol interoperates with. See [NOTICE](NOTICE).

This protocol is not owned by any single application. MilkTune is its first
consumer, not its owner.

## Governance, security and contributing

- [GOVERNANCE.md](GOVERNANCE.md) — how decisions are made
- [CONTRIBUTING.md](CONTRIBUTING.md) — how to propose changes
- [SECURITY.md](SECURITY.md) — how to report a vulnerability
- [CHANGELOG.md](CHANGELOG.md) — release history

## License

Apache License 2.0. Copyright 2026 NordHat. Code and schema are covered by the
same license. See [LICENSE](LICENSE) and [NOTICE](NOTICE).

Authored and maintained by NordHat. See [AUTHORS.md](AUTHORS.md).
