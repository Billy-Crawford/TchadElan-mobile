import '../../auth/domain/auth_models.dart';
import '../../orientation/domain/orientation_models.dart';

class ProfileSnapshotModel {
  const ProfileSnapshotModel({
    required this.id,
    required this.schoolYear,
    required this.gradeLevel,
    required this.series,
    required this.mobilityPreference,
    this.budgetMaxFcfa,
    required this.capturedAt,
  });

  factory ProfileSnapshotModel.fromJson(Map<String, dynamic> json) {
    final budgetRaw = json['budget_max_fcfa'];
    return ProfileSnapshotModel(
      id: json['id']?.toString() ?? '',
      schoolYear: json['school_year']?.toString() ?? '',
      gradeLevel: json['grade_level']?.toString() ?? '',
      series: json['series']?.toString() ?? '',
      mobilityPreference: json['mobility_preference']?.toString() ?? '',
      budgetMaxFcfa: budgetRaw is num ? budgetRaw.toInt() : int.tryParse('$budgetRaw'),
      capturedAt: json['captured_at']?.toString() ?? '',
    );
  }

  final String id;
  final String schoolYear;
  final String gradeLevel;
  final String series;
  final String mobilityPreference;
  final int? budgetMaxFcfa;
  final String capturedAt;
}

class FullProfileBundle {
  const FullProfileBundle({
    required this.user,
    required this.profile,
    required this.snapshots,
    required this.sessions,
  });

  final AuthUser? user;
  final StudentProfileData profile;
  final List<ProfileSnapshotModel> snapshots;
  final List<OrientationSessionResult> sessions;
}
