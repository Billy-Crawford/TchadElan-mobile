import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tchadelan_mobile/core/config/app_config.dart';
import 'package:tchadelan_mobile/core/network/api_client.dart';
import 'package:tchadelan_mobile/core/network/api_exception.dart';
import 'package:tchadelan_mobile/core/network/token_storage.dart';

typedef _Responder = ResponseBody Function(RequestOptions options);

class _FakeHttpAdapter implements HttpClientAdapter {
  _FakeHttpAdapter(this._responder);

  final _Responder _responder;
  final List<RequestOptions> requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return _responder(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _jsonResponse(Map<String, dynamic> body, int statusCode) {
  return ResponseBody.fromString(
    jsonEncode(body),
    statusCode,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

void main() {
  test('attaches Bearer token and refreshes transparently on 401', () async {
    final storage = InMemoryTokenStorage();
    await storage.saveTokens(access: 'expired-access', refresh: 'valid-refresh');

    const config = AppConfig(apiBaseUrl: 'https://api.test.td');
    final refreshDio = Dio(BaseOptions(baseUrl: config.apiBaseUrl));
    final refreshAdapter = _FakeHttpAdapter((options) {
      expect(options.path, '/api/v1/auth/token/refresh/');
      return _jsonResponse(
        {'access': 'fresh-access', 'refresh': 'rotated-refresh'},
        200,
      );
    });
    refreshDio.httpClientAdapter = refreshAdapter;

    var expiredCalled = false;
    final dio = createApiDio(
      config: config,
      tokenStorage: storage,
      refreshDio: refreshDio,
      onSessionExpired: () => expiredCalled = true,
    );

    var protectedCalls = 0;
    final mainAdapter = _FakeHttpAdapter((options) {
      protectedCalls++;
      if (protectedCalls == 1) {
        expect(options.headers['Authorization'], 'Bearer expired-access');
        return _jsonResponse({'detail': 'Token expired', 'code': 'token_not_valid'}, 401);
      }
      expect(options.headers['Authorization'], 'Bearer fresh-access');
      return _jsonResponse({'id': 'student-1'}, 200);
    });
    dio.httpClientAdapter = mainAdapter;

    final resp = await dio.get<Map<String, dynamic>>('/api/v1/me/profile/');
    expect(resp.statusCode, 200);
    expect(resp.data?['id'], 'student-1');
    expect(protectedCalls, 2);
    expect(refreshAdapter.requests.length, 1);
    expect(await storage.readAccessToken(), 'fresh-access');
    expect(await storage.readRefreshToken(), 'rotated-refresh');
    expect(expiredCalled, isFalse);
  });

  test('clears tokens and triggers onSessionExpired when refresh fails', () async {
    final storage = InMemoryTokenStorage();
    await storage.saveTokens(access: 'expired-access', refresh: 'bad-refresh');

    const config = AppConfig(apiBaseUrl: 'https://api.test.td');
    final refreshDio = Dio(BaseOptions(baseUrl: config.apiBaseUrl));
    refreshDio.httpClientAdapter = _FakeHttpAdapter(
      (_) => _jsonResponse({'detail': 'Invalid refresh', 'code': 'token_not_valid'}, 401),
    );

    var expiredCalled = false;
    final dio = createApiDio(
      config: config,
      tokenStorage: storage,
      refreshDio: refreshDio,
      onSessionExpired: () => expiredCalled = true,
    );
    dio.httpClientAdapter = _FakeHttpAdapter(
      (_) => _jsonResponse({'detail': 'Unauthorized'}, 401),
    );

    await expectLater(
      () => dio.get<dynamic>('/api/v1/me/profile/'),
      throwsA(isA<DioException>()),
    );
    expect(expiredCalled, isTrue);
    expect(await storage.readAccessToken(), isNull);
    expect(await storage.readRefreshToken(), isNull);
  });

  test('ApiException.fromDio extracts DRF code and detail message', () {
    final req = RequestOptions(path: '/api/v1/chat/conversations/1/ask/');
    final dioErr = DioException(
      requestOptions: req,
      type: DioExceptionType.badResponse,
      response: Response<dynamic>(
        requestOptions: req,
        statusCode: 429,
        data: <String, dynamic>{
          'detail': 'Tu as atteint la limite quotidienne de 20 questions.',
          'code': 'daily_chat_quota_exceeded',
        },
      ),
    );

    final parsed = ApiException.fromDio(dioErr);
    expect(parsed.statusCode, 429);
    expect(parsed.code, 'daily_chat_quota_exceeded');
    expect(parsed.message, contains('limite quotidienne'));
  });

  test('token refresh preserves persist: false when user chose not to stay signed in',
      () async {
    final storage = InMemoryTokenStorage();
    await storage.saveTokens(
      access: 'ephemeral-access',
      refresh: 'ephemeral-refresh',
      persist: false,
    );

    const config = AppConfig(apiBaseUrl: 'https://api.test.td');
    final refreshDio = Dio(BaseOptions(baseUrl: config.apiBaseUrl));
    refreshDio.httpClientAdapter = _FakeHttpAdapter(
      (_) => _jsonResponse({'access': 'new-ephemeral', 'refresh': 'new-ref'}, 200),
    );

    final dio = createApiDio(
      config: config,
      tokenStorage: storage,
      refreshDio: refreshDio,
    );

    var calls = 0;
    dio.httpClientAdapter = _FakeHttpAdapter((_) {
      calls++;
      if (calls == 1) {
        return _jsonResponse({'detail': 'expired'}, 401);
      }
      return _jsonResponse({'ok': true}, 200);
    });

    await dio.get<dynamic>('/api/v1/me/profile/');
    expect(storage.persistMode, isFalse);
    expect(storage.lastPersistedArg, isNull);
    expect(await storage.readAccessToken(), 'new-ephemeral');
  });
}
