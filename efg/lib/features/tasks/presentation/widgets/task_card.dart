import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_utils.dart';
import '../../domain/task_item.dart';

/// Custom task card displayed on the Görevlerim screen (Screen 3).
class TaskCard extends StatelessWidget {
  const TaskCard({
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
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 28,
                height: 28,
                child: Checkbox(
                  key: Key('tasks_checkbox_${task.id}'),
                  value: task.isCompleted,
                  shape: const CircleBorder(),
                  onChanged: (_) => onToggle(),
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
                        // Team tag chip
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
                        // Priority dot + label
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
                    const SizedBox(height: 8),
                    // Assignee mini avatar(s)
                    _AssigneeAvatars(assigneeName: task.assigneeName),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              // Trailing due date + chevron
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

class _AssigneeAvatars extends StatelessWidget {
  const _AssigneeAvatars({required this.assigneeName});

  final String assigneeName;

  @override
  Widget build(BuildContext context) {
    final initial = assigneeName.isNotEmpty ? assigneeName[0].toUpperCase() : 'A';
    return SizedBox(
      height: 22,
      child: Stack(
        children: [
          CircleAvatar(
            radius: 11,
            backgroundColor: AppColors.primaryLight,
            child: Text(
              initial,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryDark,
              ),
            ),
          ),
          Positioned(
            left: 14,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              child: const CircleAvatar(
                radius: 9.5,
                backgroundColor: Color(0xFFFFF1E8),
                child: Text(
                  'Z',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFF97316),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

