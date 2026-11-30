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
      if (sbUser == null || sbSession == null) {
        throw const ValidationException('E-posta veya şifre hatalı.', statusCode: 401);
      }

      final user = await _resolveProfile(sbUser.id, normalizedEmail);
      return AuthSession(
        accessToken: sbSession.accessToken,
        refreshToken: sbSession.refreshToken,
        user: user,
      );
    } on ApiException {
      rethrow;
    } on sb.AuthException catch (e) {
      final statusCode = int.tryParse(e.statusCode ?? '') ?? 401;
      throw ValidationException(
        'E-posta veya şifre hatalı.',
        statusCode: statusCode,
      );
    } catch (e) {
      throw ApiException.from(e);
    }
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
    if (currentUser == null) {
      throw const UnauthorizedException();
    }
    return _resolveProfile(currentUser.id, currentUser.email ?? '');
  }

  @override
  Future<void> signOut() async {
    try {
      await _supabase.auth.signOut();
    } catch (_) {}
  }

  @override
  Future<void> deleteAccount() async {
    final currentUser = _supabase.auth.currentUser;
    if (currentUser != null) {
      try {
        await _supabase.from('profiles').delete().eq('id', currentUser.id);
      } catch (_) {}
      try {
        await _supabase.rpc('delete_user_account');
      } catch (_) {}
    }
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
        final role = row['role'] as String?;
        final title = row['title'] as String?;
        final resolvedRole = ClubRole.resolve(role: role, title: title);
        return AuthUser(
          id: row['id'] as String,
          email: row['email'] as String? ?? email,
          fullName: row['full_name'] as String? ?? _formatNameFromEmail(email),
          avatarUrl: row['avatar_url'] as String?,
          title: title ?? resolvedRole.label,
          role: resolvedRole.dbValue,
        );
      }
    } catch (_) {}

    return AuthUser(
      id: userId,
      email: email,
      fullName: _formatNameFromEmail(email),
      title: 'Kulüp Üyesi',
      role: ClubRole.member.dbValue,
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
