import 'announcement.dart';

/// Contract for loading, liking, and publishing club announcements.
abstract interface class AnnouncementsRepository {
  Future<List<Announcement>> fetchAnnouncements();

  Future<void> toggleLike({required String announcementId, required bool isLiked});

  Future<Announcement> createAnnouncement({
    required String title,
    required String content,
    required String authorDepartment,
    required AnnouncementCategory category,
    required bool isImportant,
  });

  Future<List<AnnouncementComment>> fetchComments(String announcementId);

  Future<AnnouncementComment> addComment({
    required String announcementId,
    required String authorName,
    required String content,
  });
}

