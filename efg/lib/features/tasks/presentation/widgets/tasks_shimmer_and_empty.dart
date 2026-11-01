import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_theme.dart';

/// Shimmer skeleton placeholders displayed while tasks are loading.
class TaskListShimmer extends StatelessWidget {
  const TaskListShimmer({super.key, this.itemCount = 4});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.divider,
      highlightColor: Colors.white,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
        itemCount: itemCount,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
        itemBuilder: (_, _) => Container(
          height: 92,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.0),
          ),
        ),
      ),
    );
  }
}

/// Empty-state illustration widget shown when no tasks match the active filter or search.
class TasksEmptyState extends StatelessWidget {
  const TasksEmptyState({
    super.key,
    this.title = 'Görev bulunamadı',
    this.subtitle = 'Bu filtreye uygun görev yok veya yeni bir görev ekleyebilirsin.',
    this.onResetFilter,
  });

  final String title;
  final String subtitle;
  final VoidCallback? onResetFilter;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(
                LucideIcons.clipboardCheck,
                color: AppColors.primary,
                size: 38,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(title, style: textTheme.titleLarge, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.xs),
            Text(
              subtitle,
              style: textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
              textAlign: TextAlign.center,
            ),
            if (onResetFilter != null) ...[
              const SizedBox(height: AppSpacing.lg),
              OutlinedButton(
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, 42)),
                onPressed: onResetFilter,
                child: const Text('Tüm Görevleri Göster'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

