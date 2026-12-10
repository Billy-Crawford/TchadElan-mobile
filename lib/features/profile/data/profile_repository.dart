import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/logging/app_logger.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../auth/application/auth_session_provider.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/domain/auth_models.dart';
import '../../orientation/data/orientation_repository.dart';
import '../../orientation/domain/orientation_models.dart';
import '../domain/profile_models.dart';

class ProfileRepository {
  ProfileRepository(
    this._dio, {
    AppLogger logger = const AppLogger(name: 'tchadelan.profile'),
  }) : _logger = logger;

  final Dio _dio;
  final AppLogger _logger;

  Future<List<ProfileSnapshotModel>> fetchSnapshots() async {
    try {
      final resp = await _dio.get<dynamic>('/api/v1/me/profile/snapshots/');
      final data = resp.data;
      final list = data is List
          ? data
          : (data is Map<String, dynamic> && data['results'] is List)
              ? data['results'] as List<dynamic>
              : const <dynamic>[];
      return list
          .whereType<Map<String, dynamic>>()
          .map(ProfileSnapshotModel.fromJson)
          .toList(growable: false);
    } on DioException catch (e) {
      _logger.warning('profile_snapshots_failed', {'status': e.response?.statusCode});
      throw ApiException.fromDio(e);
    }
  }

  Future<StudentProfileData> updateProfile({
    String? schoolName,
    String? city,
    String? gradeLevel,
    String? series,
    String? mobilityPreference,
    int? budgetMaxFcfa,
    String? birthDate,
    String? parentName,
    String? parentEmail,
    String? parentPhone,
  }) async {
    try {
      final resp = await _dio.patch<Map<String, dynamic>>(
        '/api/v1/me/profile/',
        data: <String, dynamic>{
          'school_name': ?schoolName?.trim(),
          'city': ?city?.trim(),
          'grade_level': ?gradeLevel,
          'series': ?series,
          'mobility_preference': ?mobilityPreference,
          'budget_max_fcfa': ?budgetMaxFcfa,
          if (birthDate != null && birthDate.trim().isNotEmpty)
            'birth_date': birthDate.trim(),
          'parent_name': ?parentName?.trim(),
          'parent_email': ?parentEmail?.trim(),
          if (parentPhone != null) 'parent_phone_e164': parentPhone.trim(),
        },
      );
      _logger.info('profile_updated');
      return StudentProfileData.fromJson(resp.data ?? const <String, dynamic>{});
    } on DioException catch (e) {
      _logger.warning('profile_update_failed', {'status': e.response?.statusCode});
      throw ApiException.fromDio(e);
    }
  }
}

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository(ref.watch(apiDioProvider));
});

final fullProfileProvider = FutureProvider.autoDispose<FullProfileBundle>((ref) async {
  final sessionUser = ref.read(authSessionProvider).user;
  final authRepo = ref.watch(authRepositoryProvider);
  final orientationRepo = ref.watch(orientationRepositoryProvider);
  final profileRepo = ref.watch(profileRepositoryProvider);

  AuthUser? user = sessionUser;
  if (user == null) {
    try {
      user = await authRepo.fetchMe();
    } catch (_) {
      user = null;
    }
  }

  final results = await Future.wait<dynamic>([
    orientationRepo.fetchProfile(),
    profileRepo.fetchSnapshots(),
    orientationRepo.fetchSessions(),
  ]);

  return FullProfileBundle(
    user: user,
    profile: results[0] as StudentProfileData,
    snapshots: results[1] as List<ProfileSnapshotModel>,
    sessions: results[2] as List<OrientationSessionResult>,
  );
});
