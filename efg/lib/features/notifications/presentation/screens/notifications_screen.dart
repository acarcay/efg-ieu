import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/motion_widgets.dart';
import '../../application/notifications_controller.dart';
import '../../domain/app_notification.dart';
import '../widgets/notification_tile.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  Future<void> _onNotificationTap(
    BuildContext context,
    WidgetRef ref,
    AppNotification notification,
  ) async {
    await ref.read(notificationsControllerProvider.notifier).markAsRead(notification.id);
    if (!context.mounted) return;

    if (notification.targetTaskId != null) {
      context.push(AppRoutes.taskDetailPath(notification.targetTaskId!));
    } else if (notification.opensAnnouncements) {
      context.go(AppRoutes.announcements);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeFilter = ref.watch(selectedNotificationFilterProvider);
    final sectionsAsync = ref.watch(groupedNotificationsProvider);

    return Scaffold(
      appBar: AppBar(
        leading: context.canPop()
            ? IconButton(
                key: const Key('notifications_back'),
                icon: const Icon(LucideIcons.arrowLeft),
                onPressed: () => context.pop(),
              )
            : null,
        title: const Text(AppStrings.notifications),
        actions: [
          IconButton(
            key: const Key('notifications_mark_all_read'),
            tooltip: 'Tümünü okundu işaretle',
            icon: const Icon(LucideIcons.checkCheck, size: 20),
            onPressed: () =>
                ref.read(notificationsControllerProvider.notifier).markAllAsRead(),
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Filter Tabs: Tümü, Görevler, Duyurular, Sistem
          SizedBox(
            height: 46,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 6),
              child: Row(
                children: [
                  for (var i = 0; i < NotificationFilter.values.length; i++) ...[
                    if (i > 0) const SizedBox(width: AppSpacing.sm),
                    _NotificationFilterChip(
                      key: Key('notification_filter_${NotificationFilter.values[i].name}'),
                      label: NotificationFilter.values[i].label,
                      selected: NotificationFilter.values[i] == activeFilter,
                      onTap: () => ref
                          .read(selectedNotificationFilterProvider.notifier)
                          .select(NotificationFilter.values[i]),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),

          // Grouped Notifications Timeline
          Expanded(
            child: sectionsAsync.when(
              loading: () => const CardListShimmer(itemCount: 5, cardHeight: 84),
              error: (err, _) => Center(child: Text('Bildirimler yüklenemedi: $err')),
              data: (sections) {
                if (sections.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Text(
                        'Bu kategoride bildirim bulunmuyor.',
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(color: AppColors.textMuted),
                      ),
                    ),
                  );
                }

                return RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: () =>
                      ref.read(notificationsControllerProvider.notifier).refresh(),
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.sm,
                      AppSpacing.lg,
                      AppSpacing.xxl,
                    ),
                    itemCount: sections.length,
                    itemBuilder: (context, sectionIndex) {
                      final section = sections[sectionIndex];

                      return Padding(
                        padding: EdgeInsets.only(top: sectionIndex == 0 ? 0 : AppSpacing.lg),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.xs,
                                vertical: AppSpacing.sm,
                              ),
                              child: Text(
                                section.group.label,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                            ),
                            for (var i = 0; i < section.items.length; i++) ...[
                              if (i > 0) const SizedBox(height: AppSpacing.sm),
                              NotificationTile(
                                key: Key('notification_tile_${section.items[i].id}'),
                                notification: section.items[i],
                                onTap: () =>
                                    _onNotificationTap(context, ref, section.items[i]),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationFilterChip extends StatelessWidget {
  const _NotificationFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: selected ? AppColors.primaryLight : Colors.transparent,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Center(
            child: Text(
              label,
              style: textTheme.labelLarge?.copyWith(
                color: selected ? AppColors.primary : AppColors.textMuted,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
