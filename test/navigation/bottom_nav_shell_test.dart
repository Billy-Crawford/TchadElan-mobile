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

class _ShellMockAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    Object body;
    var status = 200;
    if (options.path == '/api/v1/auth/me/') {
      body = {
        'id': 'u-1',
        'email': 'moussa@example.td',
        'first_name': 'Moussa',
        'last_name': 'Ali',
        'role': 'student',
        'is_email_verified': true,
      };
    } else if (options.path == '/api/v1/me/profile/') {
      body = {
        'grade_level': 'terminale',
        'series': 'D',
        'mobility_preference': 'tchad_only',
        'completion_percentage': 50,
      };
    } else if (options.path == '/api/v1/orientation/sessions/') {
      body = {'results': <dynamic>[]};
    } else if (options.path == '/api/v1/chat/conversations/' && options.method == 'GET') {
      body = [
        {
          'id': 'conv-1',
          'title': '',
          'created_at': '2026-12-09T12:00:00Z',
          'updated_at': '2026-12-09T12:00:00Z',
        }
      ];
    } else if (options.path == '/api/v1/chat/conversations/conv-1/messages/') {
      body = <dynamic>[];
    } else if (options.path == '/api/v1/me/profile/snapshots/') {
      body = {'results': <dynamic>[]};
    } else if (options.path == '/api/v1/public/programs/') {
      body = {'results': <dynamic>[]};
    } else if (options.path == '/api/v1/contacts/') {
      body = {'results': <dynamic>[]};
    } else if (options.path == '/api/v1/guides/') {
      body = {'results': <dynamic>[]};
    } else if (options.path == '/api/v1/auth/logout/') {
      body = {'detail': 'ok'};
    } else {
      body = {'detail': 'not_found'};
      status = 404;
    }

    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  testWidgets('unauthenticated user is redirected to AuthLandingScreen', (tester) async {
    final tokenStorage = InMemoryTokenStorage();
    final cacheStore = InMemoryOfflineCacheStore();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          tokenStorageProvider.overrideWithValue(tokenStorage),
          offlineCacheProvider.overrideWithValue(cacheStore),
        ],
        child: const TchadElanApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('TchadElan'), findsOneWidget);
    expect(find.textContaining('100 % gratuit'), findsOneWidget);
    expect(find.byKey(const Key('nav_tab_0')), findsNothing);
  });

  testWidgets(
      'authenticated user uses Atelier dock (Menu sheet + direct AI pill), switches theme, and signs out',
      (tester) async {
    final tokenStorage = InMemoryTokenStorage();
    await tokenStorage.saveTokens(access: 'jwt-access', refresh: 'jwt-refresh');
    final cacheStore = InMemoryOfflineCacheStore();
    const config = AppConfig(apiBaseUrl: 'https://api.test.td');
    final dio = createApiDio(config: config, tokenStorage: tokenStorage);
    dio.httpClientAdapter = _ShellMockAdapter();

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

    expect(find.textContaining('TchadElan'), findsOneWidget);
    expect(find.byKey(const Key('atelier_menu_button')), findsOneWidget);
    expect(find.byKey(const Key('atelier_chat_toggle_button')), findsOneWidget);
    final initialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(initialApp.themeMode, ThemeMode.light);

    // Accès direct au Conseiller IA depuis la pilule Atelier
    await tester.tap(find.byKey(const Key('atelier_chat_toggle_button')));
    await tester.pumpAndSettle();
    expect(find.text('Conseiller IA'), findsOneWidget);
    expect(find.text('Retour au carnet'), findsOneWidget);

    // Ouvrir le Menu Atelier -> Débouchés
    await tester.tap(find.byKey(const Key('atelier_menu_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('nav_tab_2')));
    await tester.pumpAndSettle();
    expect(find.text('Débouchés & Fiches'), findsOneWidget);

    // Ouvrir le Menu Atelier -> Dossiers
    await tester.tap(find.byKey(const Key('atelier_menu_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('nav_tab_3')));
    await tester.pumpAndSettle();
    expect(find.text('Mes Dossiers'), findsOneWidget);

    // Ouvrir le Menu Atelier -> Profil
    await tester.tap(find.byKey(const Key('atelier_menu_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('nav_tab_4')));
    await tester.pumpAndSettle();
    expect(find.text('Mon Profil'), findsOneWidget);

    // Basculer le thème en mode Sombre depuis le Profil
    await tester.tap(find.byKey(const Key('theme_mode_dark')));
    await tester.pumpAndSettle();
    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.themeMode, ThemeMode.dark);

    // Déconnexion
    await tester.dragUntilVisible(
      find.byKey(const Key('profile_sign_out_button')),
      find.byType(ListView).last,
      const Offset(0, -300),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('profile_sign_out_button')));
    await tester.pumpAndSettle();
    expect(find.textContaining('100 % gratuit'), findsOneWidget);
  });
}
