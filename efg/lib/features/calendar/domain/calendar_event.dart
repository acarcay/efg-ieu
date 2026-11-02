import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

/// Visual accent type for a calendar event indicator dot & stripe.
enum EventAccent {
  orange(AppColors.medium, AppColors.mediumBg),
  blue(AppColors.primary, AppColors.primaryLight),
  green(AppColors.low, AppColors.lowBg),
  red(AppColors.high, AppColors.highBg);

  const EventAccent(this.color, this.backgroundColor);

  final Color color;
  final Color backgroundColor;
}

/// View mode for the Calendar screen header toggle buttons.
enum CalendarViewMode { month, week, list }

/// Represents a scheduled club event or deadline on the Calendar (Screen 10).
@immutable
class CalendarEvent {
  const CalendarEvent({
    required this.id,
    required this.title,
    required this.date,
    required this.timeLabel,
    required this.subtitle,
    this.accent = EventAccent.orange,
  });

  final String id;
  final String title;
  final DateTime date;

  /// E.g. "18:00 - 20:00" or "Tüm gün".
  final String timeLabel;

  /// Location or category label, e.g. "A Blok Konferans Salonu" or "Sponsorluk".
  final String subtitle;

  final EventAccent accent;

  DateTime get dateOnly => DateTime(date.year, date.month, date.day);

  factory CalendarEvent.fromJson(Map<String, dynamic> json) {
    return CalendarEvent(
      id: json['id'] as String,
      title: json['title'] as String,
      date: DateTime.parse(json['date'] as String),
      timeLabel: json['timeLabel'] as String? ?? 'Tüm gün',
      subtitle: json['subtitle'] as String? ?? '',
      accent: EventAccent.values.firstWhere(
        (e) => e.name == json['accent'],
        orElse: () => EventAccent.orange,
      ),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'date': date.toIso8601String(),
        'timeLabel': timeLabel,
        'subtitle': subtitle,
        'accent': accent.name,
      };
}

