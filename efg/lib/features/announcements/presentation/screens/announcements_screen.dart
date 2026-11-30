import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/motion_widgets.dart';
import '../../../auth/application/auth_controller.dart';
import '../../application/announcements_controller.dart';
import '../../domain/announcement.dart';
import '../widgets/announcement_card.dart';
import '../widgets/announcement_comments_sheet.dart';

class AnnouncementsScreen extends ConsumerWidget {
  const AnnouncementsScreen({super.key});

  Future<void> _openCreateAnnouncementSheet(BuildContext context) async {
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _CreateAnnouncementSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeFilter = ref.watch(selectedAnnouncementFilterProvider);
    final filteredAsync = ref.watch(filteredAnnouncementsProvider);
    final canManage = ref.watch(canManageClubProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.navAnnouncements),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Category Filter Pills: Tümü, Genel, Takım, Önemli
          SizedBox(
            height: 46,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 6),
              scrollDirection: Axis.horizontal,
              itemCount: AnnouncementFilter.values.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
              itemBuilder: (context, index) {
                final filter = AnnouncementFilter.values[index];
                final selected = filter == activeFilter;

                return _AnnouncementFilterChip(
                  key: Key('announcement_filter_${filter.name}'),
                  label: filter.label,
                  selected: selected,
                  onTap: () =>
                      ref.read(selectedAnnouncementFilterProvider.notifier).select(filter),
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.xs),

          // Announcements Feed
          Expanded(
            child: filteredAsync.when(
              loading: () => const CardListShimmer(itemCount: 3, cardHeight: 148),
              error: (err, _) => Center(child: Text('Duyurular yüklenemedi: $err')),
              data: (announcements) {
                if (announcements.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Text(
                        'Bu kategoride duyuru bulunmuyor.',
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(color: AppColors.textMuted),
                      ),
                    ),
                  );
                }

                return RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: () => ref.read(announcementsControllerProvider.notifier).refresh(),
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.sm,
                      AppSpacing.lg,
                      96,
                    ),
                    itemCount: announcements.length,
                    separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
                    itemBuilder: (context, index) {
                      final item = announcements[index];
                      return StaggeredEntrance(
                        index: index,
                        child: AnnouncementCard(
                          key: Key('announcement_card_${item.id}'),
                          announcement: item,
                          onLikeTap: () => ref
                              .read(announcementsControllerProvider.notifier)
                              .toggleLike(item.id),
                          onCommentTap: () {
                            showModalBottomSheet<void>(
                              context: context,
                              isScrollControlled: true,
                              builder: (_) => AnnouncementCommentsSheet(announcement: item),
                            );
                          },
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
              key: const Key('announcements_fab'),
              heroTag: 'announcements_fab_hero',
              tooltip: 'Yeni Duyuru Yayınla',
              onPressed: () => _openCreateAnnouncementSheet(context),
              child: const Icon(Icons.add, size: 28),
            )
          : null,
    );
  }
}

class _AnnouncementFilterChip extends StatelessWidget {
  const _AnnouncementFilterChip({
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
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: selected ? AppColors.primaryLight : Colors.transparent,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Center(
            child: Text(
              label,
              style: textTheme.labelLarge?.copyWith(
                color: selected ? AppColors.primary : AppColors.textMuted,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CreateAnnouncementSheet extends ConsumerStatefulWidget {
  const _CreateAnnouncementSheet();

  @override
  ConsumerState<_CreateAnnouncementSheet> createState() => _CreateAnnouncementSheetState();
}

class _CreateAnnouncementSheetState extends ConsumerState<_CreateAnnouncementSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _deptController = TextEditingController(text: 'Yönetim');
  AnnouncementCategory _category = AnnouncementCategory.general;
  bool _isImportant = false;
  bool _submitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _deptController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _submitting) return;
    setState(() => _submitting = true);
    try {
      await ref.read(announcementsControllerProvider.notifier).createAnnouncement(
            title: _titleController.text,
            content: _contentController.text,
            authorDepartment: _deptController.text,
            category: _category,
            isImportant: _isImportant,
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
              Text('Yeni Duyuru Yayınla', style: textTheme.titleLarge),
              const SizedBox(height: AppSpacing.lg),
              TextFormField(
                key: const Key('create_announcement_title'),
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Duyuru Başlığı',
                  hintText: 'Örn. Genel Kurul Toplantısı',
                  prefixIcon: Icon(LucideIcons.megaphone, size: 20),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Duyuru başlığı gerekli.' : null,
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                key: const Key('create_announcement_content'),
                controller: _contentController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Duyuru İçeriği',
                  hintText: 'Duyuru detaylarını yazın...',
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Duyuru içeriği gerekli.' : null,
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<AnnouncementCategory>(
                key: const Key('create_announcement_category'),
                initialValue: _category,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Kategori',
                  prefixIcon: Icon(LucideIcons.layers, size: 20),
                ),
                items: [
                  for (final c in AnnouncementCategory.values)
                    DropdownMenuItem(value: c, child: Text(c.label)),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _category = v);
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              SwitchListTile(
                key: const Key('create_announcement_important'),
                contentPadding: EdgeInsets.zero,
                title: const Text('Önemli Duyuru'),
                value: _isImportant,
                onChanged: (v) => setState(() => _isImportant = v),
              ),
              const SizedBox(height: AppSpacing.md),
              ElevatedButton(
                key: const Key('create_announcement_submit'),
                onPressed: _submitting ? null : _submit,
                child: const Text('Duyuruyu Yayınla'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
