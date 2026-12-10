import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/logging/app_logger.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../domain/orientation_models.dart';

class OrientationRepository {
  OrientationRepository(
    this._dio, {
    AppLogger logger = const AppLogger(name: 'tchadelan.orientation'),
  }) : _logger = logger;

  final Dio _dio;
  final AppLogger _logger;

  Future<StudentProfileData> fetchProfile() async {
    try {
      final resp = await _dio.get<Map<String, dynamic>>('/api/v1/me/profile/');
      return StudentProfileData.fromJson(resp.data ?? const <String, dynamic>{});
    } on DioException catch (e) {
      _logger.warning('profile_fetch_failed', {'status': e.response?.statusCode});
      throw ApiException.fromDio(e);
    }
  }

  Future<StudentProfileData> updateOnboardingProfile({
    required String gradeLevel,
    required String series,
    required String mobilityPreference,
    required List<String> strongSubjects,
    String? birthDate,
    String? city,
    int? budgetMaxFcfa,
  }) async {
    try {
      final resp = await _dio.patch<Map<String, dynamic>>(
        '/api/v1/me/profile/',
        data: <String, dynamic>{
          'grade_level': gradeLevel,
          'series': series,
          'mobility_preference': mobilityPreference,
          'strong_subjects': strongSubjects,
          if (birthDate != null && birthDate.trim().isNotEmpty)
            'birth_date': birthDate.trim(),
          if (city != null && city.trim().isNotEmpty) 'city': city.trim(),
          'budget_max_fcfa': ?budgetMaxFcfa,
        },
      );
      _logger.info('profile_onboarding_saved', {
        'grade_level': gradeLevel,
        'series': series,
      });
      return StudentProfileData.fromJson(resp.data ?? const <String, dynamic>{});
    } on DioException catch (e) {
      _logger.warning('profile_update_failed', {'status': e.response?.statusCode});
      throw ApiException.fromDio(e);
    }
  }

  Future<List<OrientationQuestion>> fetchQuestions() async {
    try {
      final resp = await _dio.get<dynamic>('/api/v1/orientation/questions/');
      final data = resp.data;
      final list = data is List
          ? data
          : (data is Map<String, dynamic> && data['results'] is List)
              ? data['results'] as List
              : const <dynamic>[];
      return list
          .whereType<Map<String, dynamic>>()
          .map(OrientationQuestion.fromJson)
          .toList(growable: false);
    } on DioException catch (e) {
      _logger.warning('orientation_questions_failed', {'status': e.response?.statusCode});
      throw ApiException.fromDio(e);
    }
  }

  Future<OrientationSessionResult> submitSession(Map<String, int> answers) async {
    try {
      final resp = await _dio.post<Map<String, dynamic>>(
        '/api/v1/orientation/sessions/',
        data: {'answers': answers},
      );
      _logger.info('orientation_session_submitted', {'count': answers.length});
      return OrientationSessionResult.fromJson(resp.data ?? const <String, dynamic>{});
    } on DioException catch (e) {
      _logger.warning('orientation_submit_failed', {'status': e.response?.statusCode});
      throw ApiException.fromDio(e);
    }
  }

  Future<List<OrientationSessionResult>> fetchSessions() async {
    try {
      final resp = await _dio.get<dynamic>('/api/v1/orientation/sessions/');
      final data = resp.data;
      final list = data is List
          ? data
          : (data is Map<String, dynamic> && data['results'] is List)
              ? data['results'] as List
              : const <dynamic>[];
      return list
          .whereType<Map<String, dynamic>>()
          .map(OrientationSessionResult.fromJson)
          .toList(growable: false);
    } on DioException catch (e) {
      _logger.warning('orientation_history_failed', {'status': e.response?.statusCode});
      throw ApiException.fromDio(e);
    }
  }
}

final orientationRepositoryProvider = Provider<OrientationRepository>((ref) {
  return OrientationRepository(ref.watch(apiDioProvider));
});
