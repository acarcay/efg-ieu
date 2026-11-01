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
          id: 'software',
          name: 'Yazılım',
          category: TeamCategory.software,
          memberCount: 8,
          progressPercent: 75,
          description:
              'Kulübümüzün dijital ürünlerinin geliştirilmesinden sorumlu takımdır. Web, mobil, yapay zeka ve teknik altyapı projelerini yürütür.',
          members: _defaultMembers,
        ),
        ClubTeam(
          id: 'design',
          name: 'Tasarım',
          category: TeamCategory.design,
          memberCount: 6,
          progressPercent: 62,
          description:
              'Kulüp etkinliklerinin görsel kimliğini, UI/UX arayüzlerini ve sosyal medya grafik tasarımlarını oluşturan yaratıcı ekiptir.',
          members: _defaultMembers,
        ),
        ClubTeam(
          id: 'social-media',
          name: 'Sosyal Medya',
          category: TeamCategory.socialMedia,
          memberCount: 7,
          progressPercent: 58,
          description:
              'Kulübün dijital mecralardaki iletişim stratejisini, içerik takvimini ve topluluk etkileşimini yönetir.',
          members: _defaultMembers,
        ),
        ClubTeam(
          id: 'sponsorship',
          name: 'Sponsorluk',
          category: TeamCategory.sponsorship,
          memberCount: 5,
          progressPercent: 80,
          description:
              'Etkinlik ve projeler için kurumsal iş birlikleri, sponsorluk dosyaları ve dış paydaş ilişkilerini koordine eder.',
          members: _defaultMembers,
        ),
        ClubTeam(
          id: 'hr',
          name: 'İnsan Kaynakları',
          category: TeamCategory.humanResources,
          memberCount: 4,
          progressPercent: 45,
          description:
              'Üye alım süreçleri, kulüp içi motivasyon etkinlikleri ve takım içi geri bildirim kültürünü takip eder.',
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
