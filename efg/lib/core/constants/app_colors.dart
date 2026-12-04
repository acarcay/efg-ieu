import 'package:flutter/material.dart';

/// IUE Tech Club design tokens.
abstract final class AppColors {
  // Brand
  static const Color primary = Color(0xFF1E60F3);
  static const Color primaryDark = Color(0xFF0D3BB8);
  static const Color primaryLight = Color(0xFFEAF1FE);

  // Surfaces
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Colors.white;
  static const Color border = Color(0xFFE2E8F0);
  static const Color divider = Color(0xFFF1F5F9);

  // Text
  static const Color textTitle = Color(0xFF0F172A);
  static const Color textBody = Color(0xFF475569);
  static const Color textMuted = Color(0xFF94A3B8);

  // Status / priority
  static const Color high = Color(0xFFEF4444);
  static const Color highBg = Color(0xFFFEF2F2);
  static const Color medium = Color(0xFFF59E0B);
  static const Color mediumBg = Color(0xFFFFFBEB);
  static const Color low = Color(0xFF10B981);
  static const Color lowBg = Color(0xFFECFDF5);
}

/// Accent pair (foreground + tinted background) used for tags & chips.
@immutable
class TagColor {
  const TagColor(this.foreground, this.background);

  final Color foreground;
  final Color background;
}

/// Club team categories with their tag colors.
enum TeamCategory {
  socialMedia('Sosyal Medya', TagColor(Color(0xFFE11D48), Color(0xFFFFE4EA))),
  events('Etkinlik', TagColor(Color(0xFFF59E0B), Color(0xFFFFFBEB))),
  socialProjects('Sosyal Proje', TagColor(Color(0xFF0EA5E9), Color(0xFFE0F2FE))),
  partnerships('İş Birliği', TagColor(Color(0xFF8B5CF6), Color(0xFFF3E8FF))),
  auditBoard('Denetim Kurulu', TagColor(Color(0xFFF97316), Color(0xFFFFF1E8))),
  sponsorship('Sponsorluk ve Finansman', TagColor(Color(0xFF10B981), Color(0xFFECFDF5))),
  software('Yazılım', TagColor(Color(0xFF1E60F3), Color(0xFFEAF1FE))),
  design('Tasarım', TagColor(Color(0xFFF97316), Color(0xFFFFF1E8))),
  humanResources('İnsan Kaynakları', TagColor(Color(0xFF6366F1), Color(0xFFEEF0FF))),
  management('Yönetim', TagColor(Color(0xFF475569), Color(0xFFF1F5F9)));

  const TeamCategory(this.label, this.color);

  final String label;
  final TagColor color;

  /// Active official teams shown in creation dropdowns.
  static const List<TeamCategory> activeClubTeams = [
    socialMedia,
    events,
    socialProjects,
    partnerships,
    auditBoard,
    sponsorship,
    management,
  ];
}

/// Task priority levels with their accent colors.
enum Priority {
  high('Yüksek', TagColor(AppColors.high, AppColors.highBg)),
  medium('Orta', TagColor(AppColors.medium, AppColors.mediumBg)),
  low('Düşük', TagColor(AppColors.low, AppColors.lowBg));

  const Priority(this.label, this.color);

  final String label;
  final TagColor color;
}

