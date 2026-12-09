import 'package:dio/dio.dart';

/// Exception API normalisée exploitant le champ `code` du backend DRF.
class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.code = 'unknown_error',
  });

  factory ApiException.fromDio(DioException error) {
    final statusCode = error.response?.statusCode;
    final data = error.response?.data;

    var code = 'network_error';
    var message =
        'Connexion difficile. Vérifie ton réseau mobile et réessaie.';

    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      code = 'network_timeout';
      message =
          'Le serveur met trop de temps à répondre (réseau lent). Réessaie.';
    } else if (data is Map<String, dynamic>) {
      if (data['code'] is String && (data['code'] as String).isNotEmpty) {
        code = data['code'] as String;
      } else if (statusCode != null) {
        code = 'http_$statusCode';
      }

      final detail = data['detail'];
      if (detail is String && detail.trim().isNotEmpty) {
        message = detail.trim();
      } else if (data.values.isNotEmpty) {
        final firstVal = data.values.first;
        if (firstVal is List && firstVal.isNotEmpty) {
          message = firstVal.first.toString();
        } else if (firstVal is String && firstVal.isNotEmpty) {
          message = firstVal;
        }
      }
    } else if (statusCode != null) {
      code = 'http_$statusCode';
      message = switch (statusCode) {
        401 => 'Ta session a expiré. Reconnecte-toi pour continuer.',
        403 => "Action non autorisée pour ce compte.",
        404 => 'Information introuvable.',
        429 => 'Trop de requêtes envoyées. Patiente un instant.',
        502 || 503 =>
          'Service momentanément indisponible. Réessaie dans quelques instants.',
        _ => 'Une erreur serveur ($statusCode) est survenue.',
      };
    }

    return ApiException(
      message: message,
      statusCode: statusCode,
      code: code,
    );
  }

  final int? statusCode;
  final String code;
  final String message;

  @override
  String toString() => 'ApiException(statusCode: $statusCode, code: $code, message: $message)';
}
