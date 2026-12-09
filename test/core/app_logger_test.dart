import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:tchadelan_mobile/core/logging/app_logger.dart';

void main() {
  test('AppLogger redacts all PII and auth secrets automatically', () {
    final emitted = <String>[];
    final logger = AppLogger(
      sink: (line, {required int level}) => emitted.add(line),
    );

    logger.info('auth_attempt', {
      'path': '/api/v1/auth/login/',
      'email': 'moussa.ali@example.td',
      'phone_e164': '+23566123456',
      'password': 'StrongPassword123',
      'access_token': 'eyJhbGciOiJIUzI1NiJ9',
      'nested': <String, Object?>{
        'refresh': 'secret-refresh',
        'authorization': 'Bearer xyz',
        'status_code': 200,
      },
    });

    expect(emitted.length, 1);
    final raw = emitted.single;
    expect(raw, isNot(contains('moussa.ali@example.td')));
    expect(raw, isNot(contains('+23566123456')));
    expect(raw, isNot(contains('StrongPassword123')));
    expect(raw, isNot(contains('eyJhbGciOiJIUzI1NiJ9')));
    expect(raw, isNot(contains('secret-refresh')));
    expect(raw, isNot(contains('Bearer xyz')));

    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    expect(decoded['level'], 'INFO');
    expect(decoded['event'], 'auth_attempt');
    final data = decoded['data'] as Map<String, dynamic>;
    expect(data['path'], '/api/v1/auth/login/');
    expect(data['email'], '[REDACTED]');
    expect(data['phone_e164'], '[REDACTED]');
    expect(data['password'], '[REDACTED]');
    expect(data['access_token'], '[REDACTED]');
    expect((data['nested'] as Map<String, dynamic>)['status_code'], 200);
    expect((data['nested'] as Map<String, dynamic>)['refresh'], '[REDACTED]');
  });
}
