import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/logging/app_logger.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../domain/chat_models.dart';

class ChatRepository {
  ChatRepository(
    this._dio, {
    AppLogger logger = const AppLogger(name: 'tchadelan.chat'),
  }) : _logger = logger;

  final Dio _dio;
  final AppLogger _logger;

  List<dynamic> _extractList(dynamic data) {
    if (data is List) return data;
    if (data is Map<String, dynamic> && data['results'] is List) {
      return data['results'] as List<dynamic>;
    }
    return const <dynamic>[];
  }

  Future<List<ChatConversationModel>> listConversations() async {
    try {
      final resp = await _dio.get<dynamic>('/api/v1/chat/conversations/');
      return _extractList(resp.data)
          .whereType<Map<String, dynamic>>()
          .map(ChatConversationModel.fromJson)
          .toList(growable: false);
    } on DioException catch (e) {
      _logger.warning('chat_conversations_failed', {'status': e.response?.statusCode});
      throw ApiException.fromDio(e);
    }
  }

  Future<ChatConversationModel> createConversation({String title = ''}) async {
    try {
      final resp = await _dio.post<Map<String, dynamic>>(
        '/api/v1/chat/conversations/',
        data: title.trim().isEmpty ? <String, dynamic>{} : {'title': title.trim()},
      );
      _logger.info('chat_conversation_created');
      return ChatConversationModel.fromJson(resp.data ?? const <String, dynamic>{});
    } on DioException catch (e) {
      _logger.warning('chat_create_failed', {'status': e.response?.statusCode});
      throw ApiException.fromDio(e);
    }
  }

  Future<List<ChatMessageModel>> fetchMessages(String conversationId) async {
    try {
      final resp = await _dio.get<dynamic>(
        '/api/v1/chat/conversations/$conversationId/messages/',
      );
      return _extractList(resp.data)
          .whereType<Map<String, dynamic>>()
          .map(ChatMessageModel.fromJson)
          .toList(growable: false);
    } on DioException catch (e) {
      _logger.warning('chat_messages_failed', {'status': e.response?.statusCode});
      throw ApiException.fromDio(e);
    }
  }

  Future<({ChatMessageModel message, int remainingQuota})> askSync({
    required String conversationId,
    required String question,
  }) async {
    try {
      final resp = await _dio.post<Map<String, dynamic>>(
        '/api/v1/chat/conversations/$conversationId/ask/',
        data: {'question': question.trim()},
      );
      final data = resp.data ?? const <String, dynamic>{};
      final msgJson = data['message'] is Map<String, dynamic>
          ? data['message'] as Map<String, dynamic>
          : const <String, dynamic>{};
      final quota = (data['remaining_daily_quota'] as num?)?.toInt() ?? 0;
      return (
        message: ChatMessageModel.fromJson(msgJson),
        remainingQuota: quota,
      );
    } on DioException catch (e) {
      _logger.warning('chat_ask_sync_failed', {'status': e.response?.statusCode});
      throw ApiException.fromDio(e);
    }
  }

  /// Diffuse la réponse IA en temps réel via Server-Sent Events (`/ask-stream/`).
  Stream<ChatStreamEvent> askStream({
    required String conversationId,
    required String question,
  }) async* {
    late final Response<ResponseBody> response;
    try {
      response = await _dio.post<ResponseBody>(
        '/api/v1/chat/conversations/$conversationId/ask-stream/',
        data: {'question': question.trim()},
        options: Options(
          responseType: ResponseType.stream,
          headers: const {'Accept': 'text/event-stream, application/json'},
        ),
      );
    } on DioException catch (e) {
      _logger.warning('chat_ask_stream_failed', {'status': e.response?.statusCode});
      throw await _toApiExceptionFromStream(e);
    }

    final body = response.data;
    if (body == null) {
      throw const ApiException(
        code: 'empty_stream',
        message: 'Réponse vide du conseiller IA.',
      );
    }

    yield* parseSseByteStream(body.stream);
  }

  Future<ApiException> _toApiExceptionFromStream(DioException e) async {
    final resp = e.response;
    final data = resp?.data;
    if (resp != null && data is ResponseBody) {
      try {
        final rawText = await utf8.decoder.bind(data.stream).join();
        final decoded = jsonDecode(rawText);
        if (decoded is Map<String, dynamic>) {
          return ApiException.fromDio(
            DioException(
              requestOptions: e.requestOptions,
              type: e.type,
              error: e.error,
              response: Response<dynamic>(
                requestOptions: e.requestOptions,
                statusCode: resp.statusCode,
                headers: resp.headers,
                data: decoded,
              ),
            ),
          );
        }
      } catch (_) {
        // Garde le fallback ApiException.fromDio ci-dessous.
      }
    }
    return ApiException.fromDio(e);
  }

  Stream<ChatStreamEvent> parseSseByteStream(Stream<List<int>> byteStream) async* {
    var buffer = '';

    await for (final chunk in utf8.decoder.bind(byteStream)) {
      buffer += chunk.replaceAll('\r\n', '\n');
      while (true) {
        final sepIdx = buffer.indexOf('\n\n');
        if (sepIdx == -1) break;
        final rawBlock = buffer.substring(0, sepIdx);
        buffer = buffer.substring(sepIdx + 2);
        final parsed = _parseSseBlock(rawBlock);
        if (parsed != null) {
          yield parsed;
        }
      }
    }

    if (buffer.trim().isNotEmpty) {
      final parsed = _parseSseBlock(buffer);
      if (parsed != null) {
        yield parsed;
      }
    }
  }

  ChatStreamEvent? _parseSseBlock(String block) {
    var eventName = 'delta';
    final dataLines = <String>[];

    for (final line in block.split('\n')) {
      if (line.startsWith('event:')) {
        eventName = line.substring(6).trim();
      } else if (line.startsWith('data:')) {
        dataLines.add(line.substring(5).trim());
      }
    }

    if (dataLines.isEmpty) return null;
    final rawJson = dataLines.join('\n');
    Map<String, dynamic> payload;
    try {
      final decoded = jsonDecode(rawJson);
      payload = decoded is Map<String, dynamic>
          ? decoded
          : <String, dynamic>{'text': decoded.toString()};
    } catch (_) {
      payload = <String, dynamic>{'text': rawJson};
    }

    final type = switch (eventName) {
      'citations' => ChatStreamEventType.citations,
      'done' => ChatStreamEventType.done,
      'error' => ChatStreamEventType.error,
      _ => ChatStreamEventType.delta,
    };

    return ChatStreamEvent(type: type, data: payload);
  }
}

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepository(ref.watch(apiDioProvider));
});
