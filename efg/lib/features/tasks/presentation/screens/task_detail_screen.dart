import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/widgets/feature_placeholder.dart';

class TaskDetailScreen extends StatelessWidget {
  const TaskDetailScreen({super.key, required this.taskId});

  final String taskId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Görev Detayı')),
      body: FeaturePlaceholder(
        title: 'Görev Detayı',
        icon: LucideIcons.clipboardList,
        description: 'ID: $taskId',
      ),
    );
  }
}
