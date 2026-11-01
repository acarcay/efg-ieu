import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/feature_placeholder.dart';

class TeamsScreen extends StatelessWidget {
  const TeamsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Takımlar')),
      body: FeaturePlaceholder(
        title: 'Takımlar',
        icon: LucideIcons.users,
        action: ElevatedButton(
          style: ElevatedButton.styleFrom(minimumSize: const Size(0, 44)),
          onPressed: () => context.push(AppRoutes.teamDetailPath('software')),
          child: const Text('Yazılım takımını aç'),
        ),
      ),
    );
  }
}
