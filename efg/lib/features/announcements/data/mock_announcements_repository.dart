import '../../../core/utils/date_utils.dart';
import '../domain/announcement.dart';
import '../domain/announcements_repository.dart';

/// In-memory announcements repository seeded with the announcements from Screen 6.
class MockAnnouncementsRepository implements AnnouncementsRepository {
  MockAnnouncementsRepository({this.latency = const Duration(milliseconds: 200)});

  final Duration latency;

  List<Announcement>? _cache;
  final Map<String, List<AnnouncementComment>> _commentsByAnnouncement = {};

  List<Announcement> _seed() => const [
        Announcement(
          id: 'ann-1',
          title: 'Genel Kurul Toplantısı',
          dateLabel: '1 Ekim 2024',
          authorDepartment: 'Yönetim',
          category: AnnouncementCategory.general,
          isImportant: true,
          content:
              'Kulübümüzün genel kurul toplantısı 4 Ekim Cuma günü saat 18:00\'da A Blok Konferans Salonu\'nda gerçekleştirilecektir.',
          likesCount: 12,
          commentsCount: 3,
        ),
        Announcement(
          id: 'ann-2',
          title: 'Yeni Üye Başvuruları Açıldı',
          dateLabel: '30 Eylül 2024',
          authorDepartment: 'İK',
          category: AnnouncementCategory.general,
          isImportant: false,
          content:
              '2024-2025 dönemi yeni üye başvuruları açılmıştır. Son başvuru: 10 Ekim.',
          likesCount: 8,
          commentsCount: 1,
        ),
        Announcement(
          id: 'ann-3',
          title: 'Yazılım Takımı Haftalık Sprint Planlaması',
          dateLabel: '29 Eylül 2024',
          authorDepartment: 'Yazılım',
          category: AnnouncementCategory.team,
          isImportant: false,
          content:
              'Mobil uygulama ve etkinlik web sitesi geliştirme görevlerinin dağılımı için Perşembe 17:30\'da kulüp odasında toplanıyoruz.',
          likesCount: 6,
          commentsCount: 2,
        ),
      ];

  @override
  Future<List<Announcement>> fetchAnnouncements() async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(latency);
    }
    return List<Announcement>.unmodifiable(_cache ??= _seed());
  }

  @override
  Future<void> toggleLike({required String announcementId, required bool isLiked}) async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(const Duration(milliseconds: 80));
    }
    final list = _cache ?? _seed();
    _cache = [
      for (final a in list)
        if (a.id == announcementId)
          a.copyWith(
            isLiked: isLiked,
            likesCount: (a.likesCount + (isLiked ? 1 : -1)).clamp(0, 9999),
          )
        else
          a,
    ];
  }

  @override
  Future<Announcement> createAnnouncement({
    required String title,
    required String content,
    required String authorDepartment,
    required AnnouncementCategory category,
    required bool isImportant,
  }) async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(const Duration(milliseconds: 120));
    }
    final list = List<Announcement>.of(_cache ?? _seed());
    final created = Announcement(
      id: 'ann-${DateTime.now().millisecondsSinceEpoch}',
      title: title.trim(),
      content: content.trim(),
      dateLabel: DateUtilsX.fullDate(DateTime.now()),
      authorDepartment: authorDepartment.trim().isEmpty ? 'Yönetim' : authorDepartment.trim(),
      category: category,
      isImportant: isImportant,
    );
    list.insert(0, created);
    _cache = list;
    return created;
  }

  @override
  Future<List<AnnouncementComment>> fetchComments(String announcementId) async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(const Duration(milliseconds: 80));
    }
    return List<AnnouncementComment>.unmodifiable(
      _commentsByAnnouncement[announcementId] ?? const [],
    );
  }

  @override
  Future<AnnouncementComment> addComment({
    required String announcementId,
    required String authorName,
    required String content,
  }) async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(const Duration(milliseconds: 80));
    }
    final comment = AnnouncementComment(
      id: 'cmt-${DateTime.now().millisecondsSinceEpoch}',
      announcementId: announcementId,
      authorName: authorName.trim(),
      content: content.trim(),
      createdAt: DateTime.now(),
    );
    final existing = List<AnnouncementComment>.of(
      _commentsByAnnouncement[announcementId] ?? const [],
    )..add(comment);
    _commentsByAnnouncement[announcementId] = existing;

    final list = _cache ?? _seed();
    _cache = [
      for (final a in list)
        if (a.id == announcementId) a.copyWith(commentsCount: a.commentsCount + 1) else a,
    ];
    return comment;
  }
}

