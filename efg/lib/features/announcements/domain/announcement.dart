import 'package:flutter/foundation.dart';

/// Filter categories on the Announcements screen (Screen 6).
enum AnnouncementFilter {
  all('Tümü'),
  general('Genel'),
  team('Takım'),
  important('Önemli');

  const AnnouncementFilter(this.label);

  final String label;
}

/// Scope of a club announcement.
enum AnnouncementCategory {
  general('Genel'),
  team('Takım');

  const AnnouncementCategory(this.label);

  final String label;
}

/// Represents a club announcement item (Screen 6).
@immutable
class Announcement {
  const Announcement({
    required this.id,
    required this.title,
    required this.content,
    required this.dateLabel,
    required this.authorDepartment,
    this.category = AnnouncementCategory.general,
    this.isImportant = false,
    this.likesCount = 0,
    this.commentsCount = 0,
    this.isLiked = false,
  });

  final String id;
  final String title;
  final String content;

  /// E.g. "1 Ekim 2024" or "30 Eylül 2024".
  final String dateLabel;

  /// E.g. "Yönetim", "İK", "Yazılım".
  final String authorDepartment;

  final AnnouncementCategory category;
  final bool isImportant;
  final int likesCount;
  final int commentsCount;
  final bool isLiked;

  /// Combined subtitle: e.g. "1 Ekim 2024 · Yönetim".
  String get subtitle => '$dateLabel · $authorDepartment';

  Announcement copyWith({
    String? id,
    String? title,
    String? content,
    String? dateLabel,
    String? authorDepartment,
    AnnouncementCategory? category,
    bool? isImportant,
    int? likesCount,
    int? commentsCount,
    bool? isLiked,
  }) {
    return Announcement(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      dateLabel: dateLabel ?? this.dateLabel,
      authorDepartment: authorDepartment ?? this.authorDepartment,
      category: category ?? this.category,
      isImportant: isImportant ?? this.isImportant,
      likesCount: likesCount ?? this.likesCount,
      commentsCount: commentsCount ?? this.commentsCount,
      isLiked: isLiked ?? this.isLiked,
    );
  }

  factory Announcement.fromJson(Map<String, dynamic> json) {
    return Announcement(
      id: json['id'] as String,
      title: json['title'] as String,
      content: json['content'] as String,
      dateLabel: json['dateLabel'] as String? ?? '',
      authorDepartment: json['authorDepartment'] as String? ?? 'Yönetim',
      category: AnnouncementCategory.values.firstWhere(
        (e) => e.name == json['category'],
        orElse: () => AnnouncementCategory.general,
      ),
      isImportant: json['isImportant'] as bool? ?? false,
      likesCount: json['likesCount'] as int? ?? 0,
      commentsCount: json['commentsCount'] as int? ?? 0,
      isLiked: json['isLiked'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'content': content,
        'dateLabel': dateLabel,
        'authorDepartment': authorDepartment,
        'category': category.name,
        'isImportant': isImportant,
        'likesCount': likesCount,
        'commentsCount': commentsCount,
        'isLiked': isLiked,
      };
}

/// A comment posted under a club [Announcement].
@immutable
class AnnouncementComment {
  const AnnouncementComment({
    required this.id,
    required this.announcementId,
    required this.authorName,
    required this.content,
    required this.createdAt,
  });

  final String id;
  final String announcementId;
  final String authorName;
  final String content;
  final DateTime createdAt;

  String get timeLabel {
    final diff = DateTime.now().difference(createdAt);
    if (diff.inMinutes < 1) return 'Şimdi';
    if (diff.inMinutes < 60) return '${diff.inMinutes} dk önce';
    if (diff.inHours < 24) return '${diff.inHours} saat önce';
    if (diff.inDays < 7) return '${diff.inDays} gün önce';
    return '${createdAt.day}.${createdAt.month}.${createdAt.year}';
  }
}

