import 'dart:convert';
import 'dart:developer' as developer;

typedef LogSink = void Function(String line, {required int level});

/// Journalisation runtime structurée sans PII ni secrets (tokens, e-mail, téléphone).
class AppLogger {
  const AppLogger({this.name = 'tchadelan.mobile', LogSink? sink}) : _sink = sink;

  final String name;
  final LogSink? _sink;

  static const _sensitiveKeyFragments = <String>[
    'password',
    'token',
    'access',
    'refresh',
    'authorization',
    'secret',
    'api_key',
    'apikey',
    'email',
    'phone',
  ];

  static Map<String, Object?> sanitizeFields(Map<String, Object?> fields) {
    final clean = <String, Object?>{};
    for (final entry in fields.entries) {
      final lowerKey = entry.key.toLowerCase();
      final isSensitive = _sensitiveKeyFragments.any(lowerKey.contains);
      if (isSensitive) {
        clean[entry.key] = '[REDACTED]';
      } else if (entry.value is Map<String, Object?>) {
        clean[entry.key] = sanitizeFields(entry.value! as Map<String, Object?>);
      } else {
        clean[entry.key] = entry.value;
      }
    }
    return clean;
  }

  void info(String event, [Map<String, Object?> fields = const {}]) {
    _emit(800, 'INFO', event, fields);
  }

  void warning(String event, [Map<String, Object?> fields = const {}]) {
    _emit(900, 'WARN', event, fields);
  }

  void error(String event, [Map<String, Object?> fields = const {}]) {
    _emit(1000, 'ERROR', event, fields);
  }

  void _emit(int level, String levelLabel, String event, Map<String, Object?> fields) {
    final record = <String, Object?>{
      'level': levelLabel,
      'event': event,
      if (fields.isNotEmpty) 'data': sanitizeFields(fields),
    };
    final encoded = jsonEncode(record);
    final customSink = _sink;
    if (customSink != null) {
      customSink(encoded, level: level);
      return;
    }
    developer.log(encoded, name: name, level: level);
  }
}
