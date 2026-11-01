import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/feature_placeholder.dart';

class TasksScreen extends StatelessWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Görevlerim')),
      body: FeaturePlaceholder(
        title: 'Görevlerim',
        icon: LucideIcons.squareCheckBig,
        action: ElevatedButton(
          style: ElevatedButton.styleFrom(minimumSize: const Size(0, 44)),
          onPressed: () => context.push(AppRoutes.taskDetailPath('demo-task')),
          child: const Text('Örnek görevi aç'),
        ),
      ),
    );
  }
}
