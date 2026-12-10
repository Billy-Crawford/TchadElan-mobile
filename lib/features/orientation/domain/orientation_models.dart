/// Modèles de profil académique (EF-10) et test RIASEC (EF-11).
class StudentProfileData {
  const StudentProfileData({
    this.birthDate,
    this.schoolYear = '',
    this.gradeLevel = '',
    this.series = '',
    this.city = '',
    this.schoolName = '',
    this.mobilityPreference = 'any',
    this.budgetMaxFcfa,
    this.strongSubjects = const <String>[],
    this.completionPercentage = 0,
    this.isMinor,
    this.parentName = '',
    this.parentEmail = '',
    this.parentPhoneE164 = '',
  });

  factory StudentProfileData.fromJson(Map<String, dynamic> json) {
    final rawSubjects = json['strong_subjects'];
    final subjects = rawSubjects is List
        ? rawSubjects.map((e) => e.toString()).toList(growable: false)
        : const <String>[];
    final budgetRaw = json['budget_max_fcfa'];

    return StudentProfileData(
      birthDate: json['birth_date']?.toString(),
      schoolYear: json['school_year']?.toString() ?? '',
      gradeLevel: json['grade_level']?.toString() ?? '',
      series: json['series']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      schoolName: json['school_name']?.toString() ?? '',
      mobilityPreference: json['mobility_preference']?.toString() ?? 'any',
      budgetMaxFcfa: budgetRaw is num ? budgetRaw.toInt() : int.tryParse('$budgetRaw'),
      strongSubjects: subjects,
      completionPercentage: (json['completion_percentage'] as num?)?.toInt() ?? 0,
      isMinor: json['is_minor'] is bool ? json['is_minor'] as bool : null,
      parentName: json['parent_name']?.toString() ?? '',
      parentEmail: json['parent_email']?.toString() ?? '',
      parentPhoneE164: json['parent_phone_e164']?.toString() ?? '',
    );
  }

  final String? birthDate;
  final String schoolYear;
  final String gradeLevel;
  final String series;
  final String city;
  final String schoolName;
  final String mobilityPreference;
  final int? budgetMaxFcfa;
  final List<String> strongSubjects;
  final int completionPercentage;
  final bool? isMinor;
  final String parentName;
  final String parentEmail;
  final String parentPhoneE164;
}

class OrientationQuestion {
  const OrientationQuestion({
    required this.id,
    required this.order,
    required this.code,
    required this.text,
  });

  factory OrientationQuestion.fromJson(Map<String, dynamic> json) {
    return OrientationQuestion(
      id: json['id']?.toString() ?? '',
      order: (json['order'] as num?)?.toInt() ?? 0,
      code: json['code']?.toString() ?? '',
      text: json['text']?.toString() ?? '',
    );
  }

  final String id;
  final int order;
  final String code;
  final String text;
}

class RiasecTopProfile {
  const RiasecTopProfile({
    required this.code,
    required this.label,
    required this.description,
    required this.score,
  });

  factory RiasecTopProfile.fromJson(Map<String, dynamic> json) {
    return RiasecTopProfile(
      code: json['code']?.toString() ?? '',
      label: json['label']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      score: (json['score'] as num?)?.toInt() ?? 0,
    );
  }

  final String code;
  final String label;
  final String description;
  final int score;
}

class RecommendedProgram {
  const RecommendedProgram({
    required this.programId,
    required this.slug,
    required this.title,
    required this.level,
    required this.matchScore,
    required this.matchedRiasec,
    required this.reasons,
    required this.confidenceLevel,
    this.verifiedAt,
    this.isStaleWarning = false,
  });

  factory RecommendedProgram.fromJson(Map<String, dynamic> json) {
    final riasecList = json['matched_riasec'] is List
        ? (json['matched_riasec'] as List).map((e) => e.toString()).toList(growable: false)
        : const <String>[];
    final reasonsList = json['reasons'] is List
        ? (json['reasons'] as List).map((e) => e.toString()).toList(growable: false)
        : const <String>[];

    return RecommendedProgram(
      programId: json['program_id']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      level: json['level']?.toString() ?? '',
      matchScore: (json['match_score'] as num?)?.toInt() ?? 0,
      matchedRiasec: riasecList,
      reasons: reasonsList,
      confidenceLevel: json['confidence_level']?.toString() ?? 'medium',
      verifiedAt: json['verified_at']?.toString(),
      isStaleWarning: json['is_stale_warning'] == true,
    );
  }

  final String programId;
  final String slug;
  final String title;
  final String level;
  final int matchScore;
  final List<String> matchedRiasec;
  final List<String> reasons;
  final String confidenceLevel;
  final String? verifiedAt;
  final bool isStaleWarning;
}

class OrientationSessionResult {
  const OrientationSessionResult({
    required this.id,
    required this.schoolYear,
    required this.gradeLevel,
    required this.series,
    required this.scores,
    required this.topCodes,
    required this.topProfiles,
    required this.recommendedPrograms,
    required this.completedAt,
  });

  factory OrientationSessionResult.fromJson(Map<String, dynamic> json) {
    final rawScores = json['scores'];
    final scoresMap = <String, int>{};
    if (rawScores is Map) {
      for (final entry in rawScores.entries) {
        final v = entry.value;
        scoresMap[entry.key.toString()] = v is num ? v.toInt() : 0;
      }
    }

    final topCodesList = json['top_codes'] is List
        ? (json['top_codes'] as List).map((e) => e.toString()).toList(growable: false)
        : const <String>[];

    final profilesList = json['top_profiles'] is List
        ? (json['top_profiles'] as List)
            .whereType<Map<String, dynamic>>()
            .map(RiasecTopProfile.fromJson)
            .toList(growable: false)
        : const <RiasecTopProfile>[];

    final programsList = json['recommended_programs'] is List
        ? (json['recommended_programs'] as List)
            .whereType<Map<String, dynamic>>()
            .map(RecommendedProgram.fromJson)
            .toList(growable: false)
        : const <RecommendedProgram>[];

    return OrientationSessionResult(
      id: json['id']?.toString() ?? '',
      schoolYear: json['school_year']?.toString() ?? '',
      gradeLevel: json['grade_level']?.toString() ?? '',
      series: json['series']?.toString() ?? '',
      scores: scoresMap,
      topCodes: topCodesList,
      topProfiles: profilesList,
      recommendedPrograms: programsList,
      completedAt: json['completed_at']?.toString() ?? '',
    );
  }

  final String id;
  final String schoolYear;
  final String gradeLevel;
  final String series;
  final Map<String, int> scores;
  final List<String> topCodes;
  final List<RiasecTopProfile> topProfiles;
  final List<RecommendedProgram> recommendedPrograms;
  final String completedAt;
}
