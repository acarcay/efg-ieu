import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_utils.dart';
import '../../application/tasks_controller.dart';

/// Modal bottom sheet for Quick Task Creation (Title, Team dropdown, Priority selector, Date picker).
class QuickCreateTaskSheet extends ConsumerStatefulWidget {
  const QuickCreateTaskSheet({super.key});

  @override
  ConsumerState<QuickCreateTaskSheet> createState() => _QuickCreateTaskSheetState();
}

class _QuickCreateTaskSheetState extends ConsumerState<QuickCreateTaskSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();

  TeamCategory _team = TeamCategory.software;
  Priority _priority = Priority.medium;
  late DateTime _dueDate = DateTime.now();
  bool _submitting = false;

  @override
  void dispose() {
    _titleController.dispose();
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
      await ref.read(tasksControllerProvider.notifier).createTask(
            title: _titleController.text,
            team: _team,
            priority: _priority,
            dueDate: _dueDate,
          );
      if (mounted) Navigator.of(context).pop(true);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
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
              Text('Yeni Görev Oluştur', style: textTheme.titleLarge),
              const SizedBox(height: AppSpacing.lg),
              TextFormField(
                key: const Key('create_task_title'),
                controller: _titleController,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'Görev Başlığı',
                  hintText: 'Örn. Etkinlik web sayfasını tamamla',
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
                  for (final category in TeamCategory.values)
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
              Text('Öncelik', style: textTheme.labelLarge?.copyWith(color: AppColors.textTitle)),
              const SizedBox(height: AppSpacing.xs),
              Row(
                children: [
                  for (var i = 0; i < Priority.values.length; i++) ...[
                    if (i > 0) const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: _PriorityChoiceChip(
                        priority: Priority.values[i],
                        selected: _priority == Priority.values[i],
                        onTap: () => setState(() => _priority = Priority.values[i]),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text('Son Tarih', style: textTheme.labelLarge?.copyWith(color: AppColors.textTitle)),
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
                          style: textTheme.bodyMedium?.copyWith(color: AppColors.textTitle),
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
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                      )
                    : const Text('Görev Oluştur'),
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
    final textTheme = Theme.of(context).textTheme;
    final fg = priority.color.foreground;
    final bg = selected ? priority.color.background : AppColors.divider;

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
                    color: selected ? fg : AppColors.textBody,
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
