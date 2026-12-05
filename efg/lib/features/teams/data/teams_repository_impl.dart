import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_config.dart';
import '../../../core/network/resilient_call.dart';
import '../../../core/network/supabase_provider.dart';
import '../../auth/application/auth_controller.dart';
import '../../auth/domain/auth_user.dart';
import '../domain/club_team.dart';
import '../domain/teams_repository.dart';
import 'mock_teams_repository.dart';

final teamsRepositoryProvider = Provider<TeamsRepository>((ref) {
  if (AppConfig.useMockApi) return MockTeamsRepository();
  return SupabaseTeamsRepository(
    ref.watch(supabaseClientProvider),
    () => ref.read(authControllerProvider).user,
  );
});

/// Supabase PostgreSQL implementation for club teams (`teams`, `team_members`).
class SupabaseTeamsRepository implements TeamsRepository {
  SupabaseTeamsRepository(this._supabase, this._currentUser);

  final SupabaseClient _supabase;
  final AuthUser? Function() _currentUser;

  @override
  Future<List<ClubTeam>> fetchTeams() {
    return runSupabaseCall(() async {
      final rows = await _supabase
          .from('teams')
          .select('*, team_members(*)')
          .order('created_at', ascending: true);

      return (rows as List<dynamic>)
          .map((row) => _mapRowToTeam(row as Map<String, dynamic>))
          .toList();
    });
  }

  @override
  Future<ClubTeam> createTeam({
    required String name,
    required TeamCategory category,
    required String description,
  }) {
    return runSupabaseCall(() async {
      final teamId = 'team-${DateTime.now().millisecondsSinceEpoch}';
      final cleanName = name.trim();
      final cleanDesc = description.trim().isEmpty
          ? '$cleanName çalışma grubu.'
          : description.trim();

      final creator = _currentUser();
      final leadName = (creator?.fullName.trim().isNotEmpty == true)
          ? creator!.fullName.trim()
          : 'Kulüp Yöneticisi';
      final leadEmail = creator?.email ?? '';
      final leadTitle = creator?.clubRole.label ?? 'Takım Başkanı';

      await _supabase.from('teams').insert({
        'id': teamId,
        'name': cleanName,
        'category': category.name,
        'member_count': 1,
        'progress_percent': 0,
        'description': cleanDesc,
      });

      final leadId = '$teamId-m-1';
      await _supabase.from('team_members').insert({
        'id': leadId,
        'team_id': teamId,
        'full_name': leadName,
        'role_title': leadTitle,
        'is_lead': true,
        'email': leadEmail,
        'sort_order': 1,
      });

      return ClubTeam(
        id: teamId,
        name: cleanName,
        category: category,
        memberCount: 1,
        progressPercent: 0,
        description: cleanDesc,
        members: [
          TeamMember(
            id: leadId,
            fullName: leadName,
            roleTitle: leadTitle,
            isLead: true,
            email: leadEmail,
          ),
        ],
      );
    });
  }

  static ClubTeam _mapRowToTeam(Map<String, dynamic> row) {
    final memberRows =
        (row['team_members'] as List<dynamic>? ?? const [])
            .cast<Map<String, dynamic>>()
          ..sort(
            (a, b) => ((a['sort_order'] as int?) ?? 0).compareTo(
              (b['sort_order'] as int?) ?? 0,
            ),
          );

    return ClubTeam(
      id: row['id'] as String,
      name: row['name'] as String,
      category: TeamCategory.values.firstWhere(
        (e) => e.name == row['category'],
        orElse: () => TeamCategory.socialMedia,
      ),
      memberCount: row['member_count'] as int? ?? memberRows.length,
      progressPercent: row['progress_percent'] as int? ?? 0,
      description: row['description'] as String? ?? '',
      members: memberRows
          .map(
            (m) => TeamMember(
              id: m['id'] as String,
              fullName: m['full_name'] as String,
              roleTitle: m['role_title'] as String? ?? 'Üye',
              isLead: m['is_lead'] as bool? ?? false,
              email: m['email'] as String? ?? '',
              avatarUrl: m['avatar_url'] as String?,
            ),
          )
          .toList(),
    );
  }
}
