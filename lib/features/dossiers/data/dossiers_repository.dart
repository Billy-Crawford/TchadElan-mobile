import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/cache/offline_cache_store.dart';
import '../../../core/logging/app_logger.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../explore/domain/explore_models.dart';
import '../domain/dossiers_models.dart';

class DossiersRepository {
  DossiersRepository(
    this._dio,
    this._cache, {
    AppLogger logger = const AppLogger(name: 'tchadelan.dossiers'),
  }) : _logger = logger;

  final Dio _dio;
  final OfflineCacheStore _cache;
  final AppLogger _logger;

  List<Map<String, dynamic>> _extractMaps(dynamic data) {
    final list = data is List
        ? data
        : (data is Map<String, dynamic> && data['results'] is List)
            ? data['results'] as List<dynamic>
            : const <dynamic>[];
    return list.whereType<Map<String, dynamic>>().toList(growable: false);
  }

  Future<List<ContactRequestModel>> fetchContactRequests() async {
    try {
      final resp = await _dio.get<dynamic>('/api/v1/contacts/');
      return _extractMaps(resp.data)
          .map(ContactRequestModel.fromJson)
          .toList(growable: false);
    } on DioException catch (e) {
      _logger.warning('contacts_fetch_failed', {'status': e.response?.statusCode});
      throw ApiException.fromDio(e);
    }
  }

  Future<ContactRequestModel> createContactRequest({
    required String schoolId,
    String? programId,
    String motivationMessage = '',
    required bool studentConsent,
    String parentName = '',
    String parentEmail = '',
    String parentPhone = '',
  }) async {
    try {
      final resp = await _dio.post<Map<String, dynamic>>(
        '/api/v1/contacts/',
        data: <String, dynamic>{
          'school': schoolId,
          'program': ?programId,
          'motivation_message': motivationMessage.trim(),
          'student_consent': studentConsent,
          if (parentName.trim().isNotEmpty) 'parent_name': parentName.trim(),
          if (parentEmail.trim().isNotEmpty) 'parent_email': parentEmail.trim(),
          if (parentPhone.trim().isNotEmpty) 'parent_phone': parentPhone.trim(),
        },
      );
      _logger.info('contact_request_created', {'school': schoolId});
      return ContactRequestModel.fromJson(resp.data ?? const <String, dynamic>{});
    } on DioException catch (e) {
      _logger.warning('contact_create_failed', {'status': e.response?.statusCode});
      throw ApiException.fromDio(e);
    }
  }

  Future<ContactRequestModel> confirmEnrollment(String contactId) async {
    try {
      final resp = await _dio.post<Map<String, dynamic>>(
        '/api/v1/contacts/$contactId/confirm-enrollment/',
      );
      _logger.info('contact_enrollment_confirmed', {'id': contactId});
      return ContactRequestModel.fromJson(resp.data ?? const <String, dynamic>{});
    } on DioException catch (e) {
      _logger.warning('contact_confirm_failed', {'status': e.response?.statusCode});
      throw ApiException.fromDio(e);
    }
  }

  Future<OfflineResource<List<GuideResourceModel>>> fetchGuides() async {
    const cacheKey = 'guides:all';
    try {
      final resp = await _dio.get<dynamic>('/api/v1/guides/');
      final maps = _extractMaps(resp.data);
      await _cache.saveJson(cacheKey, {'items': maps});
      return OfflineResource<List<GuideResourceModel>>(
        data: maps.map(GuideResourceModel.fromJson).toList(growable: false),
      );
    } on DioException catch (e) {
      _logger.warning('guides_fetch_fallback', {'status': e.response?.statusCode});
      final cached = await _cache.readJson(cacheKey);
      final payload = cached?['payload'];
      if (payload is Map<String, dynamic> && payload['items'] is List) {
        final items = (payload['items'] as List)
            .whereType<Map<String, dynamic>>()
            .map(GuideResourceModel.fromJson)
            .toList(growable: false);
        return OfflineResource<List<GuideResourceModel>>(
          data: items,
          fromCache: true,
          cachedAt: cached?['cached_at']?.toString(),
        );
      }
      throw ApiException.fromDio(e);
    }
  }
}

final dossiersRepositoryProvider = Provider<DossiersRepository>((ref) {
  return DossiersRepository(
    ref.watch(apiDioProvider),
    ref.watch(offlineCacheProvider),
  );
});
