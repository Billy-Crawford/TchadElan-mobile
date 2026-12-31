import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/logging/app_logger.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../domain/auth_models.dart';

/// Client API pour l'authentification gratuite V1 (`/api/v1/auth/`).
class AuthRepository {
  AuthRepository(
    this._dio, {
    AppLogger logger = const AppLogger(name: 'tchadelan.auth'),
  }) : _logger = logger;

  final Dio _dio;
  final AppLogger _logger;

  Future<AuthUser> register({
    required String email,
    String? phone,
    required String password,
    required String firstName,
    required String lastName,
    required bool acceptTerms,
  }) async {
    try {
      final cleanPhone = phone?.trim();
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/v1/auth/register/',
        data: <String, dynamic>{
          'email': email.trim(),
          if (cleanPhone != null && cleanPhone.isNotEmpty) 'phone': cleanPhone,
          'password': password,
          'first_name': firstName.trim(),
          'last_name': lastName.trim(),
          'accept_terms': acceptTerms,
        },
      );
      _logger.info('auth_register_success', {'status': response.statusCode});
      return AuthUser.fromJson(response.data ?? const <String, dynamic>{});
    } on DioException catch (e) {
      _logger.warning('auth_register_failed', {'status': e.response?.statusCode});
      throw ApiException.fromDio(e);
    }
  }

  Future<AuthUser> verifyEmail({
    required String email,
    required String code,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/v1/auth/verify-email/',
        data: {
          'email': email.trim(),
          'code': code.trim(),
        },
      );
      _logger.info('auth_verify_email_success', {'status': response.statusCode});
      return AuthUser.fromJson(response.data ?? const <String, dynamic>{});
    } on DioException catch (e) {
      _logger.warning('auth_verify_email_failed', {'status': e.response?.statusCode});
      throw ApiException.fromDio(e);
    }
  }

  Future<String> resendVerification(String email) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/v1/auth/resend-verification/',
        data: {'email': email.trim()},
      );
      _logger.info('auth_resend_verification', {'status': response.statusCode});
      return response.data?['detail']?.toString() ??
          'Si ce compte existe, un nouveau code à 6 chiffres a été envoyé.';
    } on DioException catch (e) {
      _logger.warning('auth_resend_failed', {'status': e.response?.statusCode});
      throw ApiException.fromDio(e);
    }
  }

  Future<String> requestPasswordReset(String email) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/v1/auth/password-reset/request/',
        data: {'email': email.trim()},
      );
      _logger.info('auth_password_reset_requested', {'status': response.statusCode});
      return response.data?['detail']?.toString() ??
          'Si ce compte existe, un code à 6 chiffres vient d’être envoyé.';
    } on DioException catch (e) {
      _logger.warning('auth_password_reset_request_failed', {'status': e.response?.statusCode});
      throw ApiException.fromDio(e);
    }
  }

  Future<String> confirmPasswordReset({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/v1/auth/password-reset/confirm/',
        data: {
          'email': email.trim(),
          'code': code.trim(),
          'new_password': newPassword,
        },
      );
      _logger.info('auth_password_reset_confirmed', {'status': response.statusCode});
      return response.data?['detail']?.toString() ??
          'Votre mot de passe a été réinitialisé avec succès.';
    } on DioException catch (e) {
      _logger.warning('auth_password_reset_confirm_failed', {'status': e.response?.statusCode});
      throw ApiException.fromDio(e);
    }
  }

  Future<AuthLoginResult> login({
    required String identifier,
    required String password,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/v1/auth/login/',
        data: {
          'identifier': identifier.trim(),
          'password': password,
        },
      );
      _logger.info('auth_login_success', {'status': response.statusCode});
      return AuthLoginResult.fromJson(response.data ?? const <String, dynamic>{});
    } on DioException catch (e) {
      _logger.warning('auth_login_failed', {'status': e.response?.statusCode});
      throw ApiException.fromDio(e);
    }
  }

  Future<void> logout(String refreshToken) async {
    try {
      await _dio.post<dynamic>(
        '/api/v1/auth/logout/',
        data: {'refresh': refreshToken},
      );
      _logger.info('auth_logout_success');
    } on DioException catch (e) {
      _logger.warning('auth_logout_ignored', {'status': e.response?.statusCode});
    }
  }

  Future<AuthUser> fetchMe() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/api/v1/auth/me/');
      return AuthUser.fromJson(response.data ?? const <String, dynamic>{});
    } on DioException catch (e) {
      _logger.warning('auth_me_failed', {'status': e.response?.statusCode});
      throw ApiException.fromDio(e);
    }
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.watch(apiDioProvider));
});
