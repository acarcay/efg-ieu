import '../../../core/constants/app_colors.dart';
import '../domain/club_team.dart';
import '../domain/teams_repository.dart';

/// In-memory repository seeded with the 5 teams from Screen 5 and member details from Screen 7.
class MockTeamsRepository implements TeamsRepository {
  MockTeamsRepository({this.latency = const Duration(milliseconds: 220)});

  final Duration latency;

  List<ClubTeam>? _cache;

  static const _defaultMembers = <TeamMember>[
    TeamMember(
      id: 'm-1',
      fullName: 'Acar Acay',
      roleTitle: 'Takım Yöneticisi',
      isLead: true,
      email: 'acar.acay@ieu.edu.tr',
    ),
    TeamMember(
      id: 'm-2',
      fullName: 'Ali Demir',
      roleTitle: 'Üye',
      email: 'ali.demir@ieu.edu.tr',
    ),
    TeamMember(
      id: 'm-3',
      fullName: 'Zeynep Kaya',
      roleTitle: 'Üye',
      email: 'zeynep.kaya@ieu.edu.tr',
    ),
    TeamMember(
      id: 'm-4',
      fullName: 'Mert Yılmaz',
      roleTitle: 'Üye',
      email: 'mert.yilmaz@ieu.edu.tr',
    ),
    TeamMember(
      id: 'm-5',
      fullName: 'Elif Şahin',
      roleTitle: 'Üye',
      email: 'elif.sahin@ieu.edu.tr',
    ),
  ];

  List<ClubTeam> _seed() => const [
        ClubTeam(
          id: 'social-media',
          name: 'Sosyal Medya Takımı',
          category: TeamCategory.socialMedia,
          memberCount: 9,
          progressPercent: 75,
          description:
              'Kulübün dijital mecralardaki iletişim stratejisini, içerik takvimini, görsel paylaşımlarını ve topluluk etkileşimini yönetir.',
          members: _defaultMembers,
        ),
        ClubTeam(
          id: 'events',
          name: 'Etkinlik Takımı',
          category: TeamCategory.events,
          memberCount: 8,
          progressPercent: 68,
          description:
              'Kulüp içi ve kampüs genelindeki zirve, söyleşi, atölye ve sosyal organizasyonların uçtan uca planlanmasını yürütür.',
          members: _defaultMembers,
        ),
        ClubTeam(
          id: 'social-projects',
          name: 'Sosyal Proje Takımı',
          category: TeamCategory.socialProjects,
          memberCount: 8,
          progressPercent: 62,
          description:
              'Toplumsal fayda odaklı sosyal sorumluluk projelerini, saha çalışmalarını ve sürdürülebilir farkındalık kampanyalarını geliştirir.',
          members: _defaultMembers,
        ),
        ClubTeam(
          id: 'partnerships',
          name: 'İş Birliği Takımı',
          category: TeamCategory.partnerships,
          memberCount: 8,
          progressPercent: 70,
          description:
              'Diğer öğrenci toplulukları, kurumlar ve üniversite paydaşlarıyla ortak projeler ve stratejik iş birlikleri kurar.',
          members: _defaultMembers,
        ),
        ClubTeam(
          id: 'audit-board',
          name: 'Denetim Kurulu',
          category: TeamCategory.auditBoard,
          memberCount: 7,
          progressPercent: 85,
          description:
              'Kulüp faaliyetlerinin tüzüğe uygunluğunu, süreç şeffaflığını ve takım içi koordinasyon standartlarını denetler.',
          members: _defaultMembers,
        ),
        ClubTeam(
          id: 'sponsorship',
          name: 'Sponsorluk ve Finansman Takımı',
          category: TeamCategory.sponsorship,
          memberCount: 8,
          progressPercent: 80,
          description:
              'Etkinlik ve projeler için kurumsal sponsorluk dosyalarını, bütçe planlamasını ve finansman ilişkilerini koordine eder.',
          members: _defaultMembers,
        ),
      ];

  @override
  Future<List<ClubTeam>> fetchTeams() async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(latency);
    }
    return List<ClubTeam>.unmodifiable(_cache ??= _seed());
  }

  @override
  Future<ClubTeam> createTeam({
    required String name,
    required TeamCategory category,
    required String description,
  }) async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(const Duration(milliseconds: 150));
    }
    final list = List<ClubTeam>.of(_cache ?? _seed());
    final created = ClubTeam(
      id: 'team-${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      category: category,
      memberCount: 1,
      progressPercent: 0,
      description: description.trim().isEmpty
          ? '${name.trim()} çalışma grubu.'
          : description.trim(),
      members: const [
        TeamMember(
          id: 'm-1',
          fullName: 'Acar Acay',
          roleTitle: 'Takım Yöneticisi',
          isLead: true,
          email: 'acar.acay@ieu.edu.tr',
        ),
      ],
    );
    list.add(created);
    _cache = list;
    return created;
  }
}
