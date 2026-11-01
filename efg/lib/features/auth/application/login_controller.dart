import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../data/auth_repository_impl.dart';
import '../data/remember_me_storage.dart';
import 'auth_controller.dart';

/// Which login action is currently running (to show the right spinner).
enum LoginAction { email, google }

@immutable
class LoginState {
  const LoginState({this.pending, this.errorMessage});

  /// Non-null while a request is in flight.
  final LoginAction? pending;

  /// Last failure message, shown to the user.
  final String? errorMessage;

  bool get isLoading => pending != null;
}

final loginControllerProvider =
    NotifierProvider.autoDispose<LoginController, LoginState>(LoginController.new);

/// Handles login submissions for the login screen.
class LoginController extends Notifier<LoginState> {
  @override
  LoginState build() => const LoginState();

  /// Returns `true` on success.
  Future<bool> signInWithEmail({
    required String email,
    required String password,
    required bool rememberMe,
  }) {
    return _run(LoginAction.email, () async {
      final normalized = email.trim().toLowerCase();
      final session = await ref
          .read(authRepositoryProvider)
          .signInWithEmail(email: normalized, password: password);
      await ref.read(rememberMeStorageProvider).save(remember: rememberMe, email: normalized);
      await ref.read(authControllerProvider.notifier).setSession(session);
    });
  }

  Future<bool> signInWithGoogle({required bool rememberMe}) {
    return _run(LoginAction.google, () async {
      final session = await ref.read(authRepositoryProvider).signInWithGoogle();
      await ref
          .read(rememberMeStorageProvider)
          .save(remember: rememberMe, email: session.user.email);
      await ref.read(authControllerProvider.notifier).setSession(session);
    });
  }

  void clearError() {
    if (state.errorMessage != null) state = LoginState(pending: state.pending);
  }

  Future<bool> _run(LoginAction action, Future<void> Function() body) async {
    if (state.isLoading) return false;
    state = LoginState(pending: action);
    try {
      await body();
      if (ref.mounted) state = const LoginState();
      return true;
    } catch (e) {
      final message = switch (e) {
        UnsupportedError(:final message) => message ?? 'Bu giriş yöntemi henüz desteklenmiyor.',
        _ => ApiException.from(e).message,
      };
      if (ref.mounted) state = LoginState(errorMessage: message);
      return false;
    }
  }
}
