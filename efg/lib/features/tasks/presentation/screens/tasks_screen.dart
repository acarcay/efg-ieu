import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/application/auth_controller.dart';
import '../../application/task_filter_provider.dart';
import '../../application/tasks_controller.dart';
import '../../domain/task_item.dart';
import '../widgets/quick_create_task_sheet.dart';
import '../widgets/task_card.dart';
import '../widgets/tasks_shimmer_and_empty.dart';

class TasksScreen extends ConsumerStatefulWidget {
  const TasksScreen({super.key});

  @override
  ConsumerState<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends ConsumerState<TasksScreen> {
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  bool _isSearching = false;

  /// Primary filter pills shown in the horizontal segment bar.
  static const _filters = <TaskFilter>[
    TaskFilter.all,
    TaskFilter.today,
    TaskFilter.upcoming,
    TaskFilter.active,
    TaskFilter.overdue,
    TaskFilter.completed,
  ];

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;
      if (_isSearching) {
        _searchFocusNode.requestFocus();
      } else {
        _searchController.clear();
        ref.read(taskSearchQueryProvider.notifier).clear();
        _searchFocusNode.unfocus();
      }
    });
  }

  Future<void> _openCreateTaskSheet() async {
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const QuickCreateTaskSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tasksAsync = ref.watch(tasksControllerProvider);
    final sectionsAsync = ref.watch(groupedTaskSectionsProvider);
    final activeFilter = ref.watch(selectedTaskFilterProvider);
    final canManage = ref.watch(canManageClubProvider);
    final allTasks = tasksAsync.value ?? const <TaskItem>[];

    return Scaffold(
      appBar: AppBar(
        title: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: _isSearching
              ? TextField(
                  key: const Key('tasks_search_field'),
                  controller: _searchController,
                  focusNode: _searchFocusNode,
                  decoration: const InputDecoration(
                    hintText: 'Görev veya takım ara...',
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
                    contentPadding: EdgeInsets.zero,
                  ),
                  onChanged: (value) =>
                      ref.read(taskSearchQueryProvider.notifier).update(value),
                )
              : const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(AppStrings.myTasks),
                ),
        ),
        actions: [
          IconButton(
            key: const Key('tasks_calendar_button'),
            tooltip: AppStrings.calendar,
            icon: const Icon(LucideIcons.calendar),
            onPressed: () => context.push(AppRoutes.calendar),
          ),
          IconButton(
            key: const Key('tasks_search_toggle'),
            tooltip: _isSearching ? 'Aramayı kapat' : 'Görev ara',
            icon: Icon(_isSearching ? LucideIcons.x : LucideIcons.search),
            onPressed: _toggleSearch,
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Filter Pills Segment
          SizedBox(
            height: 48,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: 6,
              ),
              scrollDirection: Axis.horizontal,
              itemCount: _filters.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
              itemBuilder: (context, index) {
                final filter = _filters[index];
                final count = TasksController.countForFilter(allTasks, filter);
                final selected = filter == activeFilter;

                return _FilterPill(
                  key: Key('filter_pill_${filter.name}'),
                  label: '${filter.label} ($count)',
                  selected: selected,
                  onTap: () => ref
                      .read(selectedTaskFilterProvider.notifier)
                      .select(filter),
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          // Grouped Task List / Shimmer / Empty State
          Expanded(
            child: sectionsAsync.when(
              loading: () => const TaskListShimmer(),
              error: (error, _) => TasksEmptyState(
                title: 'Görevler yüklenemedi',
                subtitle: error.toString(),
                onResetFilter: () =>
                    ref.read(tasksControllerProvider.notifier).refresh(),
              ),
              data: (sections) {
                if (sections.isEmpty) {
                  return TasksEmptyState(
                    onResetFilter:
                        activeFilter != TaskFilter.all ||
                            _searchController.text.isNotEmpty
                        ? () {
                            ref
                                .read(selectedTaskFilterProvider.notifier)
                                .select(TaskFilter.all);
                            if (_isSearching) _toggleSearch();
                          }
                        : null,
                  );
                }

                return RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: () =>
                      ref.read(tasksControllerProvider.notifier).refresh(),
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.sm,
                      AppSpacing.lg,
                      96,
                    ),
                    itemCount: sections.length,
                    itemBuilder: (context, sectionIndex) {
                      final section = sections[sectionIndex];
                      final headerColor = section.isHighlighted
                          ? AppColors.medium
                          : Theme.of(context).colorScheme.onSurface;

                      return Padding(
                        padding: EdgeInsets.only(
                          top: sectionIndex == 0 ? 0 : AppSpacing.lg,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Section Header (e.g. "Bugün" ... "3")
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.xs,
                                vertical: AppSpacing.sm,
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    section.title,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                          color: headerColor,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                  Text(
                                    '${section.tasks.length}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall
                                        ?.copyWith(
                                          color: headerColor,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                            for (var i = 0; i < section.tasks.length; i++) ...[
                              if (i > 0) const SizedBox(height: AppSpacing.sm),
                              Dismissible(
                                key: Key('dismiss_task_${section.tasks[i].id}'),
                                direction: DismissDirection.startToEnd,
                                confirmDismiss: (_) async {
                                  HapticFeedback.mediumImpact();
                                  await ref
                                      .read(tasksControllerProvider.notifier)
                                      .toggleTask(section.tasks[i].id);
                                  return false;
                                },
                                background: Container(
                                  alignment: Alignment.centerLeft,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.lg,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.low,
                                    borderRadius: AppRadius.card,
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        LucideIcons.circleCheck,
                                        color: Colors.white,
                                      ),
                                      const SizedBox(width: AppSpacing.sm),
                                      Text(
                                        section.tasks[i].isCompleted
                                            ? 'Geri Al'
                                            : 'Tamamlandı',
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleSmall
                                            ?.copyWith(color: Colors.white),
                                      ),
                                    ],
                                  ),
                                ),
                                child: TaskCard(
                                  key: Key('task_card_${section.tasks[i].id}'),
                                  task: section.tasks[i],
                                  onToggle: () {
                                    HapticFeedback.selectionClick();
                                    ref
                                        .read(tasksControllerProvider.notifier)
                                        .toggleTask(section.tasks[i].id);
                                  },
                                  onTap: () => context.push(
                                    AppRoutes.taskDetailPath(
                                      section.tasks[i].id,
                                    ),
                                  ),
                                ),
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
      floatingActionButton: canManage
          ? FloatingActionButton(
              key: const Key('tasks_fab'),
              heroTag: 'tasks_fab_hero',
              tooltip: 'Yeni Görev Ekle',
              onPressed: _openCreateTaskSheet,
              child: const Icon(Icons.add, size: 28),
            )
          : null,
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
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
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return Material(
      color: selected ? AppColors.primary : colorScheme.outlineVariant,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Center(
            child: Text(
              label,
              style: textTheme.labelLarge?.copyWith(
                color: selected ? Colors.white : colorScheme.onSurfaceVariant,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
