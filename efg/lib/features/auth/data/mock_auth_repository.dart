import '../../../core/network/api_exception.dart';
import '../domain/auth_repository.dart';
import '../domain/auth_user.dart';

/// In-memory backend used until the real API is ready (`USE_MOCK_API=true`).
///
/// Any valid institutional e-mail + password works, except the password
/// [rejectedPassword], which simulates wrong credentials.
class MockAuthRepository implements AuthRepository {
  MockAuthRepository({this.latency = const Duration(milliseconds: 900)});

  final Duration latency;

  static const String rejectedPassword = 'wrong123';
  static const String existingEmail = 'existing@ieu.edu.tr';
  static const String verificationEmail = 'verify@std.ieu.edu.tr';

  static const AuthUser demoUser = AuthUser(
    id: 'u_1',
    email: 'acar.acay@ieu.edu.tr',
    fullName: 'Acar Acay',
    title: 'Yazılım Takımı · Takım Yöneticisi',
    role: 'team_lead',
  );

  static const AuthUser demoMemberUser = AuthUser(
    id: 'u_member',
    email: 'uye@std.ieu.edu.tr',
    fullName: 'Elif Şahin',
    title: 'Kulüp Üyesi',
    role: 'member',
  );

  @override
  Future<AuthSession> signInWithEmail({required String email, required String password}) async {
    await Future<void>.delayed(latency);
    if (password == rejectedPassword) {
      throw const ValidationException('E-posta veya şifre hatalı.', statusCode: 401);
    }
    return AuthSession(
      accessToken: 'mock-access-${DateTime.now().millisecondsSinceEpoch}',
      refreshToken: 'mock-refresh',
      user: demoUser.copyWith(email: email),
    );
  }

  @override
  Future<SignUpResult> signUpWithEmail({
    required String fullName,
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(latency);
    final normalized = email.trim().toLowerCase();
    if (normalized == existingEmail) {
      throw const ValidationException(
        'Bu e-posta adresi ile zaten kayıtlı bir hesap var.',
        statusCode: 409,
      );
    }
    if (normalized == verificationEmail) {
      return const SignUpResult(requiresEmailVerification: true);
    }
    return SignUpResult(
      session: AuthSession(
        accessToken: 'mock-access-${DateTime.now().millisecondsSinceEpoch}',
        refreshToken: 'mock-refresh',
        user: AuthUser(
          id: 'u_${DateTime.now().millisecondsSinceEpoch}',
          email: normalized,
          fullName: fullName.trim(),
          title: 'Kulüp Üyesi',
          role: ClubRole.member.dbValue,
        ),
      ),
    );
  }

  @override
  Future<void> requestPasswordReset(String email) => Future<void>.delayed(latency);

  AuthUser _currentUser = demoUser;

  @override
  Future<AuthUser> fetchCurrentUser() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return _currentUser;
  }

  @override
  Future<AuthUser> updateProfile({required String fullName, String? title}) async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(latency);
    }
    _currentUser = _currentUser.copyWith(
      fullName: fullName.trim(),
      title: (title != null && title.trim().isNotEmpty) ? title.trim() : _currentUser.title,
    );
    return _currentUser;
  }

  @override
  Future<void> signOut() async {}

  @override
  Future<void> deleteAccount() async {
    await Future<void>.delayed(latency);
  }
}

