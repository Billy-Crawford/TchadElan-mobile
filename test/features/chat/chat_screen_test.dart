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
import 'package:tchadelan_mobile/features/chat/presentation/chat_screen.dart';

typedef _Handler = ResponseBody Function(RequestOptions options);

class _ChatMockAdapter implements HttpClientAdapter {
  _ChatMockAdapter(this._handler);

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

ResponseBody _sse(List<String> chunks) {
  final byteStream = Stream<Uint8List>.fromIterable(
    chunks.map((c) => Uint8List.fromList(utf8.encode(c))),
  );
  return ResponseBody(
    byteStream,
    200,
    headers: const {
      Headers.contentTypeHeader: ['text/event-stream'],
    },
  );
}

void main() {
  testWidgets(
      'ChatScreen streams SSE answer with clickable RAG citations, handles EF-23 refusal & 429',
      (tester) async {
    final storage = InMemoryTokenStorage();
    await storage.saveTokens(access: 'jwt-ok', refresh: 'refresh-ok');
    const config = AppConfig(apiBaseUrl: 'https://api.test.td');
    final dio = createApiDio(config: config, tokenStorage: storage);

    var askCount = 0;
    dio.httpClientAdapter = _ChatMockAdapter((options) {
      if (options.path == '/api/v1/chat/conversations/' && options.method == 'GET') {
        return _json(<dynamic>[], 200);
      }
      if (options.path == '/api/v1/chat/conversations/' && options.method == 'POST') {
        return _json({
          'id': 'conv-1',
          'title': '',
          'created_at': '2026-12-09T12:00:00Z',
          'updated_at': '2026-12-09T12:00:00Z',
        }, 201);
      }
      if (options.path == '/api/v1/chat/conversations/conv-1/messages/') {
        return _json(<dynamic>[], 200);
      }
      if (options.path == '/api/v1/chat/conversations/conv-1/ask-stream/') {
        askCount++;
        if (askCount == 1) {
          return _sse([
            'event: delta\ndata: {"text": "Débouchés : Ingénieur "}\n\n',
            'event: delta\ndata: {"text": "BTP au Tchad."}\n\n',
            'event: citations\ndata: {"citations": [{"entity_type": "program", "entity_slug": "genie-civil-btp", "title": "Génie Civil & BTP", "source_label": "MESRI Tchad 2026", "zone": "tchad", "confidence_level": "high", "verified_at": "2026-12-09", "similarity": 0.78}]}\n\n',
            'event: done\ndata: {"message_id": "msg-1", "is_refusal": false, "flagged_distress": false, "remaining_daily_quota": 19}\n\n',
          ]);
        }
        if (askCount == 2) {
          return _sse([
            'event: delta\ndata: {"text": "Je préfère ne rien inventer : transmise en EF-23."}\n\n',
            'event: done\ndata: {"message_id": "msg-2", "is_refusal": true, "flagged_distress": false, "remaining_daily_quota": 18}\n\n',
          ]);
        }
        return _json(
          {
            'detail': 'Tu as atteint la limite quotidienne de 20 questions.',
            'code': 'daily_chat_quota_exceeded',
          },
          429,
        );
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
        child: MaterialApp(theme: buildHorizonTheme(), home: const ChatScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Salam ! Comment puis-je t’aider ?'), findsOneWidget);
    expect(find.text('Sources vérifiées · Échanges anonymes'), findsOneWidget);
    expect(find.textContaining('0 PII'), findsNothing);

    // 1. Question -> stream SSE + citation cliquable
    await tester.enterText(
      find.byKey(const Key('chat_input_field')),
      'Quels débouchés en Génie Civil ?',
    );
    await tester.tap(find.byKey(const Key('chat_send_button')));
    await tester.pumpAndSettle();

    expect(find.textContaining('Ingénieur BTP au Tchad.'), findsOneWidget);
    expect(find.text('19/20'), findsOneWidget);

    await tester.tap(find.byKey(const Key('chat_citations_button_msg-1')));
    await tester.pumpAndSettle();
    expect(find.text('Sources vérifiées'), findsOneWidget);
    expect(find.textContaining('9 décembre 2026'), findsOneWidget);
    expect(find.text('Tchad'), findsOneWidget);

    // Fermer la feuille de citations
    Navigator.of(tester.element(find.text('Sources vérifiées'))).pop();
    await tester.pumpAndSettle();

    // 2. Question hors base -> EF-23
    await tester.enterText(
      find.byKey(const Key('chat_input_field')),
      'Prix billet avion ?',
    );
    await tester.tap(find.byKey(const Key('chat_send_button')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Transmis à l’équipe EF-23'), findsOneWidget);

    // 3. Plafond 429 -> message d'erreur clair
    await tester.enterText(find.byKey(const Key('chat_input_field')), 'Encore ?');
    await tester.tap(find.byKey(const Key('chat_send_button')));
    await tester.pumpAndSettle();
    expect(find.textContaining('limite quotidienne'), findsOneWidget);
  });

  testWidgets('ChatScreen renders cleanly at 360x640 (1.3x textScaler)', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final storage = InMemoryTokenStorage();
    await storage.saveTokens(access: 'jwt-ok', refresh: 'refresh-ok');
    const config = AppConfig(apiBaseUrl: 'https://api.test.td');
    final dio = createApiDio(config: config, tokenStorage: storage);

    dio.httpClientAdapter = _ChatMockAdapter((options) {
      if (options.path == '/api/v1/chat/conversations/' && options.method == 'GET') {
        return _json([
          {
            'id': 'conv-1',
            'title': '',
            'created_at': '2026-12-09T12:00:00Z',
            'updated_at': '2026-12-09T12:00:00Z',
          }
        ], 200);
      }
      return _json(<dynamic>[], 200);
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
          child: MaterialApp(theme: buildHorizonTheme(), home: const ChatScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('ChatScreen falls back to /ask/ when stream returns empty and shows retry on failure',
      (tester) async {
    final storage = InMemoryTokenStorage();
    await storage.saveTokens(access: 'jwt-ok', refresh: 'refresh-ok');
    const config = AppConfig(apiBaseUrl: 'https://api.test.td');
    final dio = createApiDio(config: config, tokenStorage: storage);

    var failSync = false;
    dio.httpClientAdapter = _ChatMockAdapter((options) {
      if (options.path == '/api/v1/chat/conversations/' && options.method == 'GET') {
        return _json([
          {
            'id': 'conv-1',
            'title': '',
            'created_at': '2026-12-09T12:00:00Z',
            'updated_at': '2026-12-09T12:00:00Z',
          }
        ], 200);
      }
      if (options.path == '/api/v1/chat/conversations/conv-1/messages/') {
        return _json(<dynamic>[], 200);
      }
      if (options.path == '/api/v1/chat/conversations/conv-1/ask-stream/') {
        return _sse(const <String>[]);
      }
      if (options.path == '/api/v1/chat/conversations/conv-1/ask/') {
        if (failSync) {
          return _json({'detail': 'Service indisponible', 'code': 'ai_provider_error'}, 502);
        }
        return _json({
          'message': {
            'id': 'msg-sync',
            'role': 'assistant',
            'content': 'Réponse récupérée via repli synchrone.',
            'citations': <dynamic>[],
            'is_refusal': false,
            'flagged_distress': false,
          },
          'remaining_daily_quota': 17,
        }, 200);
      }
      return _json(<dynamic>[], 404);
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appConfigProvider.overrideWithValue(config),
          tokenStorageProvider.overrideWithValue(storage),
          apiDioProvider.overrideWithValue(dio),
        ],
        child: MaterialApp(theme: buildHorizonTheme(), home: const ChatScreen()),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Flux vide -> repli transparent vers /ask/
    await tester.enterText(find.byKey(const Key('chat_input_field')), 'Bonjour ?');
    await tester.tap(find.byKey(const Key('chat_send_button')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Réponse récupérée via repli synchrone.'), findsOneWidget);

    // 2. Échec complet -> bannière erreur + bouton Réessayer fonctionnel
    failSync = true;
    await tester.enterText(find.byKey(const Key('chat_input_field')), 'Filières Bac D ?');
    await tester.tap(find.byKey(const Key('chat_send_button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('chat_retry_send_button')), findsOneWidget);

    failSync = false;
    await tester.tap(find.byKey(const Key('chat_retry_send_button')));
    await tester.pumpAndSettle();
    expect(find.text('Filières Bac D ?'), findsOneWidget);
    expect(find.textContaining('Réponse récupérée via repli synchrone.'), findsNWidgets(2));
  });
}
