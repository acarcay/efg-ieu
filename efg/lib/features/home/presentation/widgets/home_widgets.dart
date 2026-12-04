import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../core/widgets/motion_widgets.dart';
import '../../../tasks/domain/task_item.dart';

/// Top header with greeting, subtitle, notification bell with `Badge`, and user `CircleAvatar`.
class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.firstName,
    required this.unreadCount,
    required this.onNotificationsTap,
    required this.onAvatarTap,
    this.avatarUrl,
  });

  final String firstName;
  final int unreadCount;
  final VoidCallback onNotificationsTap;
  final VoidCallback onAvatarTap;
  final String? avatarUrl;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Günaydın $firstName 👋',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.headlineMedium,
              ),
              const SizedBox(height: 2),
              Text(
                'Kulübündeki güncel duruma göz at.',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        IconButton(
          key: const Key('home_notifications_button'),
          tooltip: AppStrings.notifications,
          onPressed: onNotificationsTap,
          icon: Badge(
            isLabelVisible: unreadCount > 0,
            backgroundColor: AppColors.high,
            smallSize: 9,
            child: const Icon(LucideIcons.bell, color: AppColors.textTitle, size: 24),
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        InkWell(
          key: const Key('home_avatar_button'),
          onTap: onAvatarTap,
          customBorder: const CircleBorder(),
          child: CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.primaryLight,
            backgroundImage: avatarUrl != null ? NetworkImage(avatarUrl!) : null,
            child: avatarUrl == null
                ? Text(
                    firstName.isNotEmpty ? firstName[0].toUpperCase() : 'A',
                    style: textTheme.titleMedium?.copyWith(color: AppColors.primaryDark),
                  )
                : null,
          ),
        ),
      ],
    );
  }
}

/// Motivational hero banner card with rounded corners (16.0), campus image, and overlay text.
class MotivationalBannerCard extends StatelessWidget {
  const MotivationalBannerCard({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      height: 152,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.0),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.14),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Campus photo or illustrated fallback
          Image.asset(
            AppAssets.campusHero,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const _CampusBannerBackground(),
          ),
          // Dark-blue left-to-right gradient overlay for crisp text legibility
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                stops: [0.0, 0.58, 1.0],
                colors: [
                  Color(0xF20A1938),
                  Color(0xCC0F295C),
                  Color(0x261E60F3),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Daha iyi bir\ngelecek için\nbirlikte.',
                  style: textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(LucideIcons.chevronsUp, color: Colors.white, size: 14),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Flexible(
                      child: Text(
                        AppStrings.appName,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.labelMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.92),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CampusBannerBackground extends StatelessWidget {
  const _CampusBannerBackground();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1E3A8A), Color(0xFF3B82F6), Color(0xFF93C5FD)],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -10,
            bottom: -8,
            child: Icon(
              LucideIcons.landmark,
              size: 132,
              color: Colors.white.withValues(alpha: 0.28),
            ),
          ),
          Positioned(
            right: 88,
            bottom: 8,
            child: Icon(
              LucideIcons.treePalm,
              size: 56,
              color: Colors.white.withValues(alpha: 0.22),
            ),
          ),
        ],
      ),
    );
  }
}

/// Row of 4 metric counter cards wrapped in `InkWell` to filter tasks on tap.
class MetricCounterGrid extends StatelessWidget {
  const MetricCounterGrid({
    super.key,
    required this.activeCount,
    required this.todayCount,
    required this.overdueCount,
    required this.completedCount,
    required this.onSelectFilter,
  });

  final int activeCount;
  final int todayCount;
  final int overdueCount;
  final int completedCount;
  final ValueChanged<TaskFilter> onSelectFilter;

  @override
  Widget build(BuildContext context) {
    final items = <({
      Key key,
      int count,
      String label,
      IconData icon,
      Color color,
      Color bgColor,
      TaskFilter filter,
    })>[
      (
        key: const Key('metric_active'),
        count: activeCount,
        label: 'Aktif Görev',
        icon: LucideIcons.listTodo,
        color: AppColors.primary,
        bgColor: AppColors.primaryLight,
        filter: TaskFilter.active,
      ),
      (
        key: const Key('metric_today'),
        count: todayCount,
        label: 'Bugün',
        icon: LucideIcons.calendar,
        color: AppColors.medium,
        bgColor: AppColors.mediumBg,
        filter: TaskFilter.today,
      ),
      (
        key: const Key('metric_overdue'),
        count: overdueCount,
        label: 'Gecikmiş',
        icon: LucideIcons.clockAlert,
        color: AppColors.high,
        bgColor: AppColors.highBg,
        filter: TaskFilter.overdue,
      ),
      (
        key: const Key('metric_completed'),
        count: completedCount,
        label: 'Tamamlanan',
        icon: LucideIcons.circleCheck,
        color: AppColors.low,
        bgColor: AppColors.lowBg,
        filter: TaskFilter.completed,
      ),
    ];

    return Row(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: _MetricCard(
              key: items[i].key,
              count: items[i].count,
              label: items[i].label,
              icon: items[i].icon,
              color: items[i].color,
              bgColor: items[i].bgColor,
              onTap: () => onSelectFilter(items[i].filter),
            ),
          ),
        ],
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    super.key,
    required this.count,
    required this.label,
    required this.icon,
    required this.color,
    required this.bgColor,
    required this.onTap,
  });

  final int count;
  final String label;
  final IconData icon;
  final Color color;
  final Color bgColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return ScaleTap(
      onTap: onTap,
      child: Material(
        color: colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.0),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 16),
              ),
              const SizedBox(height: AppSpacing.sm),
              AnimatedCountText(
                value: count,
                style: textTheme.titleLarge?.copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.labelSmall?.copyWith(color: AppColors.textMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Task item card used inside the "Yaklaşan Görevler" section.
class UpcomingTaskTile extends StatelessWidget {
  const UpcomingTaskTile({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onTap,
  });

  final TaskItem task;
  final VoidCallback onToggle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final dueLabel = DateUtilsX.relativeDay(task.dueDate);
    final dueColor = switch (dueLabel) {
      'Bugün' => AppColors.high,
      'Yarın' => AppColors.medium,
      _ => AppColors.textMuted,
    };

    return Material(
      color: colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.0),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16.0),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 14),
          child: Row(
            children: [
              SizedBox(
                width: 28,
                height: 28,
                child: Checkbox(
                  key: Key('task_checkbox_${task.id}'),
                  value: task.isCompleted,
                  onChanged: (_) {
                    HapticFeedback.selectionClick();
                    onToggle();
                  },
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleSmall?.copyWith(
                        decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                        color: task.isCompleted ? AppColors.textMuted : colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        // Team badge chip
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: task.team.color.background,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            task.team.label,
                            style: textTheme.labelSmall?.copyWith(
                              color: task.team.color.foreground,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        // Priority pill
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: task.priority.color.foreground,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              task.priority.label,
                              style: textTheme.labelSmall?.copyWith(
                                color: task.priority.color.foreground,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              // Due date status tag ("Yarın >", "3 Eki >", "Bugün >")
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    dueLabel,
                    style: textTheme.labelMedium?.copyWith(
                      color: dueColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 2),
                  Icon(LucideIcons.chevronRight, size: 16, color: dueColor),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

