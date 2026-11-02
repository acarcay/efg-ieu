import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_config.dart';
import '../../../core/network/dio_client.dart';
import '../domain/announcement.dart';
import '../domain/announcements_repository.dart';
import 'mock_announcements_repository.dart';

final announcementsRepositoryProvider = Provider<AnnouncementsRepository>((ref) {
  if (AppConfig.useMockApi) return MockAnnouncementsRepository();
  return RemoteAnnouncementsRepository(ref.watch(apiClientProvider));
});

/// REST implementation for club announcements.
class RemoteAnnouncementsRepository implements AnnouncementsRepository {
  RemoteAnnouncementsRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<Announcement>> fetchAnnouncements() async {
    final list = await _api.get<List<dynamic>>('/announcements');
    return list.map((e) => Announcement.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<void> toggleLike({required String announcementId, required bool isLiked}) =>
      _api.post<void>('/announcements/$announcementId/like', data: {'isLiked': isLiked});

  @override
  Future<Announcement> createAnnouncement({
    required String title,
    required String content,
    required String authorDepartment,
    required AnnouncementCategory category,
    required bool isImportant,
  }) async {
    final json = await _api.post<Map<String, dynamic>>(
      '/announcements',
      data: {
        'title': title.trim(),
        'content': content.trim(),
        'authorDepartment': authorDepartment.trim(),
        'category': category.name,
        'isImportant': isImportant,
      },
    );
    return Announcement.fromJson(json);
  }
}

