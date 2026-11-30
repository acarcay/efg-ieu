import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/app_config.dart';
import '../../../core/network/resilient_call.dart';
import '../../../core/network/supabase_provider.dart';
import '../../../core/utils/date_utils.dart';
import '../domain/announcement.dart';
import '../domain/announcements_repository.dart';
import 'mock_announcements_repository.dart';

final announcementsRepositoryProvider = Provider<AnnouncementsRepository>((ref) {
  if (AppConfig.useMockApi) return MockAnnouncementsRepository();
  return SupabaseAnnouncementsRepository(
    ref.watch(supabaseClientProvider),
    MockAnnouncementsRepository(latency: Duration.zero),
  );
});

/// Supabase PostgreSQL implementation for club announcements (`announcements`).
class SupabaseAnnouncementsRepository implements AnnouncementsRepository {
  SupabaseAnnouncementsRepository(this._supabase, this._fallback);

  final SupabaseClient _supabase;
  final MockAnnouncementsRepository _fallback;

  @override
  Future<List<Announcement>> fetchAnnouncements() {
    return withSupabaseFallback(
      () async {
        final rows = await _supabase
            .from('announcements')
            .select()
            .order('created_at', ascending: false);

        return (rows as List<dynamic>)
            .map((row) => _mapRow(row as Map<String, dynamic>))
            .toList();
      },
      _fallback.fetchAnnouncements,
    );
  }

  @override
  Future<void> toggleLike({
    required String announcementId,
    required bool isLiked,
  }) {
    return withSupabaseFallback(
      () async {
        final current = await _supabase
            .from('announcements')
            .select('likes_count')
            .eq('id', announcementId)
            .maybeSingle();

        final currentLikes = (current?['likes_count'] as int?) ?? 0;
        final nextLikes = (currentLikes + (isLiked ? 1 : -1)).clamp(0, 99999);

        await _supabase.from('announcements').update({
          'is_liked': isLiked,
          'likes_count': nextLikes,
        }).eq('id', announcementId);
      },
      () => _fallback.toggleLike(announcementId: announcementId, isLiked: isLiked),
    );
  }

  @override
  Future<Announcement> createAnnouncement({
    required String title,
    required String content,
    required String authorDepartment,
    required AnnouncementCategory category,
    required bool isImportant,
  }) {
    return withSupabaseFallback(
      () async {
        final id = 'ann-${DateTime.now().millisecondsSinceEpoch}';
        final dateLabel = DateUtilsX.fullDate(DateTime.now());
        final cleanDept = authorDepartment.trim().isEmpty ? 'Yönetim' : authorDepartment.trim();

        await _supabase.from('announcements').insert({
          'id': id,
          'title': title.trim(),
          'content': content.trim(),
          'date_label': dateLabel,
          'author_department': cleanDept,
          'category': category.name,
          'is_important': isImportant,
          'likes_count': 0,
          'comments_count': 0,
          'is_liked': false,
        });

        return Announcement(
          id: id,
          title: title.trim(),
          content: content.trim(),
          dateLabel: dateLabel,
          authorDepartment: cleanDept,
          category: category,
          isImportant: isImportant,
        );
      },
      () => _fallback.createAnnouncement(
        title: title,
        content: content,
        authorDepartment: authorDepartment,
        category: category,
        isImportant: isImportant,
      ),
    );
  }

  static Announcement _mapRow(Map<String, dynamic> row) {
    return Announcement(
      id: row['id'] as String,
      title: row['title'] as String,
      content: row['content'] as String,
      dateLabel: row['date_label'] as String? ?? '',
      authorDepartment: row['author_department'] as String? ?? 'Yönetim',
      category: AnnouncementCategory.values.firstWhere(
        (e) => e.name == row['category'],
        orElse: () => AnnouncementCategory.general,
      ),
      isImportant: row['is_important'] as bool? ?? false,
      likesCount: row['likes_count'] as int? ?? 0,
      commentsCount: row['comments_count'] as int? ?? 0,
      isLiked: row['is_liked'] as bool? ?? false,
    );
  }
}
