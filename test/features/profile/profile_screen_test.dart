import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tchadelan_mobile/core/config/app_config.dart';
import 'package:tchadelan_mobile/core/network/api_client.dart';
import 'package:tchadelan_mobile/core/network/token_storage.dart';
import 'package:tchadelan_mobile/core/theme/horizon_theme.dart';
import 'package:tchadelan_mobile/features/profile/presentation/profile_screen.dart';

typedef _Handler = ResponseBody Function(RequestOptions options);

class _ProfileAdapter implements HttpClientAdapter {
  _ProfileAdapter(this._handler);

  final _Handler _handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return _handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(Object body, int status) {
  return ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

void main() {
  testWidgets(
      'ProfileScreen displays full student bundle, RIASEC history, EF-15 snapshots & edits profile',
      (tester) async {
    final storage = InMemoryTokenStorage();
    await storage.saveTokens(access: 'jwt-ok', refresh: 'refresh-ok');
    const config = AppConfig(apiBaseUrl: 'https://api.test.td');
    final dio = createApiDio(config: config, tokenStorage: storage);

    var city = "N'Djamena";
    dio.httpClientAdapter = _ProfileAdapter((options) {
      if (options.path == '/api/v1/auth/me/') {
        return _json({
          'id': 'u-1',
          'email': 'moussa.ali@example.td',
          'phone_e164': '+23566123456',
          'first_name': 'Moussa',
          'last_name': 'Ali',
          'role': 'student',
          'is_email_verified': true,
        }, 200);
      }
      if (options.path == '/api/v1/me/profile/' && options.method == 'GET') {
        return _json({
          'birth_date': '2009-04-12',
          'school_name': 'Lycée Félix Éboué',
          'city': city,
          'grade_level': 'terminale',
          'series': 'C',
          'budget_max_fcfa': 400000,
          'is_minor': true,
          'completion_percentage': 80,
          'parent_name': 'Ali Mahamat',
          'parent_email': 'ali@example.td',
        }, 200);
      }
      if (options.path == '/api/v1/me/profile/' && options.method == 'PATCH') {
        final data = options.data as Map<String, dynamic>;
        city = data['city']?.toString() ?? city;
        return _json({
          'school_name': 'Lycée Félix Éboué',
          'city': city,
          'grade_level': 'terminale',
          'series': 'C',
          'budget_max_fcfa': 400000,
          'is_minor': true,
          'completion_percentage': 85,
        }, 200);
      }
      if (options.path == '/api/v1/me/profile/snapshots/') {
        return _json({
          'results': [
            {
              'id': 'snap-1',
              'school_year': '2025-2026',
              'grade_level': 'premiere',
              'series': 'C',
              'mobility_preference': 'tchad_only',
              'captured_at': '2026-06-01T00:00:00Z',
            }
          ]
        }, 200);
      }
      if (options.path == '/api/v1/orientation/sessions/') {
        return _json({
          'results': [
            {
              'id': 'sess-1',
              'school_year': '2026-2027',
              'grade_level': 'terminale',
              'series': 'C',
              'scores': {'I': 12, 'R': 9},
              'top_codes': ['I', 'R'],
              'top_profiles': [],
              'recommended_programs': [],
              'completed_at': '2026-12-09T12:00:00Z',
            }
          ]
        }, 200);
      }
      return _json({'detail': 'not_found'}, 404);
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appConfigProvider.overrideWithValue(config),
          tokenStorageProvider.overrideWithValue(storage),
          apiDioProvider.overrideWithValue(dio),
        ],
        child: MaterialApp(theme: buildHorizonTheme(), home: const ProfileScreen()),
      ),
    );
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('Moussa Ali'), findsOneWidget);
    expect(find.text('Lycée Félix Éboué'), findsOneWidget);
    expect(find.textContaining('12 avril 2009'), findsOneWidget);
    expect(find.text('400 000 FCFA/an'), findsOneWidget);
    expect(find.textContaining('Terminale'), findsOneWidget);

    await tester.dragUntilVisible(
      find.textContaining('Snapshots annuels (EF-15) : 1'),
      find.byType(ListView),
      const Offset(0, -250),
    );
    await tester.pumpAndSettle();
    expect(find.text('Profil : I - R'), findsOneWidget);
    expect(find.textContaining('Complété le 9 décembre 2026'), findsOneWidget);
    expect(find.textContaining('Snapshots annuels (EF-15) : 1'), findsOneWidget);
    expect(find.text('Échanges anonymes avec le Conseiller IA'), findsOneWidget);
    expect(find.textContaining('0 PII'), findsNothing);

    await tester.dragUntilVisible(
      find.byKey(const Key('profile_edit_button')),
      find.byType(ListView),
      const Offset(0, 250),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('profile_edit_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('profile_edit_birth_date_field')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('profile_edit_city_field')), 'Moundou');
    await tester.ensureVisible(find.byKey(const Key('profile_edit_save_button')));
    await tester.tap(find.byKey(const Key('profile_edit_save_button')));
    await tester.pumpAndSettle();

    expect(find.text('Moundou'), findsOneWidget);
  });

  testWidgets('ProfileScreen has zero overflow at 360x640 (1.3x textScaler)',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final storage = InMemoryTokenStorage();
    await storage.saveTokens(access: 'jwt-ok', refresh: 'refresh-ok');
    const config = AppConfig(apiBaseUrl: 'https://api.test.td');
    final dio = createApiDio(config: config, tokenStorage: storage);
    dio.httpClientAdapter = _ProfileAdapter((options) {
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
          'school_name': 'Lycée Félix Éboué',
          'city': "N'Djamena",
          'grade_level': 'terminale',
          'series': 'D',
          'completion_percentage': 70,
        }, 200);
      }
      return _json({'results': <dynamic>[]}, 200);
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appConfigProvider.overrideWithValue(config),
          tokenStorageProvider.overrideWithValue(storage),
          apiDioProvider.overrideWithValue(dio),
        ],
        child: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
          child: MaterialApp(theme: buildHorizonTheme(), home: const ProfileScreen()),
        ),
      ),
    );
    await tester.pump();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
