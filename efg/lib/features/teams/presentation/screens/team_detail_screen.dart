import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../announcements/application/announcements_controller.dart';
import '../../../tasks/application/tasks_controller.dart';
import '../../../tasks/presentation/widgets/task_card.dart';
import '../../application/teams_controller.dart';
import '../../domain/club_team.dart';
import '../widgets/team_widgets.dart';

class TeamDetailScreen extends ConsumerWidget {
  const TeamDetailScreen({super.key, required this.teamId});

  final String teamId;

  static const _tabs = <String>['Genel', 'Görevler', 'Üyeler', 'Duyurular', 'Dosyalar'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final teamAsync = ref.watch(teamByIdProvider(teamId));

    return DefaultTabController(
      length: _tabs.length,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            key: const Key('team_detail_back'),
            icon: const Icon(LucideIcons.chevronLeft),
            onPressed: () => context.pop(),
          ),
          titleSpacing: 0,
          title: const Text(''),
        ),
        body: teamAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Center(child: Text('Takım yüklenemedi: $err')),
          data: (team) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Hero Header
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  0,
                  AppSpacing.lg,
                  AppSpacing.md,
                ),
                child: Row(
                  children: [
                    TeamCategoryIconBox(category: team.category, size: 54),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            team.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${team.memberCount} üye',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(color: AppColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    TeamProgressRing(
                      percent: team.progressPercent,
                      radius: 29.0,
                      color: AppColors.primary,
                    ),
                  ],
                ),
              ),

              // 2. Tab Bar
              TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                tabs: [
                  for (final label in _tabs) Tab(text: label),
                ],
              ),

              // 3. Tab Views
              Expanded(
                child: TabBarView(
                  children: [
                    _OverviewTab(team: team),
                    _TeamTasksTab(team: team),
                    _TeamMembersTab(team: team),
                    _TeamAnnouncementsTab(team: team),
                    _TeamFilesTab(team: team),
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

void _copyMemberEmail(BuildContext context, TeamMember member) {
  if (member.email.trim().isEmpty) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('${member.fullName} için e-posta adresi kayıtlı değil.')),
      );
    return;
  }
  Clipboard.setData(ClipboardData(text: member.email));
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text('E-posta kopyalandı: ${member.email}')),
    );
}

void _showMemberProfileSheet(BuildContext context, TeamMember member) {
  final textTheme = Theme.of(context).textTheme;
  showModalBottomSheet<void>(
    context: context,
    builder: (sheetContext) => Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(member.fullName, style: textTheme.titleLarge),
          const SizedBox(height: AppSpacing.xs),
          Text(
            member.isLead ? '👑 ${member.roleTitle}' : member.roleTitle,
            style: textTheme.bodyMedium?.copyWith(
              color: member.isLead ? AppColors.primary : AppColors.textMuted,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (member.email.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(LucideIcons.mail, color: AppColors.primary),
              title: Text(member.email),
              subtitle: const Text('Kurumsal E-posta'),
              trailing: const Icon(LucideIcons.copy, size: 18, color: AppColors.textMuted),
              onTap: () {
                Navigator.of(sheetContext).pop();
                _copyMemberEmail(context, member);
              },
            ),
          ],
        ],
      ),
    ),
  );
}

class _OverviewTab extends StatelessWidget {
  const _OverviewTab({required this.team});

  final ClubTeam team;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final previewMembers = team.members.take(3).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // "Hakkında" text card
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(16.0),
              border: Border.all(color: theme.colorScheme.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Hakkında', style: textTheme.titleMedium),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  team.description,
                  style: textTheme.bodyMedium?.copyWith(height: 1.5),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // "Takım Üyeleri" section with "Tümünü Gör >"
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(16.0),
              border: Border.all(color: theme.colorScheme.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        'Takım Üyeleri',
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleMedium,
                      ),
                    ),
                    TextButton(
                      key: const Key('team_see_all_members'),
                      onPressed: () => DefaultTabController.of(context).animateTo(2),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                        minimumSize: const Size(0, 34),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Tümünü Gör'),
                          SizedBox(width: 4),
                          Icon(LucideIcons.arrowRight, size: 15),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                if (previewMembers.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                    child: Text(
                      'Bu takımda henüz kayıtlı üye bulunmuyor.',
                      style: textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
                    ),
                  )
                else
                  for (var i = 0; i < previewMembers.length; i++) ...[
                    if (i > 0) const Divider(),
                    TeamMemberTile(
                      key: Key('overview_member_${previewMembers[i].id}'),
                      member: previewMembers[i],
                      onMessageTap: () => _copyMemberEmail(context, previewMembers[i]),
                      onMenuAction: (action) {
                        if (action == 'profile') {
                          _showMemberProfileSheet(context, previewMembers[i]);
                        }
                      },
                    ),
                  ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TeamTasksTab extends ConsumerWidget {
  const _TeamTasksTab({required this.team});

  final ClubTeam team;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasksAsync = ref.watch(tasksControllerProvider);

    return tasksAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(child: Text('Görevler yüklenemedi: $err')),
      data: (allTasks) {
        final teamTasks = allTasks.where((t) => t.team == team.category).toList();
        if (teamTasks.isEmpty) {
          return const Center(child: Text('Bu takıma ait aktif görev bulunmuyor.'));
        }
        return ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.lg),
          itemCount: teamTasks.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (context, index) {
            final task = teamTasks[index];
            return TaskCard(
              task: task,
              onToggle: () => ref.read(tasksControllerProvider.notifier).toggleTask(task.id),
              onTap: () => context.push(AppRoutes.taskDetailPath(task.id)),
            );
          },
        );
      },
    );
  }
}

class _TeamMembersTab extends StatelessWidget {
  const _TeamMembersTab({required this.team});

  final ClubTeam team;

  @override
  Widget build(BuildContext context) {
    if (team.members.isEmpty) {
      return const Center(child: Text('Bu takımda henüz kayıtlı üye bulunmuyor.'));
    }

    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.lg),
      itemCount: team.members.length,
      separatorBuilder: (_, _) => const Divider(),
      itemBuilder: (context, index) {
        final member = team.members[index];
        return TeamMemberTile(
          member: member,
          onMessageTap: () => _copyMemberEmail(context, member),
          onMenuAction: (action) {
            if (action == 'profile') {
              _showMemberProfileSheet(context, member);
            }
          },
        );
      },
    );
  }
}

class _TeamAnnouncementsTab extends ConsumerWidget {
  const _TeamAnnouncementsTab({required this.team});

  final ClubTeam team;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final announcementsAsync = ref.watch(announcementsControllerProvider);

    return announcementsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(child: Text('Duyurular yüklenemedi: $err')),
      data: (allAnnouncements) {
        final teamNameLower = team.name.toLowerCase();
        final categoryLabelLower = team.category.label.toLowerCase();
        final matched = allAnnouncements.where((a) {
          final dept = a.authorDepartment.toLowerCase();
          return dept.contains(categoryLabelLower) ||
              teamNameLower.contains(dept) ||
              dept == teamNameLower;
        }).toList();

        if (matched.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Text(
                'Bu takıma ait duyuru bulunmuyor.',
                style: textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
              ),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.lg),
          itemCount: matched.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
          itemBuilder: (context, index) {
            final item = matched[index];
            return Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(16.0),
                border: Border.all(color: theme.colorScheme.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.title, style: textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(item.subtitle, style: textTheme.bodySmall),
                  const SizedBox(height: AppSpacing.sm),
                  Text(item.content, style: textTheme.bodyMedium),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _TeamFilesTab extends ConsumerWidget {
  const _TeamFilesTab({required this.team});

  final ClubTeam team;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final tasksAsync = ref.watch(tasksControllerProvider);

    return tasksAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(child: Text('Dosyalar yüklenemedi: $err')),
      data: (allTasks) {
        final attachments = [
          for (final t in allTasks.where((t) => t.team == team.category))
            ...t.attachments,
        ];

        if (attachments.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Text(
                'Bu takıma ait paylaşılan dosya bulunmuyor.',
                style: textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
              ),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.lg),
          itemCount: attachments.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (context, index) {
            final f = attachments[index];
            return Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(16.0),
                border: Border.all(color: theme.colorScheme.outlineVariant),
              ),
              child: Row(
                children: [
                  Icon(
                    f.isFigma ? LucideIcons.layers : LucideIcons.fileText,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(f.fileName, style: textTheme.titleSmall),
                        Text(f.fileSizeLabel, style: textTheme.bodySmall),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
