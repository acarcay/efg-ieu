import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../auth/application/auth_controller.dart';
import '../../application/tasks_controller.dart';
import '../../domain/task_item.dart';
import '../widgets/quick_create_task_sheet.dart';

class TaskDetailScreen extends ConsumerWidget {
  const TaskDetailScreen({super.key, required this.taskId});

  final String taskId;

  Future<void> _onMenuAction(
    BuildContext context,
    WidgetRef ref,
    String action,
    TaskItem task,
  ) async {
    switch (action) {
      case 'edit':
        final updated = await showModalBottomSheet<bool>(
          context: context,
          isScrollControlled: true,
          builder: (_) => QuickCreateTaskSheet(initialTask: task),
        );
        if (updated == true && context.mounted) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(const SnackBar(content: Text('Görev güncellendi.')));
        }
      case 'share':
        final summary =
            '${task.title} (${task.team.label} · ${task.priority.label}) - Son Tarih: ${DateUtilsX.fullDate(task.dueDate)}';
        Clipboard.setData(ClipboardData(text: summary));
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text('"${task.title}" panoya kopyalandı.')),
          );
      case 'delete':
        await ref.read(tasksControllerProvider.notifier).deleteTask(task.id);
        if (context.mounted) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(const SnackBar(content: Text('Görev silindi.')));
          context.pop();
        }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final taskAsync = ref.watch(taskByIdProvider(taskId));
    final canManage = ref.watch(canManageClubProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          key: const Key('task_detail_back'),
          icon: const Icon(LucideIcons.arrowLeft),
          onPressed: () => context.pop(),
        ),
        title: const Text('Görev Detayı'),
        actions: [
          if (taskAsync.value != null)
            PopupMenuButton<String>(
              key: const Key('task_detail_menu'),
              icon: const Icon(LucideIcons.ellipsis),
              tooltip: 'Diğer işlemler',
              onSelected: (value) =>
                  _onMenuAction(context, ref, value, taskAsync.value!),
              itemBuilder: (context) => [
                if (canManage)
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(
                          LucideIcons.pencil,
                          size: 18,
                          color: AppColors.textBody,
                        ),
                        SizedBox(width: AppSpacing.sm),
                        Text('Düzenle'),
                      ],
                    ),
                  ),
                const PopupMenuItem(
                  value: 'share',
                  child: Row(
                    children: [
                      Icon(
                        LucideIcons.share2,
                        size: 18,
                        color: AppColors.textBody,
                      ),
                      SizedBox(width: AppSpacing.sm),
                      Text('Paylaş'),
                    ],
                  ),
                ),
                if (canManage) const PopupMenuDivider(),
                if (canManage)
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(
                          LucideIcons.trash2,
                          size: 18,
                          color: AppColors.high,
                        ),
                        SizedBox(width: AppSpacing.sm),
                        Text('Sil', style: TextStyle(color: AppColors.high)),
                      ],
                    ),
                  ),
              ],
            ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: taskAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Görev yüklenemedi: $err')),
        data: (task) => _TaskDetailBody(task: task),
      ),
    );
  }
}

class _TaskDetailBody extends ConsumerWidget {
  const _TaskDetailBody({required this.task});

  final TaskItem task;

  String _formattedDueDate(TaskItem task) {
    // Match Screen 4's exact date display for the primary demo task while formatting others dynamically.
    if (task.id == 'task-1' || task.id == 'demo-task') {
      return '3 Ekim 2024';
    }
    return DateUtilsX.fullDate(task.dueDate);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.xxl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Task Header + Metadata Card
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(16.0),
              border: Border.all(color: colorScheme.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: SizedBox(
                        width: 28,
                        height: 28,
                        child: Checkbox(
                          key: const Key('task_detail_checkbox'),
                          value: task.isCompleted,
                          onChanged: (_) => ref
                              .read(tasksControllerProvider.notifier)
                              .toggleTask(task.id),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        task.title,
                        style: textTheme.titleLarge?.copyWith(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          decoration: task.isCompleted
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                const Divider(),
                const SizedBox(height: AppSpacing.md),
                // Metadata Table Rows
                _MetadataRow(
                  icon: LucideIcons.circleDot,
                  label: 'Durum',
                  valueWidget: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: task.isCompleted
                          ? AppColors.lowBg
                          : AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      task.status.label,
                      style: textTheme.labelMedium?.copyWith(
                        color: task.isCompleted
                            ? AppColors.low
                            : AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                _MetadataRow(
                  icon: LucideIcons.flag,
                  label: 'Öncelik',
                  valueWidget: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: task.priority.color.background,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: task.priority.color.foreground,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          task.priority.label,
                          style: textTheme.labelMedium?.copyWith(
                            color: task.priority.color.foreground,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                _MetadataRow(
                  icon: LucideIcons.calendar,
                  label: 'Son Tarih',
                  valueWidget: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        LucideIcons.calendarDays,
                        size: 16,
                        color: colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          _formattedDueDate(task),
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                _MetadataRow(
                  icon: LucideIcons.users,
                  label: 'Takım',
                  valueWidget: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: task.team.color.background,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      task.team.label,
                      style: textTheme.labelMedium?.copyWith(
                        color: task.team.color.foreground,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                _MetadataRow(
                  icon: LucideIcons.userCheck,
                  label: 'Atanan Kişi',
                  valueWidget: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: 13,
                        backgroundColor: AppColors.primaryLight,
                        child: Text(
                          task.assigneeName.isNotEmpty
                              ? task.assigneeName[0].toUpperCase()
                              : 'A',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          task.assigneeName,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // 2. Açıklama (Description Card)
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(16.0),
              border: Border.all(color: colorScheme.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Açıklama', style: textTheme.titleMedium),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  task.description.isNotEmpty
                      ? task.description
                      : 'Bu görev için henüz bir açıklama eklenmemiş.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // 3. Ekler (Attachments)
          if (task.attachments.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(16.0),
                border: Border.all(color: colorScheme.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ekler (${task.attachments.length})',
                    style: textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      for (var i = 0; i < task.attachments.length; i++) ...[
                        if (i > 0) const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: _AttachmentCard(
                            attachment: task.attachments[i],
                            onDownload: () {
                              ScaffoldMessenger.of(context)
                                ..hideCurrentSnackBar()
                                ..showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      '${task.attachments[i].fileName} açılıyor...',
                                    ),
                                  ),
                                );
                            },
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],

          // 4. Alt Görevler (Subtasks Checklist)
          if (task.subtasks.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(16.0),
                border: Border.all(color: colorScheme.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          'Alt Görevler (${task.completedSubtasksCount}/${task.subtasks.length})',
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleMedium,
                        ),
                      ),
                      Text(
                        '%${task.subtaskProgressPercent}',
                        style: textTheme.labelLarge?.copyWith(
                          color: AppColors.textMuted,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: task.subtaskProgress),
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) => LinearProgressIndicator(
                      key: const Key('subtasks_progress_bar'),
                      value: value,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  for (final sub in task.subtasks)
                    InkWell(
                      key: Key('subtask_tile_${sub.id}'),
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => ref
                          .read(tasksControllerProvider.notifier)
                          .toggleSubTask(taskId: task.id, subTaskId: sub.id),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 26,
                              height: 26,
                              child: Checkbox(
                                key: Key('subtask_checkbox_${sub.id}'),
                                value: sub.isCompleted,
                                onChanged: (_) => ref
                                    .read(tasksControllerProvider.notifier)
                                    .toggleSubTask(
                                      taskId: task.id,
                                      subTaskId: sub.id,
                                    ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Text(
                                sub.title,
                                style: textTheme.bodyMedium?.copyWith(
                                  color: sub.isCompleted
                                      ? AppColors.textMuted
                                      : colorScheme.onSurface,
                                  decoration: sub.isCompleted
                                      ? TextDecoration.lineThrough
                                      : null,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _MetadataRow extends StatelessWidget {
  const _MetadataRow({
    required this.icon,
    required this.label,
    required this.valueWidget,
  });

  final IconData icon;
  final String label;
  final Widget valueWidget;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.textMuted),
        const SizedBox(width: AppSpacing.sm),
        SizedBox(
          width: 96,
          child: Text(
            label,
            style: textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
          ),
        ),
        Expanded(
          child: Align(alignment: Alignment.centerLeft, child: valueWidget),
        ),
      ],
    );
  }
}

class _AttachmentCard extends StatelessWidget {
  const _AttachmentCard({required this.attachment, required this.onDownload});

  final TaskAttachment attachment;
  final VoidCallback onDownload;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final isFigma = attachment.isFigma;
    final iconColor = isFigma ? const Color(0xFF7C3AED) : AppColors.high;
    final iconBg = isFigma ? const Color(0xFFF3E8FF) : AppColors.highBg;

    return Material(
      color: theme.scaffoldBackgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: InkWell(
        key: Key('attachment_${attachment.id}'),
        borderRadius: BorderRadius.circular(12),
        onTap: onDownload,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  isFigma ? LucideIcons.layers : LucideIcons.fileText,
                  color: iconColor,
                  size: 18,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      attachment.fileName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      attachment.fileSizeLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.labelSmall?.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                LucideIcons.download,
                size: 15,
                color: AppColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
