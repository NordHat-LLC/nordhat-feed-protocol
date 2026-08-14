// Purpose:
//   Prove the JSON Schema is readable and stays semantically equivalent to the
//   Dart implementation, and that the published example is a valid V1 record.
//
// Governed by:
//   - schema/nordhat-feed-record-v1.schema.json
//   - GOVERNANCE.md

import 'dart:convert';
import 'dart:io';

import 'package:nordhat_feed_protocol/nordhat_feed_protocol.dart';
import 'package:test/test.dart';

Map<String, dynamic> _readJson(String path) {
  final file = File(path);
  if (!file.existsSync()) {
    throw StateError('$path must exist and be readable.');
  }
  return jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
}

Map<String, dynamic> _object(Map<String, dynamic> parent, String key) =>
    parent[key] as Map<String, dynamic>;

List<String> _enumValues(Map<String, dynamic> node) =>
    (node['enum'] as List<dynamic>).cast<String>();

void main() {
  final schema = _readJson('schema/nordhat-feed-record-v1.schema.json');
  final properties = _object(schema, 'properties');
  final feedProperty = _object(
    _object(_object(schema, r'$defs'), 'feedProperty'),
    'properties',
  );

  group('JSON Schema is readable', () {
    test('declares a 2020-12 schema with a stable identity', () {
      expect(
        schema[r'$schema'],
        'https://json-schema.org/draft/2020-12/schema',
      );
      expect(schema[r'$id'], isA<String>());
      expect(schema['type'], 'object');
      expect(schema['additionalProperties'], isFalse);
    });

    test('pins the protocol namespace and version', () {
      expect(
        _object(properties, 'protocol')['const'],
        NordHatFeedRecordV1.protocol,
      );
      expect(
        _object(properties, 'protocolVersion')['const'],
        NordHatFeedRecordV1.protocolVersion,
      );
    });
  });

  group('schema and Dart model agree', () {
    test('concentration units match', () {
      expect(
        _enumValues(_object(feedProperty, 'unit')),
        NordHatFeedConcentrationUnit.values
            .map((unit) => unit.wireValue)
            .toList(),
      );
    });

    test('basis, method and qualifier match', () {
      expect(
        _enumValues(_object(feedProperty, 'basis')),
        NordHatFeedBasis.values.map((value) => value.name).toList(),
      );
      expect(
        _enumValues(_object(feedProperty, 'method')),
        NordHatFeedAnalysisMethod.values.map((value) => value.name).toList(),
      );
      expect(
        _enumValues(_object(feedProperty, 'qualifier')),
        NordHatFeedValueQualifier.values.map((value) => value.name).toList(),
      );
    });

    test('every schema-required field is emitted by toJson', () {
      final record = NordHatFeedRecordV1.fromJson(
        _readJson('examples/minimal-feed-record.json'),
      );
      final emitted = record.toJson().keys.toSet();
      for (final field
          in (schema['required'] as List<dynamic>).cast<String>()) {
        expect(emitted, contains(field));
      }
    });

    test('no emitted field is rejected by the schema', () {
      final record = NordHatFeedRecordV1.fromJson(
        _readJson('examples/minimal-feed-record.json'),
      );
      expect(record.toJson().keys, everyElement(isIn(properties.keys)));
    });
  });

  test('the published example round-trips byte for byte', () {
    const path = 'examples/minimal-feed-record.json';
    final source = _readJson(path);
    final record = NordHatFeedRecordV1.fromJson(source);

    expect(record.feedId, '8b1f3d24-9c5e-4a7b-b2d1-0e6f4a8c7d31');
    expect(record.properties.single.unit, NordHatFeedConcentrationUnit.percent);
    expect(record.properties.single.basis, NordHatFeedBasis.dryMatter);
    expect(
      jsonDecode(jsonEncode(record.toJson())),
      jsonDecode(jsonEncode(source)),
    );
  });
}
