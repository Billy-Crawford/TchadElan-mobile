import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Abstraction de stockage sécurisé des jetons JWT (persistant ou session mémoire seule).
abstract interface class TokenStorage {
  Future<String?> readAccessToken();
  Future<String?> readRefreshToken();
  Future<void> saveTokens({
    required String access,
    required String refresh,
    bool? persist,
  });
  Future<void> clear();
}

/// Implémentation chiffrée (Android Keystore / iOS Keychain) + mode non-persistant.
class SecureTokenStorage implements TokenStorage {
  SecureTokenStorage([FlutterSecureStorage? storage])
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(
                resetOnError: true,
              ),
              iOptions: IOSOptions(
                accessibility: KeychainAccessibility.first_unlock_this_device,
              ),
            );

  static const _accessKey = 'tchadelan_access_token';
  static const _refreshKey = 'tchadelan_refresh_token';

  final FlutterSecureStorage _storage;
  String? _sessionAccess;
  String? _sessionRefresh;
  bool _persistMode = true;

  @override
  Future<String?> readAccessToken() async {
    if (_sessionAccess != null) {
      return _sessionAccess;
    }
    final stored = await _storage.read(key: _accessKey);
    if (stored != null && stored.isNotEmpty) {
      _sessionAccess = stored;
      _persistMode = true;
    }
    return stored;
  }

  @override
  Future<String?> readRefreshToken() async {
    if (_sessionRefresh != null) {
      return _sessionRefresh;
    }
    final stored = await _storage.read(key: _refreshKey);
    if (stored != null && stored.isNotEmpty) {
      _sessionRefresh = stored;
      _persistMode = true;
    }
    return stored;
  }

  @override
  Future<void> saveTokens({
    required String access,
    required String refresh,
    bool? persist,
  }) async {
    if (persist != null) {
      _persistMode = persist;
    }
    _sessionAccess = access;
    _sessionRefresh = refresh;

    if (_persistMode) {
      await _storage.write(key: _accessKey, value: access);
      await _storage.write(key: _refreshKey, value: refresh);
    } else {
      await _storage.delete(key: _accessKey);
      await _storage.delete(key: _refreshKey);
    }
  }

  @override
  Future<void> clear() async {
    _sessionAccess = null;
    _sessionRefresh = null;
    _persistMode = true;
    await _storage.delete(key: _accessKey);
    await _storage.delete(key: _refreshKey);
  }
}

/// Implémentation mémoire déterministe pour les tests unitaires et widgets.
class InMemoryTokenStorage implements TokenStorage {
  String? _access;
  String? _refresh;
  bool persistMode = true;
  bool? lastPersistedArg;

  @override
  Future<String?> readAccessToken() async => _access;

  @override
  Future<String?> readRefreshToken() async => _refresh;

  @override
  Future<void> saveTokens({
    required String access,
    required String refresh,
    bool? persist,
  }) async {
    lastPersistedArg = persist;
    if (persist != null) {
      persistMode = persist;
    }
    _access = access;
    _refresh = refresh;
  }

  @override
  Future<void> clear() async {
    _access = null;
    _refresh = null;
    persistMode = true;
  }
}
