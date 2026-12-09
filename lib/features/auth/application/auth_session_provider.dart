import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/token_storage.dart';
import '../data/auth_repository.dart';
import '../domain/auth_models.dart';

enum AuthStatus { unknown, unauthenticated, authenticated }

class AuthSessionState {
  const AuthSessionState({
    required this.status,
    this.user,
  });

  final AuthStatus status;
  final AuthUser? user;
}

/// Gère l'état de session JWT (lecture Keystore, connexion, expiration, déconnexion).
class AuthSessionNotifier extends Notifier<AuthSessionState> {
  @override
  AuthSessionState build() {
    final expiredNotifier = ref.watch(sessionExpiredNotifierProvider);
    void onExpired() {
      state = const AuthSessionState(status: AuthStatus.unauthenticated);
    }

    expiredNotifier.addListener(onExpired);
    ref.onDispose(() => expiredNotifier.removeListener(onExpired));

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

  Future<AuthUser> login({
    required String identifier,
    required String password,
  }) async {
    final result = await ref.read(authRepositoryProvider).login(
          identifier: identifier,
          password: password,
        );
    await _storage.saveTokens(access: result.access, refresh: result.refresh);
    state = AuthSessionState(
      status: AuthStatus.authenticated,
      user: result.user,
    );
    return result.user;
  }

  Future<void> setAuthenticated({
    required String access,
    required String refresh,
    AuthUser? user,
  }) async {
    await _storage.saveTokens(access: access, refresh: refresh);
    state = AuthSessionState(
      status: AuthStatus.authenticated,
      user: user,
    );
  }

  Future<void> signOut() async {
    final refreshToken = await _storage.readRefreshToken();
    if (refreshToken != null && refreshToken.isNotEmpty) {
      await ref.read(authRepositoryProvider).logout(refreshToken);
    }
    await _storage.clear();
    state = const AuthSessionState(status: AuthStatus.unauthenticated);
  }
}

final authSessionProvider = NotifierProvider<AuthSessionNotifier, AuthSessionState>(
  AuthSessionNotifier.new,
);
