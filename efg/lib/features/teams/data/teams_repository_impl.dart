import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_config.dart';
import '../../../core/network/dio_client.dart';
import '../domain/club_team.dart';
import '../domain/teams_repository.dart';
import 'mock_teams_repository.dart';

final teamsRepositoryProvider = Provider<TeamsRepository>((ref) {
  if (AppConfig.useMockApi) return MockTeamsRepository();
  return RemoteTeamsRepository(ref.watch(apiClientProvider));
});

/// REST implementation for club teams.
class RemoteTeamsRepository implements TeamsRepository {
  RemoteTeamsRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<ClubTeam>> fetchTeams() async {
    final list = await _api.get<List<dynamic>>('/teams');
    return list.map((e) => ClubTeam.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<ClubTeam> createTeam({
    required String name,
    required TeamCategory category,
    required String description,
  }) async {
    final json = await _api.post<Map<String, dynamic>>(
      '/teams',
      data: {
        'name': name.trim(),
        'category': category.name,
        'description': description.trim(),
      },
    );
    return ClubTeam.fromJson(json);
  }
}
