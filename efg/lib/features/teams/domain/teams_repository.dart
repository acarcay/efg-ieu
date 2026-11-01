import '../../../core/constants/app_colors.dart';
import 'club_team.dart';

/// Contract for loading & creating club teams.
abstract interface class TeamsRepository {
  Future<List<ClubTeam>> fetchTeams();

  Future<ClubTeam> createTeam({
    required String name,
    required TeamCategory category,
    required String description,
  });
}
