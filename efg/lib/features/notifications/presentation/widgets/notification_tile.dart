import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/app_notification.dart';

/// Notification Tile widget matching Screen 8.
class NotificationTile extends StatelessWidget {
  const NotificationTile({
    super.key,
    required this.notification,
    required this.onTap,
  });

  final AppNotification notification;
  final VoidCallback onTap;

  ({IconData icon, Color fg, Color bg}) _visualsFor(NotificationType type) => switch (type) {
        NotificationType.taskAssigned => (
            icon: LucideIcons.clipboardList,
            fg: AppColors.primary,
            bg: AppColors.primaryLight,
          ),
        NotificationType.taskReminder => (
            icon: LucideIcons.clockAlert,
            fg: AppColors.medium,
            bg: AppColors.mediumBg,
          ),
        NotificationType.announcement => (
            icon: LucideIcons.megaphone,
            fg: const Color(0xFFF97316),
            bg: const Color(0xFFFFF1E8),
          ),
        NotificationType.taskCompleted => (
            icon: LucideIcons.circleCheck,
            fg: AppColors.low,
            bg: AppColors.lowBg,
          ),
        NotificationType.comment => (
            icon: LucideIcons.messageSquare,
            fg: AppColors.primaryDark,
            bg: AppColors.primaryLight,
          ),
        NotificationType.system => (
            icon: LucideIcons.shieldCheck,
            fg: const Color(0xFF6366F1),
            bg: const Color(0xFFEEF0FF),
          ),
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final visuals = _visualsFor(notification.type);
    final isUnread = notification.isUnread;

    return Material(
      color: isUnread
          ? (isDark
              ? AppColors.primary.withValues(alpha: 0.16)
              : AppColors.primaryLight.withValues(alpha: 0.42))
          : colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.0),
        side: BorderSide(
          color: isUnread
              ? AppColors.primary.withValues(alpha: 0.3)
              : colorScheme.outlineVariant,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16.0),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: visuals.bg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(visuals.icon, color: visuals.fg, size: 20),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: colorScheme.onSurface,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          notification.timestampLabel,
                          style: textTheme.labelSmall?.copyWith(color: AppColors.textMuted),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      notification.description,
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontWeight: isUnread ? FontWeight.w500 : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

