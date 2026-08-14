// Purpose:
//   Map the safely representable ICAR ADE FeedResource core to the protocol.
//
// Governed by:
//   - schema/nordhat-feed-record-v1.schema.json
//   - GOVERNANCE.md

import 'feed_record_v1.dart';

abstract final class IcarFeedAdapter {
  static const String resourceType = 'Feed';

  /// Produces only the lossless ICAR FeedResource core.
  ///
  /// Nutrient concentrations are deliberately omitted because ICAR ADE 1.x
  /// limits FeedProperty units to mass units and does not carry concentration
  /// basis. Callers must not present this projection as a nutritional export.
  static Map<String, Object?> toCoreResourceJson(NordHatFeedRecordV1 record) =>
      <String, Object?>{
        'resourceType': resourceType,
        'id': record.feedId,
        'name': record.name,
        'active': record.active,
        if (record.category != null) 'category': record.category,
        if (record.feedType != null)
          'type': <String, Object?>{
            'scheme': record.feedType!.scheme,
            'id': record.feedType!.value,
          },
        'meta': <String, Object?>{
          'source': record.source,
          'sourceId': record.sourceId,
          'created': record.createdAt.toUtc().toIso8601String(),
          'modified': record.revisedAt.toUtc().toIso8601String(),
        },
      };

  /// Imports an ICAR core while requiring the missing nutritional semantics to
  /// be supplied explicitly in NordHat form. Nothing is inferred.
  static NordHatFeedRecordV1 fromCoreResourceJson(
    Map<String, dynamic> json, {
    String? feedId,
    required int revision,
    required double dryMatterPercentAsFed,
    required List<NordHatFeedPropertyV1> properties,
  }) {
    if (_string(json, 'resourceType') != resourceType) {
      throw const FormatException('Expected an ICAR Feed resource.');
    }
    final rawProperties = json['properties'];
    if (rawProperties != null &&
        (rawProperties is! List || rawProperties.isNotEmpty)) {
      throw const FormatException(
        'ICAR FeedProperty mass units cannot be treated as nutrient concentrations.',
      );
    }

    final id = _string(json, 'id');
    final canonicalId = feedId ?? id;
    if (!NordHatFeedRecordV1.isUuidV4(canonicalId)) {
      throw const FormatException(
        'A UUID v4 feedId is required when the ICAR id is not canonical.',
      );
    }
    final meta = _map(json, 'meta');
    final source = _string(meta, 'source');
    final sourceId = _string(meta, 'sourceId');

    return NordHatFeedRecordV1(
      feedId: canonicalId,
      revision: revision,
      name: _string(json, 'name'),
      active: _bool(json, 'active'),
      category: _optionalString(json, 'category'),
      feedType: _optionalIcarIdentifier(json['type']),
      externalIdentifiers: <NordHatFeedIdentifierV1>[
        NordHatFeedIdentifierV1(scheme: source, value: sourceId),
      ],
      dryMatterPercentAsFed: dryMatterPercentAsFed,
      properties: properties,
      source: source,
      sourceId: sourceId,
      issuer: source,
      createdAt: _date(meta, 'created'),
      revisedAt: _date(meta, 'modified'),
    );
  }

  static String _string(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! String || value.trim().isEmpty) {
      throw FormatException('ICAR $key must be a non-empty string.');
    }
    return value.trim();
  }

  static String? _optionalString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value == null) return null;
    if (value is! String || value.trim().isEmpty) {
      throw FormatException('ICAR $key must be a non-empty string.');
    }
    return value.trim();
  }

  static bool _bool(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! bool) throw FormatException('ICAR $key must be boolean.');
    return value;
  }

  static Map<String, dynamic> _map(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! Map) throw FormatException('ICAR $key must be an object.');
    return Map<String, dynamic>.from(value);
  }

  static DateTime _date(Map<String, dynamic> json, String key) {
    final value = _string(json, key);
    final parsed = DateTime.tryParse(value);
    if (parsed == null) throw FormatException('ICAR $key must be ISO-8601.');
    return parsed.toUtc();
  }

  static NordHatFeedIdentifierV1? _optionalIcarIdentifier(Object? raw) {
    if (raw == null) return null;
    if (raw is! Map)
      throw const FormatException('ICAR type must be an object.');
    final value = Map<String, dynamic>.from(raw);
    return NordHatFeedIdentifierV1(
      scheme: _string(value, 'scheme'),
      value: _string(value, 'id'),
    );
  }
}
