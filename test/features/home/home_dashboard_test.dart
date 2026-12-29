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
import 'package:tchadelan_mobile/features/home/presentation/home_screen.dart';

typedef _Handler = ResponseBody Function(RequestOptions options);

class _DashboardAdapter implements HttpClientAdapter {
  _DashboardAdapter(this._handler);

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
  testWidgets('HomeScreen shows personalized greeting, 75% progress, recommendations & detail sheet',
      (tester) async {
    final storage = InMemoryTokenStorage();
    await storage.saveTokens(access: 'jwt-ok', refresh: 'refresh-ok');
    const config = AppConfig(apiBaseUrl: 'https://api.test.td');
    final dio = createApiDio(config: config, tokenStorage: storage);

    dio.httpClientAdapter = _DashboardAdapter((options) {
      if (options.path == '/api/v1/auth/me/') {
        return _json({
          'id': 'u-1',
          'email': 'mahamat@example.td',
          'first_name': 'Mahamat',
          'last_name': 'Nour',
          'role': 'student',
          'is_email_verified': true,
        }, 200);
      }
      if (options.path == '/api/v1/me/profile/') {
        return _json({
          'grade_level': 'terminale',
          'series': 'C',
          'city': "N'Djamena",
          'school_name': 'Lycée Félix Éboué',
          'mobility_preference': 'africa',
          'completion_percentage': 75,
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
              'scores': {'I': 10, 'R': 9},
              'top_codes': ['I', 'R'],
              'top_profiles': [],
              'recommended_programs': [
                {
                  'program_id': 'p-1',
                  'slug': 'genie-civil-btp',
                  'title': 'Génie Civil & BTP',
                  'level': 'Bac +5 (Ingénieur)',
                  'match_score': 92,
                  'matched_riasec': ['I', 'R'],
                  'reasons': ['Adaptée à ta série C', 'Forte demande au Tchad'],
                  'confidence_level': 'high',
                },
              ],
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
        child: MaterialApp(theme: buildHorizonTheme(), home: const HomeScreen()),
      ),
    );
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('Bonjour Mahamat'), findsOneWidget);
    expect(find.text('75 %'), findsOneWidget);

    await tester.dragUntilVisible(
      find.text('Très compatible'),
      find.byType(ListView).first,
      const Offset(0, -250),
    );
    await tester.pumpAndSettle();

    expect(find.text('Très compatible'), findsOneWidget);
    expect(find.text('Génie Civil & BTP'), findsOneWidget);

    await tester.ensureVisible(find.text('Génie Civil & BTP'));
    await tester.tap(find.text('Génie Civil & BTP'));
    await tester.pumpAndSettle();
    expect(find.text('Pourquoi cette piste ressort pour toi'), findsOneWidget);
    expect(find.textContaining('sans garantie d’admission'), findsOneWidget);
  });

  testWidgets('HomeScreen recovers from offline error and has zero overflow at 360x640 (1.3x)',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final storage = InMemoryTokenStorage();
    await storage.saveTokens(access: 'jwt-ok', refresh: 'refresh-ok');
    const config = AppConfig(apiBaseUrl: 'https://api.test.td');
    final dio = createApiDio(config: config, tokenStorage: storage);

    var failFirst = true;
    dio.httpClientAdapter = _DashboardAdapter((options) {
      if (failFirst) {
        return _json({'detail': 'Serveur indisponible'}, 503);
      }
      if (options.path == '/api/v1/auth/me/') {
        return _json({
          'id': 'u-1',
          'email': 'a@example.td',
          'first_name': 'Amina',
          'last_name': 'Saleh',
          'role': 'student',
          'is_email_verified': true,
        }, 200);
      }
      if (options.path == '/api/v1/me/profile/') {
        return _json({
          'grade_level': 'premiere',
          'series': 'D',
          'mobility_preference': 'tchad_only',
          'completion_percentage': 45,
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
          child: MaterialApp(theme: buildHorizonTheme(), home: const HomeScreen()),
        ),
      ),
    );
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('Réessayer'), findsOneWidget);
    failFirst = false;
    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();

    expect(find.text('Bonjour Amina'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
