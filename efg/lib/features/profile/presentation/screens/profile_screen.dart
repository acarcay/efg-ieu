import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/application/auth_controller.dart';
import '../../../auth/data/mock_auth_repository.dart';
import '../../../auth/domain/auth_user.dart';
import '../../application/profile_controller.dart';
import '../../domain/user_profile_stats.dart';

/// Screen 9: User Profile & Club Settings ("Profil").
///
/// Features:
/// - Blue Gradient Header (`Color(0xFF1E60F3)` to `Color(0xFF0D3BB8)`) with circular
///   bordered avatar, user name ("Acar Acay"), club role ("Yazılım Takımı · Takım Yöneticisi"),
///   and rounded "Düzenle" button.
/// - Floating white statistics card overlapping the gradient header (`12 Aktif Görev`,
///   `28 Tamamlanan`, `4 Takım`, `1 yıl Kulüpte`).
/// - Settings menu `ListTile` items with trailing chevrons:
///   - `Profil Bilgileri`
///   - `Bildirim Ayarları`
///   - `Görünüm` (displays current theme value: `"Açık >"`)
///   - `Yardım & Destek`
///   - `Çıkış Yap` (red text, opens confirmation dialog and clears secure storage on logout).
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user ?? MockAuthRepository.demoUser;
    final stats = ref.watch(userProfileStatsProvider);
    final themeMode = ref.watch(themeModeProvider);
    final themeLabel = themeMode == ThemeMode.dark ? 'Koyu' : 'Açık';

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header + Overlapping Floating Statistics Card
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.bottomCenter,
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 44),
                  child: _ProfileGradientHeader(
                    user: user,
                    onEditTap: () => _showEditProfileSheet(context, ref, user),
                  ),
                ),
                Positioned(
                  left: AppSpacing.lg,
                  right: AppSpacing.lg,
                  bottom: 0,
                  child: _FloatingStatsCard(stats: stats),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),

            // Settings Menu Card
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    _SettingsMenuTile(
                      tileKey: const Key('profile_menu_info'),
                      icon: LucideIcons.user,
                      iconColor: AppColors.primary,
                      iconBgColor: AppColors.primaryLight,
                      title: 'Profil Bilgileri',
                      onTap: () => _showEditProfileSheet(context, ref, user),
                    ),
                    const Divider(height: 1, indent: 56),
                    _SettingsMenuTile(
                      tileKey: const Key('profile_menu_notifications'),
                      icon: LucideIcons.bell,
                      iconColor: AppColors.medium,
                      iconBgColor: AppColors.mediumBg,
                      title: 'Bildirim Ayarları',
                      onTap: () => _showNotificationSettingsSheet(context),
                    ),
                    const Divider(height: 1, indent: 56),
                    _SettingsMenuTile(
                      tileKey: const Key('profile_menu_appearance'),
                      icon: LucideIcons.settings,
                      iconColor: TeamCategory.humanResources.color.foreground,
                      iconBgColor: TeamCategory.humanResources.color.background,
                      title: 'Görünüm',
                      trailingText: themeLabel,
                      onTap: () => _showAppearanceSheet(context, ref),
                    ),
                    const Divider(height: 1, indent: 56),
                    _SettingsMenuTile(
                      tileKey: const Key('profile_menu_help'),
                      icon: LucideIcons.circleHelp,
                      iconColor: AppColors.low,
                      iconBgColor: AppColors.lowBg,
                      title: 'Yardım & Destek',
                      onTap: () => _showHelpSupportSheet(context),
                    ),
                    const Divider(height: 1, indent: 56),
                    _SettingsMenuTile(
                      tileKey: const Key('profile_menu_privacy'),
                      icon: LucideIcons.shieldCheck,
                      iconColor: AppColors.primary,
                      iconBgColor: AppColors.primaryLight,
                      title: 'Gizlilik Politikası & KVKK',
                      onTap: () => _showPrivacyPolicySheet(context),
                    ),
                    const Divider(height: 1, indent: 56),
                    _SettingsMenuTile(
                      tileKey: const Key('profile_menu_logout'),
                      icon: LucideIcons.logOut,
                      iconColor: AppColors.high,
                      iconBgColor: AppColors.highBg,
                      title: 'Çıkış Yap',
                      isDestructive: true,
                      onTap: () => _confirmSignOut(context, ref),
                    ),
                    const Divider(height: 1, indent: 56),
                    _SettingsMenuTile(
                      tileKey: const Key('profile_menu_delete_account'),
                      icon: LucideIcons.trash2,
                      iconColor: AppColors.high,
                      iconBgColor: AppColors.highBg,
                      title: 'Hesabı Sil',
                      isDestructive: true,
                      onTap: () => _confirmDeleteAccount(context, ref),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmSignOut(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Çıkış Yap'),
        content: const Text(
          'Hesabınızdan çıkış yapmak istediğinize emin misiniz?',
        ),
        actions: [
          TextButton(
            key: const Key('logout_cancel_button'),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('İptal'),
          ),
          FilledButton(
            key: const Key('logout_confirm_button'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.high,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Evet, Çıkış Yap'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(authControllerProvider.notifier).signOut();
    }
  }

  Future<void> _confirmDeleteAccount(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hesabı Sil'),
        content: const Text(
          'Hesabınızı ve kulüp profil verilerinizi kalıcı olarak silmek istediğinize emin misiniz? Bu işlem geri alınamaz.',
        ),
        actions: [
          TextButton(
            key: const Key('delete_account_cancel_button'),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('İptal'),
          ),
          FilledButton(
            key: const Key('delete_account_confirm_button'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.high,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Evet, Hesabı Sil'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(authControllerProvider.notifier).deleteAccount();
    }
  }

  void _showEditProfileSheet(
    BuildContext context,
    WidgetRef ref,
    AuthUser user,
  ) {
    final nameController = TextEditingController(text: user.fullName);
    final roleController = TextEditingController(
      text: user.title ?? 'Yazılım Takımı · Takım Yöneticisi',
    );

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: AppSpacing.lg,
            right: AppSpacing.lg,
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom + AppSpacing.xl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Profil Bilgileri',
                style: Theme.of(sheetContext).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                key: const Key('profile_edit_name_input'),
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Ad Soyad',
                  prefixIcon: Icon(LucideIcons.user, size: 18),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                key: const Key('profile_edit_role_input'),
                enabled: user.canManageClub,
                controller: roleController,
                decoration: const InputDecoration(
                  labelText: 'Kulüp Rolü',
                  prefixIcon: Icon(LucideIcons.briefcase, size: 18),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                enabled: false,
                controller: TextEditingController(text: user.email),
                decoration: const InputDecoration(
                  labelText: 'Kurumsal E-posta',
                  prefixIcon: Icon(LucideIcons.mail, size: 18),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              ElevatedButton(
                key: const Key('profile_edit_save_button'),
                onPressed: () async {
                  final nextName = nameController.text.trim();
                  final nextRole = roleController.text.trim();
                  if (nextName.isEmpty) return;
                  try {
                    await ref.read(authControllerProvider.notifier).updateProfile(
                          fullName: nextName,
                          title: nextRole.isEmpty ? user.title : nextRole,
                        );
                    if (sheetContext.mounted) Navigator.of(sheetContext).pop();
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(
                            content: Text(ApiException.from(e).message),
                            backgroundColor: AppColors.high,
                          ),
                        );
                    }
                  }
                },
                child: const Text('Kaydet'),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showNotificationSettingsSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        return Consumer(
          builder: (context, ref, _) {
            final prefs = ref.watch(notificationPreferencesProvider);
            final controller = ref.read(notificationPreferencesProvider.notifier);

            return Padding(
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
                  Text(
                    'Bildirim Ayarları',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Görev Atamaları'),
                    subtitle: const Text('Yeni görev atandığında bildirim al'),
                    value: prefs.taskAssignments,
                    onChanged: (v) => controller.update(
                      prefs.copyWith(taskAssignments: v),
                    ),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Teslim Tarihi Hatırlatıcıları'),
                    subtitle: const Text('Yaklaşan görevler için hatırlatma al'),
                    value: prefs.dueDateReminders,
                    onChanged: (v) => controller.update(
                      prefs.copyWith(dueDateReminders: v),
                    ),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Kulüp Duyuruları'),
                    subtitle: const Text('Önemli ve genel duyuruları kaçırma'),
                    value: prefs.clubAnnouncements,
                    onChanged: (v) => controller.update(
                      prefs.copyWith(clubAnnouncements: v),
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

  void _showAppearanceSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        return Consumer(
          builder: (context, ref, _) {
            final current = ref.watch(themeModeProvider);
            return Padding(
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
                  Text(
                    'Görünüm Seçimi',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  ListTile(
                    key: const Key('appearance_option_light'),
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(LucideIcons.sun, color: AppColors.medium),
                    title: const Text('Açık'),
                    trailing: current == ThemeMode.light
                        ? const Icon(LucideIcons.check, color: AppColors.primary)
                        : null,
                    onTap: () {
                      ref.read(themeModeProvider.notifier).setMode(ThemeMode.light);
                      Navigator.of(sheetContext).pop();
                    },
                  ),
                  ListTile(
                    key: const Key('appearance_option_dark'),
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(LucideIcons.moon, color: AppColors.primaryDark),
                    title: const Text('Koyu'),
                    trailing: current == ThemeMode.dark
                        ? const Icon(LucideIcons.check, color: AppColors.primary)
                        : null,
                    onTap: () {
                      ref.read(themeModeProvider.notifier).setMode(ThemeMode.dark);
                      Navigator.of(sheetContext).pop();
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showHelpSupportSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        return Padding(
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
              Text(
                'Yardım & Destek',
                style: Theme.of(sheetContext).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'IEU Engineering for Good mobil uygulaması ile ilgili soru, öneri veya teknik destek talepleriniz için bizimle iletişime geçebilirsiniz.',
                style: Theme.of(sheetContext).textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              const ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(LucideIcons.mail, color: AppColors.primary),
                title: Text('techclub@ieu.edu.tr'),
                subtitle: Text('Kulüp İletişim E-postası'),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showPrivacyPolicySheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        final textTheme = Theme.of(sheetContext).textTheme;
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.65,
          minChildSize: 0.45,
          maxChildSize: 0.9,
          builder: (_, scrollController) => ListView(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              AppSpacing.xl,
            ),
            children: [
              Text('Gizlilik Politikası & KVKK', style: textTheme.titleLarge),
              const SizedBox(height: AppSpacing.md),
              Text(
                'IEU Engineering for Good mobil uygulaması, yalnızca İzmir Ekonomi Üniversitesi '
                'öğrenci kulübü üyelerinin kulüp içi görev, takvim, takım ve duyuru süreçlerini '
                'yönetmesi amacıyla kullanılır.',
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              Text('Toplanan Veriler', style: textTheme.titleSmall),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '• Kurumsal üniversite e-posta adresi (@ieu.edu.tr / @std.ieu.edu.tr)\n'
                '• Ad Soyad ve kulüp içi rol/takım bilgileri\n'
                '• Kulüp içi görev, duyuru ve yorum kayıtları',
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              Text('Veri Güvenliği ve Paylaşım', style: textTheme.titleSmall),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Verileriniz şifreli bağlantı (HTTPS/TLS) üzerinden Avrupa bölgesi (eu-central-1) '
                'Supabase sunucularında saklanır. Üçüncü taraflarla reklam veya ticari amaçla '
                'paylaşılmaz.',
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              Text('Hesap ve Veri Silme Hakkı', style: textTheme.titleSmall),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'KVKK kapsamındaki haklarınız doğrultusunda Profil ekranındaki "Hesabı Sil" '
                'seçeneği ile hesabınızı ve profil verilerinizi dilediğiniz zaman kalıcı olarak '
                'silebilirsiniz.',
                style: textTheme.bodyMedium,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ProfileGradientHeader extends StatelessWidget {
  const _ProfileGradientHeader({
    required this.user,
    required this.onEditTap,
  });

  final AuthUser user;
  final VoidCallback onEditTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final initials = _computeInitials(user.fullName);
    final roleText = user.title ?? 'Yazılım Takımı · Takım Yöneticisi';

    return Container(
      key: const Key('profile_gradient_header'),
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF1E60F3),
            Color(0xFF0D3BB8),
          ],
        ),
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(28),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            64,
          ),
          child: Column(
            children: [
              // Circular avatar with white border
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2.5),
                ),
                child: CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.white.withValues(alpha: 0.2),
                  child: Text(
                    initials,
                    style: textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                user.fullName,
                style: textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                roleText,
                style: textTheme.bodyMedium?.copyWith(
                  color: Colors.white.withValues(alpha: 0.88),
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.md),
              OutlinedButton.icon(
                key: const Key('profile_edit_button'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  backgroundColor: Colors.white.withValues(alpha: 0.14),
                  minimumSize: const Size(124, 38),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.xs,
                  ),
                  side: BorderSide(
                    color: Colors.white.withValues(alpha: 0.65),
                    width: 1.2,
                  ),
                  shape: const StadiumBorder(),
                ),
                onPressed: onEditTap,
                icon: const Icon(LucideIcons.pencil, size: 15, color: Colors.white),
                label: Text(
                  'Düzenle',
                  style: textTheme.labelLarge?.copyWith(
                    color: Colors.white,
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

  String _computeInitials(String fullName) {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'AA';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}

class _FloatingStatsCard extends StatelessWidget {
  const _FloatingStatsCard({required this.stats});

  final UserProfileStats stats;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      key: const Key('profile_stats_card'),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: AppRadius.card,
        border: Border.all(color: colorScheme.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: theme.brightness == Brightness.dark ? 0.28 : 0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Expanded(
              child: _StatColumn(
                value: '${stats.activeTasks}',
                label: 'Aktif Görev',
                valueColor: AppColors.primary,
              ),
            ),
            VerticalDivider(width: 1, thickness: 1, color: colorScheme.outlineVariant),
            Expanded(
              child: _StatColumn(
                value: '${stats.completedTasks}',
                label: 'Tamamlanan',
                valueColor: AppColors.low,
              ),
            ),
            VerticalDivider(width: 1, thickness: 1, color: colorScheme.outlineVariant),
            Expanded(
              child: _StatColumn(
                value: '${stats.teamsCount}',
                label: 'Takım',
                valueColor: TeamCategory.humanResources.color.foreground,
              ),
            ),
            VerticalDivider(width: 1, thickness: 1, color: colorScheme.outlineVariant),
            Expanded(
              child: _StatColumn(
                value: stats.tenureLabel,
                label: 'Rol',
                valueColor: AppColors.medium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  const _StatColumn({
    required this.value,
    required this.label,
    required this.valueColor,
  });

  final String value;
  final String label;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: textTheme.titleLarge?.copyWith(
              color: valueColor,
              fontWeight: FontWeight.w700,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: textTheme.labelSmall?.copyWith(
              color: AppColors.textMuted,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _SettingsMenuTile extends StatelessWidget {
  const _SettingsMenuTile({
    required this.tileKey,
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
    required this.title,
    required this.onTap,
    this.trailingText,
    this.isDestructive = false,
  });

  final Key tileKey;
  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;
  final String title;
  final String? trailingText;
  final bool isDestructive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final titleColor = isDestructive ? AppColors.high : theme.colorScheme.onSurface;

    return ListTile(
      key: tileKey,
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 2,
      ),
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: iconBgColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 18, color: iconColor),
      ),
      title: Text(
        title,
        style: textTheme.bodyLarge?.copyWith(
          color: titleColor,
          fontWeight: FontWeight.w600,
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trailingText != null) ...[
            Text(
              trailingText!,
              style: textTheme.bodyMedium?.copyWith(
                color: AppColors.textMuted,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 4),
          ],
          Icon(
            LucideIcons.chevronRight,
            size: 18,
            color: isDestructive ? AppColors.high : AppColors.textMuted,
          ),
        ],
      ),
    );
  }
}
