import 'package:flutter/foundation.dart';

import '../../../core/constants/app_colors.dart';

/// Represents a member belonging to a [ClubTeam].
@immutable
class TeamMember {
  const TeamMember({
    required this.id,
    required this.fullName,
    required this.roleTitle,
    this.isLead = false,
    this.email = '',
    this.avatarUrl,
  });

  final String id;
  final String fullName;
  final String roleTitle;
  final bool isLead;
  final String email;
  final String? avatarUrl;

  factory TeamMember.fromJson(Map<String, dynamic> json) {
    return TeamMember(
      id: json['id'] as String,
      fullName: json['fullName'] as String,
      roleTitle: json['roleTitle'] as String? ?? 'Üye',
      isLead: json['isLead'] as bool? ?? false,
      email: json['email'] as String? ?? '',
      avatarUrl: json['avatarUrl'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'fullName': fullName,
        'roleTitle': roleTitle,
        'isLead': isLead,
        'email': email,
        'avatarUrl': avatarUrl,
      };
}

/// Represents a club department / team (Screens 5 & 7).
@immutable
class ClubTeam {
  const ClubTeam({
    required this.id,
    required this.name,
    required this.category,
    required this.memberCount,
    required this.progressPercent,
    required this.description,
    required this.members,
  });

  final String id;
  final String name;
  final TeamCategory category;
  final int memberCount;
  final int progressPercent;
  final String description;
  final List<TeamMember> members;

  double get progressFraction => (progressPercent.clamp(0, 100)) / 100.0;

  /// Number of extra members beyond the 4 visible stacked avatars.
  int get extraMembersCount => (memberCount - 4).clamp(0, 999);

  ClubTeam copyWith({
    String? id,
    String? name,
    TeamCategory? category,
    int? memberCount,
    int? progressPercent,
    String? description,
    List<TeamMember>? members,
  }) {
    return ClubTeam(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      memberCount: memberCount ?? this.memberCount,
      progressPercent: progressPercent ?? this.progressPercent,
      description: description ?? this.description,
      members: members ?? this.members,
    );
  }

  factory ClubTeam.fromJson(Map<String, dynamic> json) {
    return ClubTeam(
      id: json['id'] as String,
      name: json['name'] as String,
      category: TeamCategory.values.firstWhere(
        (e) => e.name == json['category'],
        orElse: () => TeamCategory.software,
      ),
      memberCount: json['memberCount'] as int? ?? 0,
      progressPercent: json['progressPercent'] as int? ?? 0,
      description: json['description'] as String? ?? '',
      members: (json['members'] as List<dynamic>? ?? const [])
          .map((e) => TeamMember.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category.name,
        'memberCount': memberCount,
        'progressPercent': progressPercent,
        'description': description,
        'members': members.map((e) => e.toJson()).toList(),
      };
}
