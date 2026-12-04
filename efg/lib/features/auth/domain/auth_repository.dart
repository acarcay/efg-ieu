import 'auth_user.dart';

/// Outcome of a sign-up request.
///
/// When email confirmation is disabled on Supabase, [session] is populated and
/// the user is signed in immediately. When email confirmation is required,
/// [requiresEmailVerification] is `true` and [session] is `null`.
final class SignUpResult {
  const SignUpResult({
    this.session,
    this.requiresEmailVerification = false,
  });

  final AuthSession? session;
  final bool requiresEmailVerification;
}

/// Contract for authentication. Implementations throw `ApiException` on failure.
abstract interface class AuthRepository {
  Future<AuthSession> signInWithEmail({required String email, required String password});

  Future<SignUpResult> signUpWithEmail({
    required String fullName,
    required String email,
    required String password,
  });

  Future<void> requestPasswordReset(String email);

  /// Returns the user for the currently stored token.
  Future<AuthUser> fetchCurrentUser();

  /// Updates the signed-in user's profile fields on the backend.
  Future<AuthUser> updateProfile({required String fullName, String? title});

  Future<void> signOut();

  /// Permanently deletes the current user's account and associated profile data.
  Future<void> deleteAccount();
}

