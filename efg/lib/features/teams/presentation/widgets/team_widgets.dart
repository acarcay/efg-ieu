import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/club_team.dart';

/// Soft-tinted rounded icon box representing a [TeamCategory].
class TeamCategoryIconBox extends StatelessWidget {
  const TeamCategoryIconBox({
    super.key,
    required this.category,
    this.size = 48,
  });

  final TeamCategory category;
  final double size;

  static IconData iconFor(TeamCategory category) => switch (category) {
    TeamCategory.socialMedia => LucideIcons.megaphone,
    TeamCategory.events => LucideIcons.calendar,
    TeamCategory.socialProjects => LucideIcons.globe,
    TeamCategory.partnerships => LucideIcons.handshake,
    TeamCategory.auditBoard => LucideIcons.shieldCheck,
    TeamCategory.sponsorship => LucideIcons.heartHandshake,
    TeamCategory.software => LucideIcons.codeXml,
    TeamCategory.design => LucideIcons.palette,
    TeamCategory.humanResources => LucideIcons.users,
    TeamCategory.management => LucideIcons.briefcase,
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: category.color.background,
        borderRadius: BorderRadius.circular(size * 0.28),
      ),
      child: Icon(
        iconFor(category),
        color: category.color.foreground,
        size: size * 0.48,
      ),
    );
  }
}

/// Circular progress ring using `CircularPercentIndicator` from `percent_indicator`.
class TeamProgressRing extends StatelessWidget {
  const TeamProgressRing({
    super.key,
    required this.percent,
    this.radius = 27.0,
    this.color = AppColors.primary,
  });

  final int percent;
  final double radius;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final clamped = (percent.clamp(0, 100)) / 100.0;

    return CircularPercentIndicator(
      radius: radius,
      lineWidth: 4.5,
      percent: clamped,
      progressColor: color,
      backgroundColor: theme.colorScheme.outlineVariant,
      circularStrokeCap: CircularStrokeCap.round,
      center: Text(
        '$percent%',
        style: textTheme.labelMedium?.copyWith(
          color: theme.colorScheme.onSurface,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// Stacked overlapping member avatars with a `+N` counter badge.
class StackedMemberAvatars extends StatelessWidget {
  const StackedMemberAvatars({
    super.key,
    required this.members,
    required this.totalMemberCount,
  });

  final List<TeamMember> members;
  final int totalMemberCount;

  static const _avatarBgPalette = <Color>[
    Color(0xFFEAF1FE),
    Color(0xFFFFF1E8),
    Color(0xFFECFDF5),
    Color(0xFFF3E8FF),
  ];

  static const _avatarFgPalette = <Color>[
    AppColors.primaryDark,
    Color(0xFFC2410C),
    Color(0xFF047857),
    Color(0xFF6D28D9),
  ];

  @override
  Widget build(BuildContext context) {
    final visibleCount = totalMemberCount.clamp(0, 4);
    final extra = (totalMemberCount - visibleCount).clamp(0, 999);
    const avatarSize = 26.0;
    const overlap = 18.0;

    final stackWidth = visibleCount == 0
        ? 0.0
        : avatarSize + (visibleCount - 1) * overlap;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (visibleCount > 0)
          SizedBox(
            width: stackWidth,
            height: avatarSize,
            child: Stack(
              children: [
                for (var i = 0; i < visibleCount; i++)
                  Positioned(
                    left: i * overlap,
                    child: Container(
                      width: avatarSize,
                      height: avatarSize,
                      decoration: BoxDecoration(
                        color: _avatarBgPalette[i % _avatarBgPalette.length],
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        i < members.length && members[i].fullName.isNotEmpty
                            ? members[i].fullName[0].toUpperCase()
                            : 'Ü',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: _avatarFgPalette[i % _avatarFgPalette.length],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        if (extra > 0) ...[
          const SizedBox(width: 6),
          Text(
            '+$extra',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppColors.textMuted,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ],
    );
  }
}

/// Team Directory Card matching Screen 5.
class TeamCard extends StatelessWidget {
  const TeamCard({super.key, required this.team, required this.onTap});

  final ClubTeam team;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return Material(
      color: colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.0),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16.0),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: [
              TeamCategoryIconBox(category: team.category),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      team.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${team.memberCount} üye',
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    StackedMemberAvatars(
                      members: team.members,
                      totalMemberCount: team.memberCount,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              TeamProgressRing(
                percent: team.progressPercent,
                color: AppColors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Member row widget displayed inside Team Detail (Screen 7).
class TeamMemberTile extends StatelessWidget {
  const TeamMemberTile({
    super.key,
    required this.member,
    required this.onMessageTap,
    required this.onMenuAction,
  });

  final TeamMember member;
  final VoidCallback onMessageTap;
  final ValueChanged<String> onMenuAction;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final initial = member.fullName.isNotEmpty
        ? member.fullName[0].toUpperCase()
        : 'Ü';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          CircleAvatar(
            radius: 21,
            backgroundColor: member.isLead
                ? AppColors.primaryLight
                : AppColors.divider,
            child: Text(
              initial,
              style: textTheme.titleSmall?.copyWith(
                color: member.isLead
                    ? AppColors.primaryDark
                    : AppColors.textBody,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  member.fullName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        member.isLead
                            ? '👑 ${member.roleTitle}'
                            : member.roleTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: member.isLead
                              ? AppColors.primary
                              : AppColors.textMuted,
                          fontWeight: member.isLead
                              ? FontWeight.w600
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            key: Key('member_message_${member.id}'),
            tooltip: 'E-postayı kopyala',
            icon: const Icon(
              LucideIcons.mail,
              size: 18,
              color: AppColors.textMuted,
            ),
            onPressed: onMessageTap,
          ),
          PopupMenuButton<String>(
            key: Key('member_menu_${member.id}'),
            icon: const Icon(
              LucideIcons.ellipsis,
              size: 18,
              color: AppColors.textMuted,
            ),
            tooltip: 'Üye işlemleri',
            onSelected: onMenuAction,
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'profile', child: Text('Profili Görüntüle')),
            ],
          ),
        ],
      ),
    );
  }
}
