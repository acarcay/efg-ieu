import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/application/auth_controller.dart';
import '../../../tasks/application/task_filter_provider.dart';
import '../../../tasks/domain/task_item.dart';
import '../../application/home_controller.dart';
import '../../domain/home_dashboard_data.dart';
import '../widgets/home_widgets.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  String _extractFirstName(String? fullName) {
    final trimmed = fullName?.trim();
    if (trimmed == null || trimmed.isEmpty) return 'Acar';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  void _openTasksWithFilter(BuildContext context, WidgetRef ref, TaskFilter filter) {
    ref.read(selectedTaskFilterProvider.notifier).select(filter);
    context.go(AppRoutes.tasks);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    final dashboardAsync = ref.watch(homeControllerProvider);
    final firstName = _extractFirstName(user?.fullName);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () => ref.read(homeControllerProvider.notifier).refresh(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                HomeHeader(
                  firstName: firstName,
                  unreadCount: dashboardAsync.value?.unreadNotificationsCount ?? 0,
                  avatarUrl: user?.avatarUrl,
                  onNotificationsTap: () => context.push(AppRoutes.notifications),
                  onAvatarTap: () => context.go(AppRoutes.profile),
                ),
                const SizedBox(height: AppSpacing.lg),
                const MotivationalBannerCard(),
                const SizedBox(height: AppSpacing.lg),
                dashboardAsync.when(
                  data: (data) => _DashboardContent(
                    data: data,
                    onSelectFilter: (filter) => _openTasksWithFilter(context, ref, filter),
                    onSeeAllTasks: () => _openTasksWithFilter(context, ref, TaskFilter.all),
                  ),
                  loading: () => const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (error, _) => _DashboardError(
                    message: error.toString(),
                    onRetry: () => ref.read(homeControllerProvider.notifier).refresh(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DashboardContent extends ConsumerWidget {
  const _DashboardContent({
    required this.data,
    required this.onSelectFilter,
    required this.onSeeAllTasks,
  });

  final HomeDashboardData data;
  final ValueChanged<TaskFilter> onSelectFilter;
  final VoidCallback onSeeAllTasks;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MetricCounterGrid(
          activeCount: data.activeTasksCount,
          todayCount: data.todayTasksCount,
          overdueCount: data.overdueTasksCount,
          completedCount: data.completedTasksCount,
          onSelectFilter: onSelectFilter,
        ),
        const SizedBox(height: AppSpacing.xl),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                'Yaklaşan Görevler',
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleLarge,
              ),
            ),
            TextButton(
              key: const Key('home_see_all_tasks'),
              onPressed: onSeeAllTasks,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                minimumSize: const Size(0, 36),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Tümünü Gör'),
                  SizedBox(width: 4),
                  Icon(LucideIcons.arrowRight, size: 16),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (data.upcomingTasks.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
            child: Text(
              'Yaklaşan görev bulunmuyor.',
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: data.upcomingTasks.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, index) {
              final task = data.upcomingTasks[index];
              return UpcomingTaskTile(
                key: Key('upcoming_task_${task.id}'),
                task: task,
                onToggle: () => ref.read(homeControllerProvider.notifier).toggleTask(task.id),
                onTap: () => context.push(AppRoutes.taskDetailPath(task.id)),
              );
            },
          ),
        const SizedBox(height: AppSpacing.md),
      ],
    );
  }
}

class _DashboardError extends StatelessWidget {
  const _DashboardError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
      child: Column(
        children: [
          const Icon(LucideIcons.circleAlert, color: AppColors.high, size: 36),
          const SizedBox(height: AppSpacing.sm),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton(
            style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
            onPressed: onRetry,
            child: const Text('Tekrar Dene'),
          ),
        ],
      ),
    );
  }
}
