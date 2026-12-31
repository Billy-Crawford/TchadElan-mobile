import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import '../logging/app_logger.dart';
import 'token_storage.dart';

const _publicAuthPaths = <String>{
  '/api/v1/auth/login/',
  '/api/v1/auth/register/',
  '/api/v1/auth/verify-email/',
  '/api/v1/auth/resend-verification/',
  '/api/v1/auth/password-reset/request/',
  '/api/v1/auth/password-reset/confirm/',
  '/api/v1/auth/token/refresh/',
};

bool _isPublicAuthPath(String path) {
  return _publicAuthPaths.any((publicPath) => path.endsWith(publicPath));
}

/// Construit un client Dio configuré avec rafraîchissement JWT automatique sur 401.
Dio createApiDio({
  required AppConfig config,
  required TokenStorage tokenStorage,
  Dio? refreshDio,
  VoidCallback? onSessionExpired,
  AppLogger logger = const AppLogger(name: 'tchadelan.api'),
}) {
  final baseOptions = BaseOptions(
    baseUrl: config.apiBaseUrl,
    connectTimeout: config.connectTimeout,
    receiveTimeout: config.receiveTimeout,
    headers: const {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    },
  );

  final dio = Dio(baseOptions);
  final refreshClient = refreshDio ?? Dio(baseOptions);

  dio.interceptors.add(
    QueuedInterceptorsWrapper(
      onRequest: (options, handler) async {
        if (!_isPublicAuthPath(options.path)) {
          final access = await tokenStorage.readAccessToken();
          if (access != null && access.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $access';
          }
        }
        handler.next(options);
      },
      onError: (err, handler) async {
        final statusCode = err.response?.statusCode;
        final reqOptions = err.requestOptions;
        final alreadyRetried = reqOptions.extra['_retried'] == true;

        if (statusCode != 401 || _isPublicAuthPath(reqOptions.path) || alreadyRetried) {
          logger.warning('http_error', {
            'path': reqOptions.path,
            'status': statusCode,
          });
          handler.next(err);
          return;
        }

        final refreshToken = await tokenStorage.readRefreshToken();
        if (refreshToken == null || refreshToken.isEmpty) {
          logger.warning('jwt_refresh_missing', {'path': reqOptions.path});
          await tokenStorage.clear();
          onSessionExpired?.call();
          handler.next(err);
          return;
        }

        try {
          final refreshResp = await refreshClient.post<Map<String, dynamic>>(
            '/api/v1/auth/token/refresh/',
            data: {'refresh': refreshToken},
          );
          final body = refreshResp.data;
          final newAccess = body?['access'] as String?;
          final rotatedRefresh = (body?['refresh'] as String?) ?? refreshToken;

          if (newAccess == null || newAccess.isEmpty) {
            logger.warning('jwt_refresh_empty_access', {'path': reqOptions.path});
            await tokenStorage.clear();
            onSessionExpired?.call();
            handler.next(err);
            return;
          }

          await tokenStorage.saveTokens(access: newAccess, refresh: rotatedRefresh);
          logger.info('jwt_refreshed', {'path': reqOptions.path});

          reqOptions.headers['Authorization'] = 'Bearer $newAccess';
          reqOptions.extra['_retried'] = true;

          final retriedResponse = await dio.fetch<dynamic>(reqOptions);
          handler.resolve(retriedResponse);
        } catch (_) {
          logger.warning('jwt_refresh_failed', {'path': reqOptions.path});
          await tokenStorage.clear();
          onSessionExpired?.call();
          handler.next(err);
        }
      },
    ),
  );

  return dio;
}

final appConfigProvider = Provider<AppConfig>((ref) {
  return AppConfig.fromEnvironment();
});

final tokenStorageProvider = Provider<TokenStorage>((ref) {
  return SecureTokenStorage();
});

final sessionExpiredNotifierProvider = Provider<ValueNotifier<int>>((ref) {
  final notifier = ValueNotifier<int>(0);
  ref.onDispose(notifier.dispose);
  return notifier;
});

final sessionExpiredCallbackProvider = Provider<VoidCallback?>((ref) {
  final expiredNotifier = ref.watch(sessionExpiredNotifierProvider);
  return () => expiredNotifier.value++;
});

final apiDioProvider = Provider<Dio>((ref) {
  final config = ref.watch(appConfigProvider);
  final tokenStorage = ref.watch(tokenStorageProvider);
  final onExpired = ref.watch(sessionExpiredCallbackProvider);
  return createApiDio(
    config: config,
    tokenStorage: tokenStorage,
    onSessionExpired: onExpired,
  );
});
