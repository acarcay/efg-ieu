import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../auth/application/auth_controller.dart';
import '../../application/tasks_controller.dart';
import '../../domain/task_item.dart';

/// Modal bottom sheet for creating or editing a club task.
class QuickCreateTaskSheet extends ConsumerStatefulWidget {
  const QuickCreateTaskSheet({super.key, this.initialTask});

  final TaskItem? initialTask;

  @override
  ConsumerState<QuickCreateTaskSheet> createState() =>
      _QuickCreateTaskSheetState();
}

class _QuickCreateTaskSheetState extends ConsumerState<QuickCreateTaskSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController = TextEditingController(
    text: widget.initialTask?.title ?? '',
  );
  late final TextEditingController _descriptionController =
      TextEditingController(text: widget.initialTask?.description ?? '');
  late final TextEditingController _assigneeController = TextEditingController(
    text:
        widget.initialTask?.assigneeName ??
        ref.read(authControllerProvider).user?.fullName ??
        '',
  );

  late TeamCategory _team =
      widget.initialTask?.team ?? TeamCategory.socialMedia;
  late Priority _priority = widget.initialTask?.priority ?? Priority.medium;
  late DateTime _dueDate = widget.initialTask?.dueDate ?? DateTime.now();
  bool _submitting = false;

  bool get _isEditing => widget.initialTask != null;

  List<TeamCategory> get _teamOptions {
    final options = List<TeamCategory>.of(TeamCategory.activeClubTeams);
    if (!options.contains(_team)) {
      options.insert(0, _team);
    }
    return options;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _assigneeController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 2),
    );
    if (picked != null && mounted) {
      setState(() => _dueDate = picked);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _submitting) return;
    setState(() => _submitting = true);
    try {
      if (_isEditing) {
        await ref
            .read(tasksControllerProvider.notifier)
            .updateTask(
              taskId: widget.initialTask!.id,
              title: _titleController.text,
              team: _team,
              priority: _priority,
              dueDate: _dueDate,
              description: _descriptionController.text,
              assigneeName: _assigneeController.text,
            );
      } else {
        await ref
            .read(tasksControllerProvider.notifier)
            .createTask(
              title: _titleController.text,
              team: _team,
              priority: _priority,
              dueDate: _dueDate,
              description: _descriptionController.text,
              assigneeName: _assigneeController.text,
            );
      }
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(ApiException.from(e).message),
              backgroundColor: AppColors.high,
            ),
          );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.xl,
        0,
        AppSpacing.xl,
        bottomInset + AppSpacing.xl,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _isEditing ? 'Görevi Düzenle' : 'Yeni Görev Oluştur',
                style: textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.lg),
              TextFormField(
                key: const Key('create_task_title'),
                controller: _titleController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Görev Başlığı',
                  hintText: 'Örn. Etkinlik duyuru görsellerini hazırla',
                  prefixIcon: Icon(LucideIcons.squareCheckBig, size: 20),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Görev başlığı gerekli.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<TeamCategory>(
                key: const Key('create_task_team'),
                initialValue: _team,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Takım',
                  prefixIcon: Icon(LucideIcons.users, size: 20),
                ),
                items: [
                  for (final category in _teamOptions)
                    DropdownMenuItem(
                      value: category,
                      child: Text(category.label),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _team = value);
                },
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                key: const Key('create_task_assignee'),
                controller: _assigneeController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Atanan Kişi',
                  hintText: 'Örn. Sıla Yılmaz',
                  prefixIcon: Icon(LucideIcons.userCheck, size: 20),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                key: const Key('create_task_description'),
                controller: _descriptionController,
                maxLines: 2,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'Açıklama (isteğe bağlı)',
                  hintText: 'Görev detaylarını buraya yazın...',
                  prefixIcon: Icon(LucideIcons.alignLeft, size: 20),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Öncelik',
                style: textTheme.labelLarge?.copyWith(
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Row(
                children: [
                  for (var i = 0; i < Priority.values.length; i++) ...[
                    if (i > 0) const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: _PriorityChoiceChip(
                        priority: Priority.values[i],
                        selected: _priority == Priority.values[i],
                        onTap: () =>
                            setState(() => _priority = Priority.values[i]),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Son Tarih',
                style: textTheme.labelLarge?.copyWith(
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              InkWell(
                key: const Key('create_task_date'),
                borderRadius: AppRadius.input,
                onTap: _pickDate,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    prefixIcon: Icon(LucideIcons.calendar, size: 20),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          DateUtilsX.fullDate(_dueDate),
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurface,
                          ),
                        ),
                      ),
                      Text(
                        DateUtilsX.relativeDay(_dueDate),
                        style: textTheme.labelMedium?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              ElevatedButton(
                key: const Key('create_task_submit'),
                onPressed: _submitting ? null : _submit,
                child: _submitting
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    : Text(
                        _isEditing ? 'Değişiklikleri Kaydet' : 'Görev Oluştur',
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PriorityChoiceChip extends StatelessWidget {
  const _PriorityChoiceChip({
    required this.priority,
    required this.selected,
    required this.onTap,
  });

  final Priority priority;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final fg = priority.color.foreground;
    final bg = selected
        ? priority.color.background
        : theme.colorScheme.outlineVariant;

    return Material(
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: selected ? fg : Colors.transparent, width: 1.5),
      ),
      child: InkWell(
        key: Key('priority_${priority.name}'),
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  priority.label,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelMedium?.copyWith(
                    color: selected ? fg : theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
