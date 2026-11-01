import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_config.dart';
import '../../../core/network/dio_client.dart';
import '../domain/auth_repository.dart';
import '../domain/auth_user.dart';
import 'mock_auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  if (AppConfig.useMockApi) return MockAuthRepository();
  return RemoteAuthRepository(ref.watch(apiClientProvider));
});

/// REST implementation.
///
/// Expected contract:
/// - `POST /auth/login`           `{email, password}`  → `AuthSession`
/// - `POST /auth/google`          `{idToken}`          → `AuthSession`
/// - `POST /auth/forgot-password` `{email}`            → 204
/// - `GET  /auth/me`                                   → `AuthUser`
/// - `POST /auth/logout`                               → 204
class RemoteAuthRepository implements AuthRepository {
  RemoteAuthRepository(this._api);

  final ApiClient _api;

  @override
  Future<AuthSession> signInWithEmail({required String email, required String password}) async {
    final json = await _api.post<Map<String, dynamic>>(
      '/auth/login',
      data: {'email': email, 'password': password},
    );
    return AuthSession.fromJson(json);
  }

  @override
  Future<AuthSession> signInWithGoogle() {
    // TODO(auth): integrate `google_sign_in`, obtain idToken, POST it to /auth/google.
    throw UnsupportedError('Google ile giriş henüz yapılandırılmadı.');
  }

  @override
  Future<void> requestPasswordReset(String email) =>
      _api.post<void>('/auth/forgot-password', data: {'email': email});

  @override
  Future<AuthUser> fetchCurrentUser() async {
    final json = await _api.get<Map<String, dynamic>>('/auth/me');
    return AuthUser.fromJson(json);
  }

  @override
  Future<void> signOut() => _api.post<void>('/auth/logout');
}

