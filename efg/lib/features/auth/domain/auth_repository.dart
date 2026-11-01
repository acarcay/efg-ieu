import 'auth_user.dart';

/// Contract for authentication. Implementations throw `ApiException` on failure.
abstract interface class AuthRepository {
  Future<AuthSession> signInWithEmail({required String email, required String password});

  Future<AuthSession> signInWithGoogle();

  Future<void> requestPasswordReset(String email);

  /// Returns the user for the currently stored token.
  Future<AuthUser> fetchCurrentUser();

  Future<void> signOut();
}

