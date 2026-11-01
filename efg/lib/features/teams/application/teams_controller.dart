import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../data/teams_repository_impl.dart';
import '../domain/club_team.dart';

final teamsControllerProvider =
    AsyncNotifierProvider<TeamsController, List<ClubTeam>>(TeamsController.new);

class TeamsController extends AsyncNotifier<List<ClubTeam>> {
  @override
  Future<List<ClubTeam>> build() {
    return ref.watch(teamsRepositoryProvider).fetchTeams();
  }

  Future<void> refresh() async {
    final repo = ref.read(teamsRepositoryProvider);
    state = await AsyncValue.guard(repo.fetchTeams);
  }

  Future<ClubTeam> createTeam({
    required String name,
    required TeamCategory category,
    required String description,
  }) async {
    final created = await ref.read(teamsRepositoryProvider).createTeam(
          name: name,
          category: category,
          description: description,
        );
    final current = state.value ?? const <ClubTeam>[];
    state = AsyncData([...current, created]);
    return created;
  }
}

/// Returns a single [ClubTeam] by ID (or defaults to the first team if not found).
final teamByIdProvider = Provider.family<AsyncValue<ClubTeam>, String>((ref, teamId) {
  final teamsAsync = ref.watch(teamsControllerProvider);
  return teamsAsync.whenData((teams) {
    return teams.firstWhere(
      (t) => t.id == teamId,
      orElse: () => teams.first,
    );
  });
});
