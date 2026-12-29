import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tchadelan_mobile/core/cache/offline_cache_store.dart';
import 'package:tchadelan_mobile/core/config/app_config.dart';
import 'package:tchadelan_mobile/core/network/api_client.dart';
import 'package:tchadelan_mobile/core/network/token_storage.dart';
import 'package:tchadelan_mobile/core/theme/horizon_theme.dart';
import 'package:tchadelan_mobile/features/explore/presentation/explore_screen.dart';

typedef _Handler = ResponseBody Function(RequestOptions options);

class _ExploreAdapter implements HttpClientAdapter {
  _ExploreAdapter(this._handler);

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
      'ExploreScreen switches tabs, opens detail sheet, and falls back to EF-18 offline cache',
      (tester) async {
    final storage = InMemoryTokenStorage();
    final cache = InMemoryOfflineCacheStore();
    const config = AppConfig(apiBaseUrl: 'https://api.test.td');
    final dio = createApiDio(config: config, tokenStorage: storage);

    var offline = false;
    dio.httpClientAdapter = _ExploreAdapter((options) {
      if (offline) {
        return _json({'detail': 'Hors connexion'}, 503);
      }
      if (options.path == '/api/v1/public/programs/') {
        return _json({
          'results': [
            {
              'id': 'p-1',
              'slug': 'genie-civil-btp',
              'title': 'Génie Civil & BTP',
              'level': 'Licence / Ingénieur',
              'summary': 'Infrastructures, routes et bâtiment au Tchad.',
              'compatible_series': ['C', 'D'],
              'indicative_cost_min_fcfa': 150000,
              'verified_at': '2026-12-09T00:00:00Z',
            }
          ]
        }, 200);
      }
      if (options.path == '/api/v1/public/programs/genie-civil-btp/') {
        return _json({
          'id': 'p-1',
          'slug': 'genie-civil-btp',
          'title': 'Génie Civil & BTP',
          'level': 'Licence / Ingénieur',
          'summary': 'Infrastructures, routes et bâtiment au Tchad.',
          'indicative_cost_min_fcfa': 150000,
          'confidence_level': 'medium',
          'admission_requirements': 'Bac C ou D requis.',
          'outlets_by_zone': {'tchad': 'Conducteur de travaux, Ingénieur BTP'},
          'sources': ['Référentiel TchadElan MESRI 2026'],
          'verified_at': '2026-12-09T00:00:00Z',
        }, 200);
      }
      if (options.path == '/api/v1/public/careers/') {
        return _json({
          'results': [
            {
              'id': 'c-1',
              'slug': 'dev-mobile',
              'title': 'Développeur Logiciel & Mobile',
              'description': 'Conception d’applications adaptées aux réalités locales.',
            }
          ]
        }, 200);
      }
      if (options.path == '/api/v1/public/schools/') {
        return _json({
          'results': [
            {
              'id': 's-1',
              'slug': 'universite-ndjamena',
              'name': "Université de N'Djamena",
              'country': 'Tchad',
              'city': "N'Djamena",
              'zone': 'tchad',
              'is_partner': false,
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
          offlineCacheProvider.overrideWithValue(cache),
          apiDioProvider.overrideWithValue(dio),
        ],
        child: MaterialApp(theme: buildHorizonTheme(), home: const ExploreScreen()),
      ),
    );
    await tester.pump();
    await tester.pumpAndSettle();

    // 1. Filières chargées (coût formaté + fiabilité) & ouverture détail -> mise en cache EF-18
    expect(find.text('Génie Civil & BTP'), findsOneWidget);
    expect(find.textContaining('Dès 150 000 FCFA/an'), findsOneWidget);
    expect(find.textContaining('Fiabilité moyenne'), findsOneWidget);
    await tester.tap(find.text('Génie Civil & BTP'));
    await tester.pumpAndSettle();
    expect(find.text('Vérifiée le 9 décembre 2026 · Fiabilité moyenne'), findsOneWidget);
    expect(find.text('Tchad'), findsAtLeastNWidgets(2));
    expect(find.textContaining('Conducteur de travaux'), findsOneWidget);
    expect(find.text('SOURCES & FIABILITÉ'), findsOneWidget);
    expect(find.textContaining('Référentiel TchadElan MESRI 2026'), findsOneWidget);

    Navigator.of(tester.element(find.text('CONDITIONS D’ACCÈS'))).pop();
    await tester.pumpAndSettle();

    // 2. Onglets Métiers & Écoles neutres
    await tester.tap(find.byKey(const Key('explore_tab_careers')));
    await tester.pumpAndSettle();
    expect(find.text('Développeur Logiciel & Mobile'), findsOneWidget);

    await tester.tap(find.byKey(const Key('explore_tab_schools')));
    await tester.pumpAndSettle();
    expect(find.text("Université de N'Djamena"), findsOneWidget);
    expect(find.textContaining('Non partenaire'), findsOneWidget);
    expect(find.textContaining('Annuaire neutre'), findsOneWidget);

    // 3. Coupure réseau -> retour sur Filières depuis cache local EF-18
    offline = true;
    await tester.tap(find.byKey(const Key('explore_tab_programs')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Mode hors-ligne'), findsOneWidget);
    expect(find.text('Génie Civil & BTP'), findsOneWidget);
  });

  testWidgets('ExploreScreen has zero overflow at 360x640 (1.3x textScaler)',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final cache = InMemoryOfflineCacheStore();
    const config = AppConfig(apiBaseUrl: 'https://api.test.td');
    final dio = createApiDio(config: config, tokenStorage: InMemoryTokenStorage());
    dio.httpClientAdapter = _ExploreAdapter(
      (_) => _json({
        'results': [
          {
            'id': 'p-1',
            'slug': 'genie-civil',
            'title': 'Génie Civil & Infrastructures',
            'level': 'Licence / Ingénieur',
            'summary': 'Formation technique adaptée aux projets du Tchad.',
            'compatible_series': ['C', 'D'],
            'indicative_cost_min_fcfa': 150000,
          }
        ]
      }, 200),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appConfigProvider.overrideWithValue(config),
          offlineCacheProvider.overrideWithValue(cache),
          apiDioProvider.overrideWithValue(dio),
        ],
        child: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
          child: MaterialApp(theme: buildHorizonTheme(), home: const ExploreScreen()),
        ),
      ),
    );
    await tester.pump();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
