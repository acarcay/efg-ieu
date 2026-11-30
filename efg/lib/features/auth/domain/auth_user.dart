import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_user.freezed.dart';
part 'auth_user.g.dart';

/// Official club hierarchy roles.
///
/// Only management roles ([president], [vicePresident], [secretaryGeneral],
/// and [teamLead]) have [isAdmin] privileges to assign tasks, publish
/// announcements, create calendar events, and manage teams.
enum ClubRole {
  president('president', 'Başkan'),
  vicePresident('vice_president', 'Başkan Yardımcısı'),
  secretaryGeneral('secretary_general', 'Genel Sekreter'),
  teamLead('team_lead', 'Takım Başkanı'),
  member('member', 'Üye');

  const ClubRole(this.dbValue, this.label);

  final String dbValue;
  final String label;

  bool get isAdmin => this != ClubRole.member;

  static ClubRole resolve({String? role, String? title}) {
    final normalizedRole = role?.trim().toLowerCase();
    switch (normalizedRole) {
      case 'president':
      case 'baskan':
      case 'başkan':
        return ClubRole.president;
      case 'vice_president':
      case 'baskan_yardimcisi':
      case 'başkan yardımcısı':
        return ClubRole.vicePresident;
      case 'secretary_general':
      case 'genel_sekreter':
      case 'genel sekreter':
        return ClubRole.secretaryGeneral;
      case 'team_lead':
      case 'takim_baskani':
      case 'takım başkanı':
      case 'admin':
        return ClubRole.teamLead;
      case 'member':
      case 'uye':
      case 'üye':
        return ClubRole.member;
    }

    final normalizedTitle = (title ?? '').toLowerCase();
    if (normalizedTitle.contains('başkan yardımcısı')) {
      return ClubRole.vicePresident;
    }
    if (normalizedTitle.contains('genel sekreter')) {
      return ClubRole.secretaryGeneral;
    }
    if (normalizedTitle.contains('takım başkanı') ||
        normalizedTitle.contains('takım yöneticisi') ||
        normalizedTitle.contains('takım lideri')) {
      return ClubRole.teamLead;
    }
    if (normalizedTitle.contains('başkan')) {
      return ClubRole.president;
    }

    return ClubRole.member;
  }
}

/// Authenticated club member.
@freezed
abstract class AuthUser with _$AuthUser {
  const factory AuthUser({
    required String id,
    required String email,
    required String fullName,
    String? avatarUrl,
    String? title,
    String? role,
  }) = _AuthUser;

  factory AuthUser.fromJson(Map<String, dynamic> json) => _$AuthUserFromJson(json);
}

extension AuthUserPermissions on AuthUser {
  ClubRole get clubRole => ClubRole.resolve(role: role, title: title);

  /// True for Başkan, Başkan Yardımcısı, Genel Sekreter, and Takım Başkanı.
  bool get canManageClub => clubRole.isAdmin;
}

/// Login / token response from the backend.
@freezed
abstract class AuthSession with _$AuthSession {
  const factory AuthSession({
    required String accessToken,
    String? refreshToken,
    required AuthUser user,
  }) = _AuthSession;

  factory AuthSession.fromJson(Map<String, dynamic> json) => _$AuthSessionFromJson(json);
}

