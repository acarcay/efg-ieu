import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/feature_placeholder.dart';
import '../../../auth/application/auth_controller.dart';

/// Placeholder — full profile UI is implemented in Prompt 9.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: FeaturePlaceholder(
        title: user?.fullName ?? 'Profil',
        icon: LucideIcons.user,
        description: user?.email ?? '',
        action: OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 44),
            foregroundColor: AppColors.high,
          ),
          onPressed: () => ref.read(authControllerProvider.notifier).signOut(),
          icon: const Icon(LucideIcons.logOut, size: 18),
          label: const Text('Çıkış Yap'),
        ),
      ),
    );
  }
}
