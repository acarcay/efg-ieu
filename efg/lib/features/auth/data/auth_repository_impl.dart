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

      final metadataName = sbUser.userMetadata?['full_name'] as String?;
      final user = await _resolveProfile(
        sbUser.id,
        normalizedEmail,
        fallbackName: metadataName,
      );
      return AuthSession(
        accessToken: sbSession.accessToken,
        refreshToken: sbSession.refreshToken,
        user: user,
      );
    } on ApiException {
      rethrow;
    } on sb.AuthException catch (e) {
      final statusCode = int.tryParse(e.statusCode ?? '') ?? 401;
      final lower = e.message.toLowerCase();
      if (lower.contains('email not confirmed')) {
        throw ValidationException(
          'E-posta adresiniz henüz doğrulanmamış. Lütfen gelen kutunuzu kontrol edin.',
          statusCode: statusCode,
        );
      }
      throw ValidationException(
        'E-posta veya şifre hatalı.',
        statusCode: statusCode,
      );
    } catch (e) {
      throw ApiException.from(e);
    }
  }

  @override
  Future<SignUpResult> signUpWithEmail({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final cleanName = fullName.trim();

    try {
      final response = await _supabase.auth.signUp(
        email: normalizedEmail,
        password: password,
        data: {'full_name': cleanName},
      );
      final sbUser = response.user;
      if (sbUser == null) {
        throw const ValidationException('Kayıt işlemi tamamlanamadı.', statusCode: 400);
      }

      // Supabase returns an empty identities list when the email is already registered
      // and email confirmations are enabled.
      if (sbUser.identities != null && sbUser.identities!.isEmpty) {
        throw const ValidationException(
          'Bu e-posta adresi ile zaten kayıtlı bir hesap var.',
          statusCode: 409,
        );
      }

      final sbSession = response.session;
      if (sbSession == null) {
        return const SignUpResult(requiresEmailVerification: true);
      }

      await _ensureProfileExists(
        userId: sbUser.id,
        email: normalizedEmail,
        fullName: cleanName,
      );

      final user = await _resolveProfile(
        sbUser.id,
        normalizedEmail,
        fallbackName: cleanName,
      );
      return SignUpResult(
        session: AuthSession(
          accessToken: sbSession.accessToken,
          refreshToken: sbSession.refreshToken,
          user: user,
        ),
      );
    } on ApiException {
      rethrow;
    } on sb.AuthException catch (e) {
      final statusCode = int.tryParse(e.statusCode ?? '') ?? 400;
      final lower = e.message.toLowerCase();
      if (lower.contains('already registered') || lower.contains('already exists')) {
        throw ValidationException(
          'Bu e-posta adresi ile zaten kayıtlı bir hesap var.',
          statusCode: 409,
        );
      }
      if (lower.contains('rate limit') || lower.contains('too many')) {
        throw ValidationException(
          'Çok fazla deneme yaptınız. Lütfen biraz bekleyip tekrar deneyin.',
          statusCode: 429,
        );
      }
      throw ValidationException(
        e.message.isNotEmpty ? e.message : 'Kayıt işlemi tamamlanamadı.',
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
    return _resolveProfile(
      currentUser.id,
      currentUser.email ?? '',
      fallbackName: currentUser.userMetadata?['full_name'] as String?,
    );
  }

  @override
  Future<AuthUser> updateProfile({
    required String fullName,
    String? title,
  }) async {
    final currentUser = _supabase.auth.currentUser;
    if (currentUser == null) {
      throw const UnauthorizedException();
    }
    final cleanName = fullName.trim();
    final updates = <String, dynamic>{
      'full_name': cleanName,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };
    if (title != null && title.trim().isNotEmpty) {
      updates['title'] = title.trim();
    }

    try {
      await _supabase
          .from('profiles')
          .update(updates)
          .eq('id', currentUser.id);
      try {
        await _supabase.auth.updateUser(
          sb.UserAttributes(data: {'full_name': cleanName}),
        );
      } catch (_) {}
      return await _resolveProfile(
        currentUser.id,
        currentUser.email ?? '',
        fallbackName: cleanName,
      );
    } catch (e) {
      throw ApiException.from(e);
    }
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

  Future<void> _ensureProfileExists({
    required String userId,
    required String email,
    required String fullName,
  }) async {
    try {
      await _supabase.from('profiles').upsert(
        {
          'id': userId,
          'email': email,
          'full_name': fullName,
          'title': 'Kulüp Üyesi',
          'role': ClubRole.member.dbValue,
        },
        onConflict: 'id',
        ignoreDuplicates: true,
      );
    } catch (_) {
      // Profile may already be created by the database trigger or column schema may vary.
      try {
        await _supabase.from('profiles').upsert(
          {
            'id': userId,
            'email': email,
            'full_name': fullName,
            'title': 'Kulüp Üyesi',
          },
          onConflict: 'id',
          ignoreDuplicates: true,
        );
      } catch (_) {}
    }
  }

  Future<AuthUser> _resolveProfile(
    String userId,
    String email, {
    String? fallbackName,
  }) async {
    final cleanFallback = (fallbackName != null && fallbackName.trim().isNotEmpty)
        ? fallbackName.trim()
        : _formatNameFromEmail(email);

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
          fullName: row['full_name'] as String? ?? cleanFallback,
          avatarUrl: row['avatar_url'] as String?,
          title: title ?? resolvedRole.label,
          role: resolvedRole.dbValue,
        );
      }

      // First login after email confirmation when DB trigger hasn't inserted the profile yet.
      await _ensureProfileExists(
        userId: userId,
        email: email,
        fullName: cleanFallback,
      );
    } catch (_) {}

    return AuthUser(
      id: userId,
      email: email,
      fullName: cleanFallback,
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
