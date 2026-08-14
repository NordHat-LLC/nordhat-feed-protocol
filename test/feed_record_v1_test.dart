// Purpose:
//   Prove strict V1 serialization and the safe ICAR adapter boundary.
//
// Governed by:
//   - docs/01_canonical/DATA_MODELS_CONTRACT.md#nordhat_feed_protocol-e-compatibilidade-externa

import 'package:nordhat_feed_protocol/nordhat_feed_protocol.dart';
import 'package:test/test.dart';

void main() {
  const feedId = '8dba7d98-2a9e-4f7f-88b7-c8e19f688a21';
  final createdAt = DateTime.utc(2026, 8, 14, 10);
  final revisedAt = DateTime.utc(2026, 8, 14, 11);

  NordHatFeedRecordV1 record() => NordHatFeedRecordV1(
    feedId: feedId,
    revision: 3,
    name: 'Corn silage',
    active: true,
    category: 'forage',
    feedType: NordHatFeedIdentifierV1(
      scheme: 'org.example.feed-type',
      value: 'corn-silage',
    ),
    externalIdentifiers: <NordHatFeedIdentifierV1>[
      NordHatFeedIdentifierV1(scheme: 'gtin', value: '01234567890128'),
    ],
    dryMatterPercentAsFed: 34.5,
    properties: <NordHatFeedPropertyV1>[
      for (final entry in <(NordHatFeedConcentrationUnit, double)>[
        (NordHatFeedConcentrationUnit.percent, 16.2),
        (NordHatFeedConcentrationUnit.gPerKg, 4.5),
        (NordHatFeedConcentrationUnit.mgPerKg, 32),
        (NordHatFeedConcentrationUnit.iuPerKg, 2800),
      ])
        NordHatFeedPropertyV1(
          identifier: NordHatFeedIdentifierV1(
            scheme: 'org.example.nutrient',
            value: entry.$1.name,
          ),
          name: entry.$1.name,
          value: entry.$2,
          unit: entry.$1,
          basis: NordHatFeedBasis.dryMatter,
          method: NordHatFeedAnalysisMethod.declared,
          qualifier: NordHatFeedValueQualifier.exact,
        ),
    ],
    source: 'org.example.catalog',
    sourceId: 'feed-42',
    issuer: 'org.example',
    createdAt: createdAt,
    revisedAt: revisedAt,
  );

  test('V1 JSON round-trip preserves all concentration units', () {
    final original = record();
    final restored = NordHatFeedRecordV1.fromJson(original.toJson());

    expect(restored.feedId, original.feedId);
    expect(restored.revision, original.revision);
    expect(restored.dryMatterPercentAsFed, original.dryMatterPercentAsFed);
    expect(
      restored.properties.map((property) => property.unit),
      original.properties.map((property) => property.unit),
    );
    expect(
      restored.properties.map((property) => property.value),
      original.properties.map((property) => property.value),
    );
    expect(restored.createdAt, createdAt);
    expect(restored.revisedAt, revisedAt);
  });

  test('V1 parser fails closed for an unknown concentration unit', () {
    final json = record().toJson();
    final properties = List<Map<String, Object?>>.from(
      json['properties']! as List,
    );
    properties.first = <String, Object?>{...properties.first, 'unit': 'KGM'};
    json['properties'] = properties;

    expect(() => NordHatFeedRecordV1.fromJson(json), throwsFormatException);
  });

  test('ICAR projection exposes only the safely mappable core', () {
    final json = IcarFeedAdapter.toCoreResourceJson(record());

    expect(json['resourceType'], 'Feed');
    expect(json['id'], feedId);
    expect(json['active'], isTrue);
    expect(json['properties'], isNull);
    expect(json['meta'], <String, Object?>{
      'source': 'org.example.catalog',
      'sourceId': 'feed-42',
      'created': createdAt.toIso8601String(),
      'modified': revisedAt.toIso8601String(),
    });
  });

  test('ICAR mass properties are never interpreted as concentrations', () {
    expect(
      () => IcarFeedAdapter.fromCoreResourceJson(
        <String, dynamic>{
          'resourceType': 'Feed',
          'id': feedId,
          'name': 'Corn silage',
          'active': true,
          'properties': <Object?>[
            <String, Object?>{'value': 2, 'units': 'MGM'},
          ],
          'meta': <String, Object?>{
            'source': 'org.example.catalog',
            'sourceId': 'feed-42',
            'created': createdAt.toIso8601String(),
            'modified': revisedAt.toIso8601String(),
          },
        },
        revision: 1,
        dryMatterPercentAsFed: 34.5,
        properties: const <NordHatFeedPropertyV1>[],
      ),
      throwsFormatException,
    );
  });
}
