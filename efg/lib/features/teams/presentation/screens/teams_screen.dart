import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/motion_widgets.dart';
import '../../../auth/application/auth_controller.dart';
import '../../application/teams_controller.dart';
import '../widgets/team_widgets.dart';

class TeamsScreen extends ConsumerWidget {
  const TeamsScreen({super.key});

  Future<void> _openCreateTeamSheet(BuildContext context) async {
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _CreateTeamSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final teamsAsync = ref.watch(teamsControllerProvider);
    final canManage = ref.watch(canManageClubProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.navTeams),
        actions: [
          if (canManage)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.md),
              child: IconButton(
                key: const Key('teams_add_button'),
                tooltip: 'Yeni Takım Oluştur',
                onPressed: () => _openCreateTeamSheet(context),
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(36, 36),
                  padding: EdgeInsets.zero,
                ),
                icon: const Icon(LucideIcons.plus, size: 20),
              ),
            ),
        ],
      ),
      body: teamsAsync.when(
        loading: () => const CardListShimmer(itemCount: 5, cardHeight: 104),
        error: (err, _) => Center(child: Text('Takımlar yüklenemedi: $err')),
        data: (teams) => RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () => ref.read(teamsControllerProvider.notifier).refresh(),
          child: ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.xxl,
            ),
            itemCount: teams.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (context, index) {
              final team = teams[index];
              return StaggeredEntrance(
                index: index,
                child: ScaleTap(
                  onTap: () => context.push(AppRoutes.teamDetailPath(team.id)),
                  child: TeamCard(
                    key: Key('team_card_${team.id}'),
                    team: team,
                    onTap: () =>
                        context.push(AppRoutes.teamDetailPath(team.id)),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _CreateTeamSheet extends ConsumerStatefulWidget {
  const _CreateTeamSheet();

  @override
  ConsumerState<_CreateTeamSheet> createState() => _CreateTeamSheetState();
}

class _CreateTeamSheetState extends ConsumerState<_CreateTeamSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  TeamCategory _category = TeamCategory.socialMedia;
  bool _submitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _submitting) return;
    setState(() => _submitting = true);
    try {
      await ref
          .read(teamsControllerProvider.notifier)
          .createTeam(
            name: _nameController.text,
            category: _category,
            description: _descController.text,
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
              Text('Yeni Takım Oluştur', style: textTheme.titleLarge),
              const SizedBox(height: AppSpacing.lg),
              TextFormField(
                key: const Key('create_team_name'),
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Takım Adı',
                  hintText: 'Örn. Ar-Ge & İnovasyon',
                  prefixIcon: Icon(LucideIcons.users, size: 20),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Takım adı gerekli.'
                    : null,
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<TeamCategory>(
                key: const Key('create_team_category'),
                initialValue: _category,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Kategori',
                  prefixIcon: Icon(LucideIcons.layers, size: 20),
                ),
                items: [
                  for (final cat in TeamCategory.activeClubTeams)
                    DropdownMenuItem(value: cat, child: Text(cat.label)),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _category = v);
                },
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                key: const Key('create_team_description'),
                controller: _descController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Hakkında',
                  hintText: 'Takımın görev ve sorumluluk alanı...',
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              ElevatedButton(
                key: const Key('create_team_submit'),
                onPressed: _submitting ? null : _submit,
                child: const Text('Takımı Oluştur'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
