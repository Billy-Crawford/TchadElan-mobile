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
import 'package:tchadelan_mobile/features/dossiers/presentation/dossiers_screen.dart';

typedef _Handler = ResponseBody Function(RequestOptions options);

class _DossiersAdapter implements HttpClientAdapter {
  _DossiersAdapter(this._handler);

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
      'DossiersScreen handles minor parental consent EF-16 contact creation & EF-17 guides',
      (tester) async {
    final storage = InMemoryTokenStorage();
    await storage.saveTokens(access: 'jwt-ok', refresh: 'refresh-ok');
    final cache = InMemoryOfflineCacheStore();
    const config = AppConfig(apiBaseUrl: 'https://api.test.td');
    final dio = createApiDio(config: config, tokenStorage: storage);

    final contacts = <Map<String, dynamic>>[];
    dio.httpClientAdapter = _DossiersAdapter((options) {
      if (options.path == '/api/v1/contacts/' && options.method == 'GET') {
        return _json({'results': contacts}, 200);
      }
      if (options.path == '/api/v1/public/schools/') {
        return _json({
          'results': [
            {
              'id': 'sch-1',
              'slug': 'univ-ndjamena',
              'name': "Université de N'Djamena",
              'country': 'Tchad',
              'city': "N'Djamena",
              'zone': 'tchad',
            }
          ]
        }, 200);
      }
      if (options.path == '/api/v1/me/profile/') {
        return _json({
          'birth_date': '2010-05-15',
          'is_minor': true,
          'completion_percentage': 60,
        }, 200);
      }
      if (options.path == '/api/v1/contacts/' && options.method == 'POST') {
        final created = {
          'id': 'c-1',
          'school': 'sch-1',
          'school_name': "Université de N'Djamena",
          'status': 'awaiting_parental_consent',
          'parental_consent': {
            'id': 'pc-1',
            'parent_name': 'Ibrahim Ali',
            'parent_email': 'ibrahim@example.td',
            'status': 'pending',
          },
          'is_double_confirmed_enrolled': false,
        };
        contacts.add(created);
        return _json(created, 201);
      }
      if (options.path == '/api/v1/guides/') {
        return _json({
          'results': [
            {
              'id': 'g-1',
              'slug': 'dossier-bac',
              'title': 'Constituer son dossier post-Bac',
              'category': 'Candidature',
              'summary': 'Relevés de notes, attestation et copie légalisée.',
              'content_markdown': 'Prépare ton relevé du Bac et ta carte scolaire.',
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
        child: MaterialApp(theme: buildHorizonTheme(), home: const DossiersScreen()),
      ),
    );
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('Aucune demande envoyée pour l’instant'), findsOneWidget);

    await tester.tap(find.byKey(const Key('dossiers_new_request_button')));
    await tester.pumpAndSettle();

    expect(find.textContaining('Protection des mineurs (EF-16)'), findsOneWidget);
    expect(find.text('Données transmises à l’établissement'), findsOneWidget);

    // Sans établissement sélectionné -> message clair
    await tester.ensureVisible(find.byKey(const Key('contact_submit_button')));
    await tester.tap(find.byKey(const Key('contact_submit_button')));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Choisis un établissement'),
      findsOneWidget,
    );

    // Sélection explicite d'une école (neutre)
    await tester.ensureVisible(find.byKey(const Key('contact_school_dropdown')));
    await tester.tap(find.byKey(const Key('contact_school_dropdown')));
    await tester.pumpAndSettle();
    await tester.tap(find.text("Université de N'Djamena · Non partenaire").last);
    await tester.pumpAndSettle();
    expect(find.textContaining('Établissement non partenaire'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('contact_parent_name_field')),
      'Ibrahim Ali',
    );
    await tester.enterText(
      find.byKey(const Key('contact_parent_email_field')),
      'ibrahim@example.td',
    );
    await tester.ensureVisible(find.byKey(const Key('contact_student_consent_checkbox')));
    await tester.tap(find.byKey(const Key('contact_student_consent_checkbox')));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('contact_submit_button')));
    await tester.tap(find.byKey(const Key('contact_submit_button')));
    await tester.pumpAndSettle();

    expect(find.text("Université de N'Djamena"), findsOneWidget);
    expect(find.text('Accord parental requis'), findsOneWidget);

    // Onglet Guides EF-17
    await tester.tap(find.byKey(const Key('dossiers_tab_guides')));
    await tester.pumpAndSettle();
    expect(find.text('Constituer son dossier post-Bac'), findsOneWidget);

    await tester.tap(find.text('Constituer son dossier post-Bac'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Prépare ton relevé du Bac'), findsOneWidget);
  });

  testWidgets('DossiersScreen prompts for missing birth_date inline, saves PATCH, then creates contact',
      (tester) async {
    final storage = InMemoryTokenStorage();
    await storage.saveTokens(access: 'jwt-ok', refresh: 'refresh-ok');
    final cache = InMemoryOfflineCacheStore();
    const config = AppConfig(apiBaseUrl: 'https://api.test.td');
    final dio = createApiDio(config: config, tokenStorage: storage);

    String? patchedBirthDate;
    var postCalled = false;
    dio.httpClientAdapter = _DossiersAdapter((options) {
      if (options.path == '/api/v1/contacts/' && options.method == 'GET') {
        return _json({'results': <dynamic>[]}, 200);
      }
      if (options.path == '/api/v1/public/schools/') {
        return _json({
          'results': [
            {
              'id': 'sch-1',
              'slug': 'enastic-ndjamena',
              'name': 'ENASTIC',
              'country': 'Tchad',
              'city': "N'Djamena",
              'zone': 'tchad',
            }
          ]
        }, 200);
      }
      if (options.path == '/api/v1/me/profile/' && options.method == 'GET') {
        return _json({'birth_date': null, 'is_minor': null, 'completion_percentage': 40}, 200);
      }
      if (options.path == '/api/v1/me/profile/' && options.method == 'PATCH') {
        final data = options.data as Map<String, dynamic>;
        patchedBirthDate = data['birth_date']?.toString();
        return _json({
          'birth_date': patchedBirthDate,
          'is_minor': true,
          'completion_percentage': 55,
        }, 200);
      }
      if (options.path == '/api/v1/contacts/' && options.method == 'POST') {
        postCalled = true;
        return _json({
          'id': 'c-2',
          'school': 'sch-1',
          'school_name': 'ENASTIC',
          'status': 'awaiting_parental_consent',
          'is_double_confirmed_enrolled': false,
        }, 201);
      }
      return _json({'results': <dynamic>[]}, 200);
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appConfigProvider.overrideWithValue(config),
          tokenStorageProvider.overrideWithValue(storage),
          offlineCacheProvider.overrideWithValue(cache),
          apiDioProvider.overrideWithValue(dio),
        ],
        child: MaterialApp(theme: buildHorizonTheme(), home: const DossiersScreen()),
      ),
    );
    await tester.pump();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('dossiers_new_request_button')));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('contact_school_dropdown')));
    await tester.tap(find.byKey(const Key('contact_school_dropdown')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ENASTIC · Non partenaire').last);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('contact_birth_date_field')), findsOneWidget);
    await tester.tap(find.byKey(const Key('contact_birth_date_field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Valider'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('contact_parent_name_field')),
      'Hassan Moussa',
    );
    await tester.enterText(
      find.byKey(const Key('contact_parent_email_field')),
      'hassan@example.td',
    );
    await tester.ensureVisible(find.byKey(const Key('contact_student_consent_checkbox')));
    await tester.tap(find.byKey(const Key('contact_student_consent_checkbox')));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('contact_submit_button')));
    await tester.tap(find.byKey(const Key('contact_submit_button')));
    await tester.pumpAndSettle();

    expect(patchedBirthDate, isNotNull);
    expect(postCalled, isTrue);
  });

  testWidgets('DossiersScreen has zero overflow at 360x640 (1.3x textScaler)',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final cache = InMemoryOfflineCacheStore();
    const config = AppConfig(apiBaseUrl: 'https://api.test.td');
    final dio = createApiDio(config: config, tokenStorage: InMemoryTokenStorage());
    dio.httpClientAdapter = _DossiersAdapter((_) => _json({'results': <dynamic>[]}, 200));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appConfigProvider.overrideWithValue(config),
          offlineCacheProvider.overrideWithValue(cache),
          apiDioProvider.overrideWithValue(dio),
        ],
        child: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
          child: MaterialApp(theme: buildHorizonTheme(), home: const DossiersScreen()),
        ),
      ),
    );
    await tester.pump();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
