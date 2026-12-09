import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/token_storage.dart';

enum AuthStatus { unknown, unauthenticated, authenticated }

class AuthSessionState {
  const AuthSessionState({required this.status});

  final AuthStatus status;
}

/// Gère l'état de session JWT (lecture Keystore au démarrage, connexion, déconnexion).
class AuthSessionNotifier extends Notifier<AuthSessionState> {
  @override
  AuthSessionState build() {
    unawaited(_restoreSession());
    return const AuthSessionState(status: AuthStatus.unknown);
  }

  TokenStorage get _storage => ref.read(tokenStorageProvider);

  Future<void> _restoreSession() async {
    final access = await _storage.readAccessToken();
    final refresh = await _storage.readRefreshToken();
    final hasTokens =
        (access != null && access.isNotEmpty) || (refresh != null && refresh.isNotEmpty);
    state = AuthSessionState(
      status: hasTokens ? AuthStatus.authenticated : AuthStatus.unauthenticated,
    );
  }

  Future<void> setAuthenticated({
    required String access,
    required String refresh,
  }) async {
    await _storage.saveTokens(access: access, refresh: refresh);
    state = const AuthSessionState(status: AuthStatus.authenticated);
  }

  Future<void> signOut() async {
    await _storage.clear();
    state = const AuthSessionState(status: AuthStatus.unauthenticated);
  }
}

final authSessionProvider = NotifierProvider<AuthSessionNotifier, AuthSessionState>(
  AuthSessionNotifier.new,
);
