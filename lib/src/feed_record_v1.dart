// Purpose:
//   Define the language-neutral NordHat Feed Protocol V1 data contract.
//
// Governed by:
//   - schema/nordhat-feed-record-v1.schema.json
//   - GOVERNANCE.md

enum NordHatFeedConcentrationUnit { percent, gPerKg, mgPerKg, iuPerKg }

enum NordHatFeedBasis { dryMatter, asFed }

enum NordHatFeedAnalysisMethod { declared, analyzed, derived, reference }

enum NordHatFeedValueQualifier { exact, typical, minimum, maximum }

class NordHatFeedIdentifierV1 {
  NordHatFeedIdentifierV1({required this.scheme, required this.value}) {
    if (scheme.trim().isEmpty || value.trim().isEmpty) {
      throw const FormatException(
        'Feed identifier must have scheme and value.',
      );
    }
  }

  final String scheme;
  final String value;

  Map<String, Object?> toJson() => <String, Object?>{
    'scheme': scheme.trim(),
    'value': value.trim(),
  };

  factory NordHatFeedIdentifierV1.fromJson(Map<String, dynamic> json) =>
      NordHatFeedIdentifierV1(
        scheme: _requiredString(json, 'scheme'),
        value: _requiredString(json, 'value'),
      );
}

class NordHatFeedPropertyV1 {
  NordHatFeedPropertyV1({
    required this.identifier,
    required this.name,
    required this.value,
    required this.unit,
    required this.basis,
    required this.method,
    required this.qualifier,
  }) {
    if (name.trim().isEmpty) {
      throw const FormatException('Feed property name is required.');
    }
    if (!value.isFinite || value < 0) {
      throw const FormatException(
        'Feed property value must be finite and non-negative.',
      );
    }
  }

  final NordHatFeedIdentifierV1 identifier;
  final String name;
  final double value;
  final NordHatFeedConcentrationUnit unit;
  final NordHatFeedBasis basis;
  final NordHatFeedAnalysisMethod method;
  final NordHatFeedValueQualifier qualifier;

  Map<String, Object?> toJson() => <String, Object?>{
    'propertyIdentifier': identifier.toJson(),
    'name': name.trim(),
    'value': value,
    'unit': unit.wireValue,
    'basis': basis.name,
    'method': method.name,
    'qualifier': qualifier.name,
  };

  factory NordHatFeedPropertyV1.fromJson(Map<String, dynamic> json) =>
      NordHatFeedPropertyV1(
        identifier: NordHatFeedIdentifierV1.fromJson(
          _requiredMap(json, 'propertyIdentifier'),
        ),
        name: _requiredString(json, 'name'),
        value: _requiredNumber(json, 'value'),
        unit: NordHatFeedConcentrationUnitWire.parse(
          _requiredString(json, 'unit'),
        ),
        basis: _strictEnum(
          NordHatFeedBasis.values,
          _requiredString(json, 'basis'),
          'basis',
        ),
        method: _strictEnum(
          NordHatFeedAnalysisMethod.values,
          _requiredString(json, 'method'),
          'method',
        ),
        qualifier: _strictEnum(
          NordHatFeedValueQualifier.values,
          _requiredString(json, 'qualifier'),
          'qualifier',
        ),
      );
}

class NordHatFeedRecordV1 {
  NordHatFeedRecordV1({
    required this.feedId,
    required this.revision,
    required this.name,
    required this.active,
    required this.dryMatterPercentAsFed,
    required List<NordHatFeedPropertyV1> properties,
    required List<NordHatFeedIdentifierV1> externalIdentifiers,
    required this.source,
    required this.sourceId,
    required this.issuer,
    required this.createdAt,
    required this.revisedAt,
    this.category,
    this.feedType,
    this.derivedFromFeedId,
  }) : properties = List<NordHatFeedPropertyV1>.unmodifiable(properties),
       externalIdentifiers = List<NordHatFeedIdentifierV1>.unmodifiable(
         externalIdentifiers,
       ) {
    _validate();
  }

  static const String protocol = 'org.nordhat.feed';
  static const String protocolVersion = '1.0.0';

  final String feedId;
  final int revision;
  final String name;
  final bool active;
  final String? category;
  final NordHatFeedIdentifierV1? feedType;
  final List<NordHatFeedIdentifierV1> externalIdentifiers;
  final double dryMatterPercentAsFed;
  final List<NordHatFeedPropertyV1> properties;
  final String? derivedFromFeedId;
  final String source;
  final String sourceId;
  final String issuer;
  final DateTime createdAt;
  final DateTime revisedAt;

  Map<String, Object?> toJson() => <String, Object?>{
    'protocol': protocol,
    'protocolVersion': protocolVersion,
    'feedId': feedId.trim(),
    'revision': revision,
    'name': name.trim(),
    'active': active,
    if (category?.trim().isNotEmpty ?? false) 'category': category!.trim(),
    if (feedType != null) 'feedType': feedType!.toJson(),
    'externalIdentifiers': externalIdentifiers
        .map((identifier) => identifier.toJson())
        .toList(growable: false),
    'dryMatterPercentAsFed': dryMatterPercentAsFed,
    'properties': properties
        .map((property) => property.toJson())
        .toList(growable: false),
    if (derivedFromFeedId != null) 'derivedFromFeedId': derivedFromFeedId,
    'source': source.trim(),
    'sourceId': sourceId.trim(),
    'issuer': issuer.trim(),
    'createdAt': createdAt.toUtc().toIso8601String(),
    'revisedAt': revisedAt.toUtc().toIso8601String(),
  };

  factory NordHatFeedRecordV1.fromJson(Map<String, dynamic> json) {
    if (_requiredString(json, 'protocol') != protocol ||
        _requiredString(json, 'protocolVersion') != protocolVersion) {
      throw const FormatException('Unsupported NordHat Feed Protocol version.');
    }
    return NordHatFeedRecordV1(
      feedId: _requiredString(json, 'feedId'),
      revision: _requiredInt(json, 'revision'),
      name: _requiredString(json, 'name'),
      active: _requiredBool(json, 'active'),
      category: _optionalString(json, 'category'),
      feedType: _optionalIdentifier(json['feedType']),
      externalIdentifiers: _mapList(
        json['externalIdentifiers'],
        NordHatFeedIdentifierV1.fromJson,
        'externalIdentifiers',
      ),
      dryMatterPercentAsFed: _requiredNumber(json, 'dryMatterPercentAsFed'),
      properties: _mapList(
        json['properties'],
        NordHatFeedPropertyV1.fromJson,
        'properties',
      ),
      derivedFromFeedId: _optionalString(json, 'derivedFromFeedId'),
      source: _requiredString(json, 'source'),
      sourceId: _requiredString(json, 'sourceId'),
      issuer: _requiredString(json, 'issuer'),
      createdAt: _requiredDate(json, 'createdAt'),
      revisedAt: _requiredDate(json, 'revisedAt'),
    );
  }

  static bool isUuidV4(String value) => RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
    caseSensitive: false,
  ).hasMatch(value.trim());

  void _validate() {
    if (!isUuidV4(feedId)) {
      throw const FormatException('feedId must be a UUID v4.');
    }
    if (derivedFromFeedId != null && !isUuidV4(derivedFromFeedId!)) {
      throw const FormatException('derivedFromFeedId must be a UUID v4.');
    }
    if (revision <= 0 || name.trim().isEmpty) {
      throw const FormatException('Feed revision and name are required.');
    }
    if (!dryMatterPercentAsFed.isFinite ||
        dryMatterPercentAsFed <= 0 ||
        dryMatterPercentAsFed > 100) {
      throw const FormatException(
        'Dry matter must be in the interval (0, 100].',
      );
    }
    if (source.trim().isEmpty ||
        sourceId.trim().isEmpty ||
        issuer.trim().isEmpty) {
      throw const FormatException(
        'Feed source, sourceId and issuer are required.',
      );
    }
    if (revisedAt.toUtc().isBefore(createdAt.toUtc())) {
      throw const FormatException('Feed revision cannot precede creation.');
    }
  }
}

extension NordHatFeedConcentrationUnitWire on NordHatFeedConcentrationUnit {
  String get wireValue => switch (this) {
    NordHatFeedConcentrationUnit.percent => '%',
    NordHatFeedConcentrationUnit.gPerKg => 'g/kg',
    NordHatFeedConcentrationUnit.mgPerKg => 'mg/kg',
    NordHatFeedConcentrationUnit.iuPerKg => 'IU/kg',
  };

  static NordHatFeedConcentrationUnit parse(String value) => switch (value) {
    '%' => NordHatFeedConcentrationUnit.percent,
    'g/kg' => NordHatFeedConcentrationUnit.gPerKg,
    'mg/kg' => NordHatFeedConcentrationUnit.mgPerKg,
    'IU/kg' => NordHatFeedConcentrationUnit.iuPerKg,
    _ => throw FormatException('Unsupported concentration unit: $value.'),
  };
}

String _requiredString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! String || value.trim().isEmpty) {
    throw FormatException('$key must be a non-empty string.');
  }
  return value;
}

String? _optionalString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value == null) return null;
  if (value is! String || value.trim().isEmpty) {
    throw FormatException('$key must be a non-empty string when present.');
  }
  return value;
}

double _requiredNumber(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! num) throw FormatException('$key must be numeric.');
  return value.toDouble();
}

int _requiredInt(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! int) throw FormatException('$key must be an integer.');
  return value;
}

bool _requiredBool(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! bool) throw FormatException('$key must be boolean.');
  return value;
}

DateTime _requiredDate(Map<String, dynamic> json, String key) {
  final value = _requiredString(json, key);
  final parsed = DateTime.tryParse(value);
  if (parsed == null) throw FormatException('$key must be an ISO-8601 date.');
  return parsed.toUtc();
}

Map<String, dynamic> _requiredMap(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! Map) throw FormatException('$key must be an object.');
  return Map<String, dynamic>.from(value);
}

NordHatFeedIdentifierV1? _optionalIdentifier(Object? value) {
  if (value == null) return null;
  if (value is! Map) throw const FormatException('feedType must be an object.');
  return NordHatFeedIdentifierV1.fromJson(Map<String, dynamic>.from(value));
}

List<T> _mapList<T>(
  Object? value,
  T Function(Map<String, dynamic>) decode,
  String field,
) {
  if (value is! List) throw FormatException('$field must be an array.');
  return value
      .map((item) {
        if (item is! Map)
          throw FormatException('$field items must be objects.');
        return decode(Map<String, dynamic>.from(item));
      })
      .toList(growable: false);
}

T _strictEnum<T extends Enum>(List<T> values, String raw, String field) {
  for (final value in values) {
    if (value.name == raw) return value;
  }
  throw FormatException('Unsupported $field: $raw.');
}
