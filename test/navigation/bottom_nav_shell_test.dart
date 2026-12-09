import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tchadelan_mobile/app.dart';
import 'package:tchadelan_mobile/core/cache/offline_cache_store.dart';
import 'package:tchadelan_mobile/core/network/api_client.dart';
import 'package:tchadelan_mobile/core/network/token_storage.dart';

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

    expect(find.text('TchadElan'), findsOneWidget);
    expect(find.textContaining('100 % gratuit'), findsOneWidget);
    expect(find.byKey(const Key('nav_tab_0')), findsNothing);
  });

  testWidgets('authenticated user sees 5-tab N Djamena Horizon bottom bar and switches tabs',
      (tester) async {
    final tokenStorage = InMemoryTokenStorage();
    await tokenStorage.saveTokens(access: 'jwt-access', refresh: 'jwt-refresh');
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

    expect(find.text('TchadElan — Accueil'), findsOneWidget);
    for (final label in ['Accueil', 'Chat IA', 'Débouchés', 'Dossiers', 'Profil']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.byKey(const Key('active_nav_amber_dot')), findsOneWidget);

    await tester.tap(find.byKey(const Key('nav_tab_1')));
    await tester.pumpAndSettle();
    expect(find.text('Conseiller IA'), findsOneWidget);

    await tester.tap(find.byKey(const Key('nav_tab_2')));
    await tester.pumpAndSettle();
    expect(find.text('Débouchés & Fiches'), findsOneWidget);

    await tester.tap(find.byKey(const Key('nav_tab_3')));
    await tester.pumpAndSettle();
    expect(find.text('Mes Dossiers'), findsOneWidget);

    await tester.tap(find.byKey(const Key('nav_tab_4')));
    await tester.pumpAndSettle();
    expect(find.text('Mon Profil'), findsOneWidget);

    await tester.tap(find.text('Se déconnecter'));
    await tester.pumpAndSettle();
    expect(find.textContaining('100 % gratuit'), findsOneWidget);
  });
}
