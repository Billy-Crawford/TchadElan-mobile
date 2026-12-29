import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tchadelan_mobile/app.dart';
import 'package:tchadelan_mobile/core/cache/offline_cache_store.dart';
import 'package:tchadelan_mobile/core/config/app_config.dart';
import 'package:tchadelan_mobile/core/network/api_client.dart';
import 'package:tchadelan_mobile/core/network/token_storage.dart';
import 'package:tchadelan_mobile/core/theme/horizon_theme.dart';
import 'package:tchadelan_mobile/features/orientation/domain/orientation_models.dart';
import 'package:tchadelan_mobile/features/orientation/presentation/orientation_result_screen.dart';
import 'package:tchadelan_mobile/features/orientation/presentation/orientation_test_screen.dart';

typedef _Handler = ResponseBody Function(RequestOptions options);

class _OrientationAdapter implements HttpClientAdapter {
  _OrientationAdapter(this._handler);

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
      'full orientation flow: Home -> Onboarding -> retry error -> RIASEC -> Neutral Result',
      (tester) async {
    final tokenStorage = InMemoryTokenStorage();
    await tokenStorage.saveTokens(access: 'jwt-ok', refresh: 'refresh-ok');
    final cacheStore = InMemoryOfflineCacheStore();
    const config = AppConfig(apiBaseUrl: 'https://api.test.td');
    final dio = createApiDio(config: config, tokenStorage: tokenStorage);

    var questionFetchCount = 0;
    dio.httpClientAdapter = _OrientationAdapter((options) {
      if (options.path == '/api/v1/auth/me/') {
        return _json({
          'id': 'u-1',
          'email': 'moussa@example.td',
          'first_name': 'Moussa',
          'last_name': 'Ali',
          'role': 'student',
          'is_email_verified': true,
        }, 200);
      }
      if (options.path == '/api/v1/orientation/sessions/' && options.method == 'GET') {
        return _json({'results': <dynamic>[]}, 200);
      }
      if (options.path == '/api/v1/me/profile/' && options.method == 'GET') {
        return _json({
          'grade_level': 'terminale',
          'series': 'C',
          'mobility_preference': 'tchad_only',
          'strong_subjects': ['Mathématiques'],
          'completion_percentage': 60,
        }, 200);
      }
      if (options.path == '/api/v1/me/profile/' && options.method == 'PATCH') {
        return _json({
          'grade_level': 'terminale',
          'series': 'C',
          'mobility_preference': 'tchad_only',
          'strong_subjects': ['Mathématiques'],
          'completion_percentage': 75,
        }, 200);
      }
      if (options.path == '/api/v1/orientation/questions/') {
        questionFetchCount++;
        if (questionFetchCount == 1) {
          return _json({'detail': 'Serveur occupé'}, 503);
        }
        return _json([
          {
            'id': 'q-1',
            'order': 1,
            'code': 'I',
            'text': 'Résoudre des problèmes logiques ou scientifiques',
          },
          {
            'id': 'q-2',
            'order': 2,
            'code': 'R',
            'text': 'Concevoir ou réparer des équipements techniques',
          },
        ], 200);
      }
      if (options.path == '/api/v1/orientation/sessions/' && options.method == 'POST') {
        return _json({
          'id': 'sess-1',
          'school_year': '2026-2027',
          'grade_level': 'terminale',
          'series': 'C',
          'scores': {'I': 5, 'R': 4, 'A': 1, 'S': 1, 'E': 1, 'C': 1},
          'top_codes': ['I', 'R'],
          'top_profiles': [
            {
              'code': 'I',
              'label': 'Investigateur',
              'description': 'Tu aimes analyser, comprendre et résoudre.',
              'score': 5,
            },
          ],
          'recommended_programs': [
            {
              'program_id': 'p-1',
              'slug': 'genie-civil-btp',
              'title': 'Génie Civil & BTP',
              'level': 'Licence / Ingénieur',
              'match_score': 85,
              'matched_riasec': ['I', 'R'],
              'reasons': ['Profil RIASEC compatible (I, R)', 'Adaptée à ta série C'],
              'confidence_level': 'high',
              'verified_at': '2026-12-09T00:00:00Z',
              'is_stale_warning': false,
            },
          ],
          'completed_at': '2026-12-09T16:30:00Z',
        }, 201);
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

    // 1. Lancer depuis Accueil -> Onboarding
    final startFinder = find.byKey(const Key('home_start_orientation_button'));
    await tester.dragUntilVisible(
      startFinder,
      find.byType(ListView),
      const Offset(0, -300),
    );
    await tester.pumpAndSettle();
    await tester.tap(startFinder);
    await tester.pumpAndSettle();
    expect(find.text('Mon profil scolaire'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('onboarding_submit_button')));
    await tester.tap(find.byKey(const Key('onboarding_submit_button')));
    await tester.pumpAndSettle();

    // 2. Premier chargement en erreur 503 -> Réessayer
    expect(find.text('Réessayer'), findsOneWidget);
    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();

    // 3. Question 1 / 2
    expect(find.text('Question 1 / 2'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('likert_q-1_5')));
    await tester.tap(find.byKey(const Key('likert_q-1_5')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('test_next_button')));
    await tester.pumpAndSettle();

    // 4. Question 2 / 2 -> Soumettre
    expect(find.text('Question 2 / 2'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('likert_q-2_4')));
    await tester.tap(find.byKey(const Key('likert_q-2_4')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('test_submit_button')));
    await tester.pumpAndSettle();

    // 5. Écran de résultats neutre
    expect(find.text('Classement 100 % neutre'), findsOneWidget);
    expect(find.textContaining('sans garantie d’admission'), findsOneWidget);
    expect(find.textContaining('Investigateur'), findsOneWidget);
    expect(find.text('Génie Civil & BTP'), findsOneWidget);
    expect(find.text('Très compatible'), findsOneWidget);
  });

  testWidgets('Orientation screens render cleanly at 360x640 (1.3x textScaler)',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const sampleResult = OrientationSessionResult(
      id: 'sess-1',
      schoolYear: '2026-2027',
      gradeLevel: 'terminale',
      series: 'D',
      scores: {'I': 12},
      topCodes: ['I'],
      topProfiles: [
        RiasecTopProfile(
          code: 'I',
          label: 'Investigateur',
          description: 'Analyse et résolution scientifique.',
          score: 12,
        ),
      ],
      recommendedPrograms: [
        RecommendedProgram(
          programId: 'p-1',
          slug: 'genie-civil',
          title: 'Génie Civil & BTP Infrastructures',
          level: 'Licence / Ingénieur',
          matchScore: 90,
          matchedRiasec: ['I'],
          reasons: ['Profil RIASEC compatible (I)'],
          confidenceLevel: 'high',
        ),
      ],
      completedAt: '2026-12-09T16:30:00Z',
    );

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
        child: MaterialApp(
          theme: buildHorizonTheme(),
          home: const OrientationResultScreen(result: sampleResult),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    final dio = Dio(BaseOptions(baseUrl: 'https://api.test.td'));
    dio.httpClientAdapter = _OrientationAdapter(
      (_) => _json([
        {
          'id': 'q-1',
          'order': 1,
          'code': 'R',
          'text': 'Question test sur écran étroit 360x640 avec grand texte',
        },
      ], 200),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [apiDioProvider.overrideWithValue(dio)],
        child: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
          child: MaterialApp(
            theme: buildHorizonTheme(),
            home: const OrientationTestScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
