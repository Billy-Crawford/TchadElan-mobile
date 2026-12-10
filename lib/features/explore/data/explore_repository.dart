import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/cache/offline_cache_store.dart';
import '../../../core/logging/app_logger.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../domain/explore_models.dart';

class ExploreRepository {
  ExploreRepository(
    this._dio,
    this._cache, {
    AppLogger logger = const AppLogger(name: 'tchadelan.explore'),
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

  Future<OfflineResource<List<T>>> _fetchListWithCache<T>({
    required String cacheKey,
    required String path,
    required Map<String, dynamic> queryParams,
    required T Function(Map<String, dynamic>) mapper,
  }) async {
    try {
      final resp = await _dio.get<dynamic>(path, queryParameters: queryParams);
      final items = _extractMaps(resp.data);
      await _cache.saveJson(cacheKey, {'items': items});
      return OfflineResource<List<T>>(
        data: items.map(mapper).toList(growable: false),
      );
    } on DioException catch (e) {
      _logger.warning('explore_list_network_fallback', {
        'path': path,
        'status': e.response?.statusCode,
      });
      final cached = await _cache.readJson(cacheKey);
      final payload = cached?['payload'];
      if (payload is Map<String, dynamic> && payload['items'] is List) {
        final items = (payload['items'] as List)
            .whereType<Map<String, dynamic>>()
            .map(mapper)
            .toList(growable: false);
        return OfflineResource<List<T>>(
          data: items,
          fromCache: true,
          cachedAt: cached?['cached_at']?.toString(),
        );
      }
      throw ApiException.fromDio(e);
    }
  }

  Future<OfflineResource<T>> _fetchDetailWithCache<T>({
    required String cacheKey,
    required String path,
    required T Function(Map<String, dynamic>) mapper,
  }) async {
    try {
      final resp = await _dio.get<Map<String, dynamic>>(path);
      final map = resp.data ?? const <String, dynamic>{};
      await _cache.saveJson(cacheKey, map);
      return OfflineResource<T>(data: mapper(map));
    } on DioException catch (e) {
      _logger.warning('explore_detail_network_fallback', {
        'path': path,
        'status': e.response?.statusCode,
      });
      final cached = await _cache.readJson(cacheKey);
      final payload = cached?['payload'];
      if (payload is Map<String, dynamic>) {
        return OfflineResource<T>(
          data: mapper(payload),
          fromCache: true,
          cachedAt: cached?['cached_at']?.toString(),
        );
      }
      throw ApiException.fromDio(e);
    }
  }

  Future<OfflineResource<List<ProgramSummary>>> fetchPrograms({
    String query = '',
    String zone = '',
  }) {
    final key = 'programs:${zone.isEmpty ? "all" : zone}:${query.trim().toLowerCase()}';
    return _fetchListWithCache(
      cacheKey: key,
      path: '/api/v1/public/programs/',
      queryParams: {
        if (query.trim().isNotEmpty) 'q': query.trim(),
        if (zone.isNotEmpty) 'zone': zone,
      },
      mapper: ProgramSummary.fromJson,
    );
  }

  Future<OfflineResource<ProgramDetail>> fetchProgramDetail(String slug) {
    return _fetchDetailWithCache(
      cacheKey: 'program:$slug',
      path: '/api/v1/public/programs/$slug/',
      mapper: ProgramDetail.fromJson,
    );
  }

  Future<OfflineResource<List<CareerSummary>>> fetchCareers({String query = ''}) {
    final key = 'careers:${query.trim().toLowerCase()}';
    return _fetchListWithCache(
      cacheKey: key,
      path: '/api/v1/public/careers/',
      queryParams: {
        if (query.trim().isNotEmpty) 'q': query.trim(),
      },
      mapper: CareerSummary.fromJson,
    );
  }

  Future<OfflineResource<CareerDetail>> fetchCareerDetail(String slug) {
    return _fetchDetailWithCache(
      cacheKey: 'career:$slug',
      path: '/api/v1/public/careers/$slug/',
      mapper: CareerDetail.fromJson,
    );
  }

  Future<OfflineResource<List<SchoolSummary>>> fetchSchools({
    String query = '',
    String zone = '',
  }) {
    final key = 'schools:${zone.isEmpty ? "all" : zone}:${query.trim().toLowerCase()}';
    return _fetchListWithCache(
      cacheKey: key,
      path: '/api/v1/public/schools/',
      queryParams: {
        if (query.trim().isNotEmpty) 'q': query.trim(),
        if (zone.isNotEmpty) 'zone': zone,
      },
      mapper: SchoolSummary.fromJson,
    );
  }

  Future<OfflineResource<SchoolDetail>> fetchSchoolDetail(String slug) {
    return _fetchDetailWithCache(
      cacheKey: 'school:$slug',
      path: '/api/v1/public/schools/$slug/',
      mapper: SchoolDetail.fromJson,
    );
  }
}

final exploreRepositoryProvider = Provider<ExploreRepository>((ref) {
  return ExploreRepository(
    ref.watch(apiDioProvider),
    ref.watch(offlineCacheProvider),
  );
});
