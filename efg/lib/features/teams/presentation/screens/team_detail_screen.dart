import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/widgets/feature_placeholder.dart';

class TeamDetailScreen extends StatelessWidget {
  const TeamDetailScreen({super.key, required this.teamId});

  final String teamId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Takım Detayı')),
      body: FeaturePlaceholder(
        title: 'Takım Detayı',
        icon: LucideIcons.usersRound,
        description: 'ID: $teamId',
      ),
    );
  }
}
