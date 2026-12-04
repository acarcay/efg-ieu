import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/storage_providers.dart';
import '../data/auth_repository_impl.dart';
import '../data/remember_me_storage.dart';
import '../domain/auth_user.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

@immutable
class AuthState {
  const AuthState._(this.status, [this.user]);

  const AuthState.unknown() : this._(AuthStatus.unknown);
  const AuthState.unauthenticated() : this._(AuthStatus.unauthenticated);
  const AuthState.authenticated(AuthUser user) : this._(AuthStatus.authenticated, user);

  final AuthStatus status;
  final AuthUser? user;

  bool get isAuthenticated => status == AuthStatus.authenticated;
}

final authControllerProvider = NotifierProvider<AuthController, AuthState>(AuthController.new);

/// True when the signed-in user holds a management role:
/// Başkan, Başkan Yardımcısı, Genel Sekreter, or Takım Başkanı.
final canManageClubProvider = Provider<bool>((ref) {
  final user = ref.watch(authControllerProvider).user;
  return user?.canManageClub ?? false;
});

/// App-wide session state. Drives router redirects.
class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() {
    Future.microtask(_restoreSession);
    return const AuthState.unknown();
  }

  /// Restores the session on cold start if "Beni hatırla" was enabled.
  Future<void> _restoreSession() async {
    final tokens = ref.read(tokenStorageProvider);
    try {
      final remember = await ref.read(rememberMeStorageProvider).isEnabled();
      final token = await tokens.readAccessToken();

      if (!remember || token == null) {
        await tokens.clear();
        if (ref.mounted) state = const AuthState.unauthenticated();
        return;
      }

      final user = await ref.read(authRepositoryProvider).fetchCurrentUser();
      if (ref.mounted) state = AuthState.authenticated(user);
    } catch (_) {
      await tokens.clear();
      if (ref.mounted) state = const AuthState.unauthenticated();
    }
  }

  /// Persists a freshly obtained session.
  Future<void> setSession(AuthSession session) async {
    await ref.read(tokenStorageProvider).saveTokens(
          accessToken: session.accessToken,
          refreshToken: session.refreshToken,
        );
    state = AuthState.authenticated(session.user);
  }

  Future<void> signOut() async {
    try {
      await ref.read(authRepositoryProvider).signOut();
    } catch (_) {
      // Logging out locally must succeed even if the server call fails.
    }
    await ref.read(tokenStorageProvider).clear();
    state = const AuthState.unauthenticated();
  }

  /// Permanently deletes the current user's account and clears local credentials.
  Future<void> deleteAccount() async {
    try {
      await ref.read(authRepositoryProvider).deleteAccount();
    } catch (_) {
      // Ensure local session cleanup completes even if network cleanup partially fails.
    }
    await ref.read(tokenStorageProvider).clear();
    await ref.read(rememberMeStorageProvider).save(remember: false, email: '');
    state = const AuthState.unauthenticated();
  }

  /// Updates the current authenticated user's profile fields on Supabase and locally.
  Future<void> updateProfile({required String fullName, String? title}) async {
    final current = state.user;
    if (!state.isAuthenticated || current == null) return;
    final updated = await ref.read(authRepositoryProvider).updateProfile(
          fullName: fullName,
          title: current.canManageClub ? title : null,
        );
    if (ref.mounted) {
      state = AuthState.authenticated(updated);
    }
  }

  /// Called by the network layer when the server returns 401.
  void onSessionExpired() {
    if (state.isAuthenticated) state = const AuthState.unauthenticated();
  }
}

