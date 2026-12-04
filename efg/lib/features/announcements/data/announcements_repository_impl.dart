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
  return SupabaseAnnouncementsRepository(ref.watch(supabaseClientProvider));
});

/// Supabase PostgreSQL implementation for club announcements & comments.
class SupabaseAnnouncementsRepository implements AnnouncementsRepository {
  SupabaseAnnouncementsRepository(this._supabase);

  final SupabaseClient _supabase;

  @override
  Future<List<Announcement>> fetchAnnouncements() {
    return runSupabaseCall(() async {
      final rows = await _supabase
          .from('announcements')
          .select()
          .order('created_at', ascending: false);

      return (rows as List<dynamic>)
          .map((row) => _mapRow(row as Map<String, dynamic>))
          .toList();
    });
  }

  @override
  Future<void> toggleLike({
    required String announcementId,
    required bool isLiked,
  }) {
    return runSupabaseCall(() async {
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
    });
  }

  @override
  Future<Announcement> createAnnouncement({
    required String title,
    required String content,
    required String authorDepartment,
    required AnnouncementCategory category,
    required bool isImportant,
  }) {
    return runSupabaseCall(() async {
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
    });
  }

  @override
  Future<List<AnnouncementComment>> fetchComments(String announcementId) {
    return runSupabaseCall(() async {
      final rows = await _supabase
          .from('announcement_comments')
          .select()
          .eq('announcement_id', announcementId)
          .order('created_at', ascending: true);

      return (rows as List<dynamic>)
          .map((row) => _mapCommentRow(row as Map<String, dynamic>))
          .toList();
    });
  }

  @override
  Future<AnnouncementComment> addComment({
    required String announcementId,
    required String authorName,
    required String content,
  }) {
    return runSupabaseCall(() async {
      final id = 'cmt-${DateTime.now().millisecondsSinceEpoch}';
      final cleanAuthor = authorName.trim().isEmpty ? 'Kulüp Üyesi' : authorName.trim();
      final cleanContent = content.trim();
      final userId = _supabase.auth.currentUser?.id;

      await _supabase.from('announcement_comments').insert({
        'id': id,
        'announcement_id': announcementId,
        'author_id': userId,
        'author_name': cleanAuthor,
        'content': cleanContent,
      });

      return AnnouncementComment(
        id: id,
        announcementId: announcementId,
        authorName: cleanAuthor,
        content: cleanContent,
        createdAt: DateTime.now(),
      );
    });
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

  static AnnouncementComment _mapCommentRow(Map<String, dynamic> row) {
    final createdRaw = row['created_at'] as String?;
    return AnnouncementComment(
      id: row['id'] as String,
      announcementId: row['announcement_id'] as String,
      authorName: row['author_name'] as String? ?? 'Kulüp Üyesi',
      content: row['content'] as String? ?? '',
      createdAt: createdRaw != null ? DateTime.parse(createdRaw).toLocal() : DateTime.now(),
    );
  }
}
