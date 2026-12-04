import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/announcements_repository_impl.dart';
import '../domain/announcement.dart';

/// Holds the active category filter on the Announcements screen.
final selectedAnnouncementFilterProvider =
    NotifierProvider<SelectedAnnouncementFilterNotifier, AnnouncementFilter>(
  SelectedAnnouncementFilterNotifier.new,
);

class SelectedAnnouncementFilterNotifier extends Notifier<AnnouncementFilter> {
  @override
  AnnouncementFilter build() => AnnouncementFilter.all;

  void select(AnnouncementFilter filter) => state = filter;
}

final announcementsControllerProvider =
    AsyncNotifierProvider<AnnouncementsController, List<Announcement>>(
  AnnouncementsController.new,
);

class AnnouncementsController extends AsyncNotifier<List<Announcement>> {
  @override
  Future<List<Announcement>> build() {
    return ref.watch(announcementsRepositoryProvider).fetchAnnouncements();
  }

  Future<void> refresh() async {
    final repo = ref.read(announcementsRepositoryProvider);
    state = await AsyncValue.guard(repo.fetchAnnouncements);
  }

  /// Optimistically toggles the like state and increments/decrements the like counter.
  Future<void> toggleLike(String announcementId) async {
    final current = state.value;
    if (current == null) return;

    final index = current.indexWhere((a) => a.id == announcementId);
    if (index == -1) return;

    final target = current[index];
    final nextLiked = !target.isLiked;
    final updated = List<Announcement>.of(current)
      ..[index] = target.copyWith(
        isLiked: nextLiked,
        likesCount: (target.likesCount + (nextLiked ? 1 : -1)).clamp(0, 9999),
      );

    state = AsyncData(updated);

    try {
      await ref
          .read(announcementsRepositoryProvider)
          .toggleLike(announcementId: announcementId, isLiked: nextLiked);
    } catch (_) {
      if (ref.mounted) state = AsyncData(current);
    }
  }

  Future<Announcement> createAnnouncement({
    required String title,
    required String content,
    required String authorDepartment,
    required AnnouncementCategory category,
    required bool isImportant,
  }) async {
    final created = await ref.read(announcementsRepositoryProvider).createAnnouncement(
          title: title,
          content: content,
          authorDepartment: authorDepartment,
          category: category,
          isImportant: isImportant,
        );
    final current = state.value ?? const <Announcement>[];
    state = AsyncData([created, ...current]);
    return created;
  }

  void incrementCommentCount(String announcementId) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData([
      for (final a in current)
        if (a.id == announcementId) a.copyWith(commentsCount: a.commentsCount + 1) else a,
    ]);
  }

  static List<Announcement> filterAnnouncements(
    List<Announcement> all,
    AnnouncementFilter filter,
  ) {
    return switch (filter) {
      AnnouncementFilter.all => all,
      AnnouncementFilter.general =>
        all.where((a) => a.category == AnnouncementCategory.general).toList(),
      AnnouncementFilter.team =>
        all.where((a) => a.category == AnnouncementCategory.team).toList(),
      AnnouncementFilter.important => all.where((a) => a.isImportant).toList(),
    };
  }
}

/// Derived provider returning filtered announcements for the selected pill.
final filteredAnnouncementsProvider = Provider<AsyncValue<List<Announcement>>>((ref) {
  final allAsync = ref.watch(announcementsControllerProvider);
  final filter = ref.watch(selectedAnnouncementFilterProvider);
  return allAsync.whenData((all) => AnnouncementsController.filterAnnouncements(all, filter));
});

