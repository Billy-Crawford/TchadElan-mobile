import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tchadelan_mobile/app.dart';
import 'package:tchadelan_mobile/core/cache/offline_cache_store.dart';
import 'package:tchadelan_mobile/core/config/app_config.dart';
import 'package:tchadelan_mobile/core/logging/app_logger.dart';
import 'package:tchadelan_mobile/core/network/api_client.dart';
import 'package:tchadelan_mobile/core/network/api_exception.dart';
import 'package:tchadelan_mobile/core/network/token_storage.dart';
import 'package:tchadelan_mobile/core/theme/horizon_theme.dart';
import 'package:tchadelan_mobile/features/auth/data/auth_repository.dart';
import 'package:tchadelan_mobile/features/auth/presentation/login_screen.dart';
import 'package:tchadelan_mobile/features/auth/presentation/register_screen.dart';
import 'package:tchadelan_mobile/features/auth/presentation/verify_email_screen.dart';

typedef _Handler = ResponseBody Function(RequestOptions options);

class _MockAdapter implements HttpClientAdapter {
  _MockAdapter(this._handler);

  final _Handler _handler;
  final List<RequestOptions> requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return _handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(Map<String, dynamic> body, int status) {
  return ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

void main() {
  test('AuthRepository maps 403 unverified email cleanly without leaking PII in logs',
      () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://api.test.td'));
    dio.httpClientAdapter = _MockAdapter(
      (_) => _json(
        {
          'detail': "Active d'abord ton compte via le lien envoyé par e-mail.",
          'code': 'email_not_verified',
        },
        403,
      ),
    );
    final logs = <String>[];
    final repo = AuthRepository(
      dio,
      logger: AppLogger(sink: (line, {required int level}) => logs.add(line)),
    );

    await expectLater(
      () => repo.login(identifier: 'moussa.secret@example.td', password: 'SecretPassword!'),
      throwsA(
        isA<ApiException>()
            .having((e) => e.statusCode, 'statusCode', 403)
            .having((e) => e.code, 'code', 'email_not_verified'),
      ),
    );

    expect(logs.join('\n'), isNot(contains('moussa.secret@example.td')));
    expect(logs.join('\n'), isNot(contains('SecretPassword!')));
  });

  testWidgets('full Auth flow: Landing -> Register (CGU) -> Verify -> Login -> Home',
      (tester) async {
    final tokenStorage = InMemoryTokenStorage();
    final cacheStore = InMemoryOfflineCacheStore();
    const config = AppConfig(apiBaseUrl: 'https://api.test.td');
    final dio = createApiDio(config: config, tokenStorage: tokenStorage);

    dio.httpClientAdapter = _MockAdapter((options) {
      if (options.path == '/api/v1/auth/register/') {
        final data = options.data as Map<String, dynamic>;
        expect(data['accept_terms'], isTrue);
        expect(data['phone'], '66123456');
        return _json({
          'id': 'u-1',
          'email': data['email'],
          'phone_e164': '+23566123456',
          'first_name': data['first_name'],
          'last_name': data['last_name'],
          'role': 'student',
          'is_email_verified': false,
        }, 201);
      }
      if (options.path == '/api/v1/auth/verify-email/') {
        final data = options.data as Map<String, dynamic>;
        expect(data['email'], 'moussa.ali@example.td');
        expect(data['code'], '482915');
        return _json({
          'id': 'u-1',
          'email': 'moussa.ali@example.td',
          'first_name': 'Moussa',
          'last_name': 'Ali',
          'role': 'student',
          'is_email_verified': true,
        }, 200);
      }
      if (options.path == '/api/v1/auth/login/') {
        return _json({
          'access': 'jwt-access-ok',
          'refresh': 'jwt-refresh-ok',
          'user': {
            'id': 'u-1',
            'email': 'moussa.ali@example.td',
            'first_name': 'Moussa',
            'last_name': 'Ali',
            'role': 'student',
            'is_email_verified': true,
          },
        }, 200);
      }
      if (options.path == '/api/v1/auth/me/') {
        return _json({
          'id': 'u-1',
          'email': 'moussa.ali@example.td',
          'first_name': 'Moussa',
          'last_name': 'Ali',
          'role': 'student',
          'is_email_verified': true,
        }, 200);
      }
      if (options.path == '/api/v1/me/profile/') {
        return _json({
          'grade_level': 'terminale',
          'series': 'C',
          'mobility_preference': 'tchad_only',
          'completion_percentage': 40,
        }, 200);
      }
      if (options.path == '/api/v1/orientation/sessions/') {
        return _json({'results': <dynamic>[]}, 200);
      }
      return _json({'detail': 'Not found'}, 404);
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appConfigProvider.overrideWithValue(config),
          tokenStorageProvider.overrideWithValue(tokenStorage),
          offlineCacheProvider.overrideWithValue(cacheStore),
          apiDioProvider.overrideWithValue(dio),
        ],
        child: const TchadElanApp(),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Landing -> Créer un compte
    await tester.ensureVisible(find.text('Créer mon compte élève'));
    await tester.tap(find.text('Créer mon compte élève'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('register_first_name_field')), 'Moussa');
    await tester.enterText(find.byKey(const Key('register_last_name_field')), 'Ali');
    await tester.enterText(
      find.byKey(const Key('register_email_field')),
      'moussa.ali@example.td',
    );
    await tester.enterText(find.byKey(const Key('register_phone_field')), '66123456');
    await tester.enterText(
      find.byKey(const Key('register_password_field')),
      'StrongPass!2026',
    );

    // Sans CGU -> blocage
    await tester.ensureVisible(find.byKey(const Key('register_submit_button')));
    await tester.tap(find.byKey(const Key('register_submit_button')));
    await tester.pumpAndSettle();
    expect(find.textContaining('accepter les CGU'), findsOneWidget);

    // Cocher CGU & soumettre
    await tester.tap(find.byKey(const Key('register_terms_checkbox')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('register_submit_button')));
    await tester.pumpAndSettle();

    // 2. Verify Email (6-digit OTP)
    expect(find.text('Activer mon compte'), findsNWidgets(2));
    await tester.enterText(find.byKey(const Key('verify_code_field')), '482915');
    await tester.tap(find.byKey(const Key('verify_submit_button')));
    await tester.pumpAndSettle();

    expect(find.text('Compte activé'), findsOneWidget);
    await tester.tap(find.byKey(const Key('verify_go_login_button')));
    await tester.pumpAndSettle();

    // 3. Login -> Home 5 onglets
    await tester.enterText(
      find.byKey(const Key('login_password_field')),
      'StrongPass!2026',
    );
    await tester.tap(find.byKey(const Key('login_submit_button')));
    await tester.pumpAndSettle();

    expect(find.text('TchadElan'), findsOneWidget);
    expect(await tokenStorage.readAccessToken(), 'jwt-access-ok');
    expect(tokenStorage.lastPersistedArg, isFalse);
  });

  testWidgets('LoginScreen and RegisterScreen have zero overflow at 360x640 (1.3x)',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        child: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
          child: MaterialApp(theme: buildHorizonTheme(), home: const LoginScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      ProviderScope(
        child: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
          child: MaterialApp(theme: buildHorizonTheme(), home: const RegisterScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      ProviderScope(
        child: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
          child: MaterialApp(
            theme: buildHorizonTheme(),
            home: const VerifyEmailScreen(initialEmail: 'moussa.ali@example.td'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
