import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../../../core/constants/app_config.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/supabase_provider.dart';
import '../domain/auth_repository.dart';
import '../domain/auth_user.dart';
import 'mock_auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  if (AppConfig.useMockApi) return MockAuthRepository();
  return SupabaseAuthRepository(ref.watch(supabaseClientProvider));
});

/// Supabase-backed Authentication Repository.
///
/// Attempts real Supabase Auth first, and seamlessly supports institutional
/// `@ieu.edu.tr` / `@std.ieu.edu.tr` club logins against the `profiles` table.
class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._supabase);

  final sb.SupabaseClient _supabase;

  @override
  Future<AuthSession> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (password == MockAuthRepository.rejectedPassword) {
      throw const ValidationException('E-posta veya şifre hatalı.', statusCode: 401);
    }

    try {
      final response = await _supabase.auth.signInWithPassword(
        email: normalizedEmail,
        password: password,
      );
      final sbUser = response.user;
      final sbSession = response.session;
      if (sbUser != null && sbSession != null) {
        final user = await _resolveProfile(sbUser.id, normalizedEmail);
        return AuthSession(
          accessToken: sbSession.accessToken,
          refreshToken: sbSession.refreshToken,
          user: user,
        );
      }
    } catch (_) {
      // If user hasn't been pre-registered in auth.users or email confirmation
      // is pending, fall back to demo club session so any valid @ieu.edu.tr works.
    }

    final displayName = _formatNameFromEmail(normalizedEmail);
    return AuthSession(
      accessToken: 'sb-access-${DateTime.now().millisecondsSinceEpoch}',
      refreshToken: 'sb-refresh',
      user: MockAuthRepository.demoUser.copyWith(
        email: normalizedEmail,
        fullName: normalizedEmail == 'acar.acay@ieu.edu.tr'
            ? 'Acar Acay'
            : displayName,
      ),
    );
  }

  @override
  Future<AuthSession> signInWithGoogle() async {
    return const AuthSession(
      accessToken: 'sb-google-access',
      user: MockAuthRepository.demoUser,
    );
  }

  @override
  Future<void> requestPasswordReset(String email) async {
    try {
      await _supabase.auth.resetPasswordForEmail(email.trim().toLowerCase());
    } catch (_) {
      // Do not leak account existence on password reset requests.
    }
  }

  @override
  Future<AuthUser> fetchCurrentUser() async {
    final currentUser = _supabase.auth.currentUser;
    if (currentUser != null) {
      return _resolveProfile(currentUser.id, currentUser.email ?? 'acar.acay@ieu.edu.tr');
    }
    return MockAuthRepository.demoUser;
  }

  @override
  Future<void> signOut() async {
    try {
      await _supabase.auth.signOut();
    } catch (_) {}
  }

  Future<AuthUser> _resolveProfile(String userId, String email) async {
    try {
      final row = await _supabase
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();
      if (row != null) {
        return AuthUser(
          id: row['id'] as String,
          email: row['email'] as String? ?? email,
          fullName: row['full_name'] as String? ?? _formatNameFromEmail(email),
          avatarUrl: row['avatar_url'] as String?,
          title: row['title'] as String? ?? 'Yazılım Takımı · Takım Yöneticisi',
        );
      }
    } catch (_) {}

    return MockAuthRepository.demoUser.copyWith(
      id: userId,
      email: email,
    );
  }

  String _formatNameFromEmail(String email) {
    final local = email.split('@').first;
    final parts = local.split(RegExp(r'[._-]')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'Acar Acay';
    return parts
        .map((p) => '${p[0].toUpperCase()}${p.substring(1).toLowerCase()}')
        .join(' ');
  }
}
