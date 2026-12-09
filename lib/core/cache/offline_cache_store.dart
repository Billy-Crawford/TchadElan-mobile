import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Cache local hors-ligne pour les fiches déjà ouvertes côté élève (EF-18).
abstract interface class OfflineCacheStore {
  Future<void> saveJson(String key, Map<String, dynamic> payload);
  Future<Map<String, dynamic>?> readJson(String key);
  Future<void> remove(String key);
  Future<List<String>> listKeys(String prefix);
}

/// Implémentation légère basée sur SharedPreferences (sans moteur DB natif lourd).
class SharedPrefsOfflineCacheStore implements OfflineCacheStore {
  SharedPrefsOfflineCacheStore([Future<SharedPreferences>? prefsFuture])
      : _prefsFuture = prefsFuture ?? SharedPreferences.getInstance();

  static const _namespace = 'tchadelan_cache:';

  final Future<SharedPreferences> _prefsFuture;

  String _fullKey(String key) => '$_namespace$key';

  @override
  Future<void> saveJson(String key, Map<String, dynamic> payload) async {
    final prefs = await _prefsFuture;
    final envelope = <String, dynamic>{
      'cached_at': DateTime.now().toUtc().toIso8601String(),
      'payload': payload,
    };
    await prefs.setString(_fullKey(key), jsonEncode(envelope));
  }

  @override
  Future<Map<String, dynamic>?> readJson(String key) async {
    final prefs = await _prefsFuture;
    final raw = prefs.getString(_fullKey(key));
    if (raw == null || raw.isEmpty) {
      return null;
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> remove(String key) async {
    final prefs = await _prefsFuture;
    await prefs.remove(_fullKey(key));
  }

  @override
  Future<List<String>> listKeys(String prefix) async {
    final prefs = await _prefsFuture;
    final fullPrefix = _fullKey(prefix);
    return prefs
        .getKeys()
        .where((k) => k.startsWith(fullPrefix))
        .map((k) => k.substring(_namespace.length))
        .toList(growable: false);
  }
}

/// Cache mémoire pour tests unitaires et widgets déterministes.
class InMemoryOfflineCacheStore implements OfflineCacheStore {
  final Map<String, String> _store = <String, String>{};

  @override
  Future<void> saveJson(String key, Map<String, dynamic> payload) async {
    final envelope = <String, dynamic>{
      'cached_at': DateTime.now().toUtc().toIso8601String(),
      'payload': payload,
    };
    _store[key] = jsonEncode(envelope);
  }

  @override
  Future<Map<String, dynamic>?> readJson(String key) async {
    final raw = _store[key];
    if (raw == null) return null;
    final decoded = jsonDecode(raw);
    return decoded is Map<String, dynamic> ? decoded : null;
  }

  @override
  Future<void> remove(String key) async {
    _store.remove(key);
  }

  @override
  Future<List<String>> listKeys(String prefix) async {
    return _store.keys.where((k) => k.startsWith(prefix)).toList(growable: false);
  }
}

final offlineCacheProvider = Provider<OfflineCacheStore>((ref) {
  return SharedPrefsOfflineCacheStore();
});
