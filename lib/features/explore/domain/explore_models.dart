class OfflineResource<T> {
  const OfflineResource({
    required this.data,
    this.fromCache = false,
    this.cachedAt,
  });

  final T data;
  final bool fromCache;
  final String? cachedAt;
}

class ProgramSummary {
  const ProgramSummary({
    required this.id,
    required this.slug,
    required this.title,
    required this.level,
    this.durationYears,
    required this.summary,
    this.compatibleSeries = const <String>[],
    this.riasecCodes = const <String>[],
    this.costMinFcfa,
    this.costMaxFcfa,
    this.confidenceLevel = 'medium',
    this.verifiedAt,
    this.isStaleWarning = false,
  });

  factory ProgramSummary.fromJson(Map<String, dynamic> json) {
    return ProgramSummary(
      id: json['id']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      level: json['level']?.toString() ?? '',
      durationYears: (json['duration_years'] as num?)?.toInt(),
      summary: json['summary']?.toString() ?? '',
      compatibleSeries: _toStringList(json['compatible_series']),
      riasecCodes: _toStringList(json['riasec_codes']),
      costMinFcfa: (json['indicative_cost_min_fcfa'] as num?)?.toInt(),
      costMaxFcfa: (json['indicative_cost_max_fcfa'] as num?)?.toInt(),
      confidenceLevel: json['confidence_level']?.toString() ?? 'medium',
      verifiedAt: json['verified_at']?.toString(),
      isStaleWarning: json['is_stale_warning'] == true,
    );
  }

  final String id;
  final String slug;
  final String title;
  final String level;
  final int? durationYears;
  final String summary;
  final List<String> compatibleSeries;
  final List<String> riasecCodes;
  final int? costMinFcfa;
  final int? costMaxFcfa;
  final String confidenceLevel;
  final String? verifiedAt;
  final bool isStaleWarning;
}

class ProgramDetail {
  const ProgramDetail({
    required this.summary,
    this.admissionRequirements = '',
    this.keySubjects = const <String>[],
    this.outletsByZone = const <String, String>{},
    this.sources = const <String>[],
  });

  factory ProgramDetail.fromJson(Map<String, dynamic> json) {
    final outletsRaw = json['outlets_by_zone'];
    final outlets = <String, String>{};
    if (outletsRaw is Map) {
      for (final entry in outletsRaw.entries) {
        final v = entry.value;
        final text = v is List ? v.join(', ') : v?.toString() ?? '';
        if (text.trim().isNotEmpty) {
          outlets[entry.key.toString()] = text.trim();
        }
      }
    }

    return ProgramDetail(
      summary: ProgramSummary.fromJson(json),
      admissionRequirements: json['admission_requirements']?.toString() ?? '',
      keySubjects: _toStringList(json['key_subjects']),
      outletsByZone: outlets,
      sources: _parseSources(json['sources']),
    );
  }

  final ProgramSummary summary;
  final String admissionRequirements;
  final List<String> keySubjects;
  final Map<String, String> outletsByZone;
  final List<String> sources;
}

class CareerSummary {
  const CareerSummary({
    required this.id,
    required this.slug,
    required this.title,
    required this.description,
    this.confidenceLevel = 'medium',
    this.verifiedAt,
  });

  factory CareerSummary.fromJson(Map<String, dynamic> json) {
    return CareerSummary(
      id: json['id']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      confidenceLevel: json['confidence_level']?.toString() ?? 'medium',
      verifiedAt: json['verified_at']?.toString(),
    );
  }

  final String id;
  final String slug;
  final String title;
  final String description;
  final String confidenceLevel;
  final String? verifiedAt;
}

class CareerDetail {
  const CareerDetail({
    required this.summary,
    this.requiredSkills = const <String>[],
    this.typicalEmployers = const <String>[],
    this.evolutionProspects = '',
    this.sources = const <String>[],
  });

  factory CareerDetail.fromJson(Map<String, dynamic> json) {
    return CareerDetail(
      summary: CareerSummary.fromJson(json),
      requiredSkills: _toStringList(json['required_skills']),
      typicalEmployers: _toStringList(json['typical_employers']),
      evolutionProspects: json['evolution_prospects']?.toString() ?? '',
      sources: _parseSources(json['sources']),
    );
  }

  final CareerSummary summary;
  final List<String> requiredSkills;
  final List<String> typicalEmployers;
  final String evolutionProspects;
  final List<String> sources;
}

class SchoolSummary {
  const SchoolSummary({
    required this.id,
    required this.slug,
    required this.name,
    required this.country,
    required this.city,
    required this.zone,
    this.isPartner = false,
    this.confidenceLevel = 'medium',
    this.verifiedAt,
  });

  factory SchoolSummary.fromJson(Map<String, dynamic> json) {
    return SchoolSummary(
      id: json['id']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      country: json['country']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      zone: json['zone']?.toString() ?? 'tchad',
      isPartner: json['is_partner'] == true,
      confidenceLevel: json['confidence_level']?.toString() ?? 'medium',
      verifiedAt: json['verified_at']?.toString(),
    );
  }

  final String id;
  final String slug;
  final String name;
  final String country;
  final String city;
  final String zone;
  final bool isPartner;
  final String confidenceLevel;
  final String? verifiedAt;
}

class SchoolDetail {
  const SchoolDetail({
    required this.summary,
    this.description = '',
    this.website = '',
    this.admissionDeadlines = '',
    this.sources = const <String>[],
  });

  factory SchoolDetail.fromJson(Map<String, dynamic> json) {
    return SchoolDetail(
      summary: SchoolSummary.fromJson(json),
      description: json['description']?.toString() ?? '',
      website: json['website']?.toString() ?? '',
      admissionDeadlines: json['admission_deadlines']?.toString() ?? '',
      sources: _parseSources(json['sources']),
    );
  }

  final SchoolSummary summary;
  final String description;
  final String website;
  final String admissionDeadlines;
  final List<String> sources;
}

List<String> _toStringList(dynamic raw) {
  if (raw is! List) return const <String>[];
  return raw.map((e) => e.toString()).toList(growable: false);
}

List<String> _parseSources(dynamic raw) {
  if (raw is! List) return const <String>[];
  final out = <String>[];
  for (final item in raw) {
    if (item is String && item.trim().isNotEmpty) {
      out.add(item.trim());
    } else if (item is Map) {
      final label = (item['label'] ?? item['title'] ?? item['name'] ?? '').toString().trim();
      final url = (item['url'] ?? '').toString().trim();
      if (label.isNotEmpty) {
        out.add(url.isNotEmpty ? '$label ($url)' : label);
      } else if (url.isNotEmpty) {
        out.add(url);
      }
    }
  }
  return out;
}
