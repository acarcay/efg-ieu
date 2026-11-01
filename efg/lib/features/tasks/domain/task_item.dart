import 'package:flutter/foundation.dart';

import '../../../core/constants/app_colors.dart';

/// Filter categories shared between Home metric cards and the Tasks screen.
enum TaskFilter {
  all('Tümü'),
  active('Aktif Görev'),
  today('Bugün'),
  upcoming('Yaklaşan'),
  overdue('Gecikmiş'),
  completed('Tamamlanan');

  const TaskFilter(this.label);

  final String label;
}

/// Lifecycle state of a club task.
enum TaskStatus {
  todo('Yapılacak'),
  inProgress('Yapılıyor'),
  completed('Tamamlandı');

  const TaskStatus(this.label);

  final String label;
}

/// File attachment metadata associated with a [TaskItem].
@immutable
class TaskAttachment {
  const TaskAttachment({
    required this.id,
    required this.fileName,
    required this.fileSizeLabel,
  });

  final String id;
  final String fileName;
  final String fileSizeLabel;

  bool get isFigma => fileName.toLowerCase().endsWith('.fig');
  bool get isPdf => fileName.toLowerCase().endsWith('.pdf');

  factory TaskAttachment.fromJson(Map<String, dynamic> json) {
    return TaskAttachment(
      id: json['id'] as String,
      fileName: json['fileName'] as String,
      fileSizeLabel: json['fileSizeLabel'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'fileName': fileName,
        'fileSizeLabel': fileSizeLabel,
      };
}

/// Checklist subtask item belonging to a [TaskItem].
@immutable
class SubTaskItem {
  const SubTaskItem({
    required this.id,
    required this.title,
    this.isCompleted = false,
  });

  final String id;
  final String title;
  final bool isCompleted;

  SubTaskItem copyWith({
    String? id,
    String? title,
    bool? isCompleted,
  }) {
    return SubTaskItem(
      id: id ?? this.id,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  factory SubTaskItem.fromJson(Map<String, dynamic> json) {
    return SubTaskItem(
      id: json['id'] as String,
      title: json['title'] as String,
      isCompleted: json['isCompleted'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'isCompleted': isCompleted,
      };
}

/// Default attachments matching Screen 4.
const kDefaultAttachments = <TaskAttachment>[
  TaskAttachment(id: 'att-1', fileName: 'design_v2.fig', fileSizeLabel: '2.4 MB'),
  TaskAttachment(id: 'att-2', fileName: 'requirements.pdf', fileSizeLabel: '1.1 MB'),
];

/// Default subtasks (3 of 5 completed = 60%) matching Screen 4.
const kDefaultSubtasks = <SubTaskItem>[
  SubTaskItem(id: 'sub-1', title: 'UI tasarımını hazırla', isCompleted: true),
  SubTaskItem(id: 'sub-2', title: 'API entegrasyonu', isCompleted: true),
  SubTaskItem(id: 'sub-3', title: 'Frontend geliştirme', isCompleted: false),
  SubTaskItem(id: 'sub-4', title: 'Tasarım incelemesi', isCompleted: true),
  SubTaskItem(id: 'sub-5', title: 'Mobil uyumluluk testi', isCompleted: false),
];

/// Represents a single club task item.
@immutable
class TaskItem {
  const TaskItem({
    required this.id,
    required this.title,
    required this.team,
    required this.priority,
    required this.dueDate,
    this.status = TaskStatus.inProgress,
    this.description =
        'Kulübümüzün etkinlik sayfası için yeni tasarımın frontend geliştirmesi yapılacak. Responsive olmalı ve mobil uyumlu olmalı.',
    this.assigneeName = 'Acar Acay',
    this.assigneeAvatarUrl,
    this.attachments = kDefaultAttachments,
    this.subtasks = kDefaultSubtasks,
  });

  final String id;
  final String title;
  final TeamCategory team;
  final Priority priority;
  final DateTime dueDate;
  final TaskStatus status;
  final String description;
  final String assigneeName;
  final String? assigneeAvatarUrl;
  final List<TaskAttachment> attachments;
  final List<SubTaskItem> subtasks;

  bool get isCompleted => status == TaskStatus.completed;

  int get completedSubtasksCount => subtasks.where((s) => s.isCompleted).length;

  double get subtaskProgress =>
      subtasks.isEmpty ? 0.0 : completedSubtasksCount / subtasks.length;

  int get subtaskProgressPercent => (subtaskProgress * 100).round();

  TaskItem copyWith({
    String? id,
    String? title,
    TeamCategory? team,
    Priority? priority,
    DateTime? dueDate,
    TaskStatus? status,
    String? description,
    String? assigneeName,
    String? assigneeAvatarUrl,
    List<TaskAttachment>? attachments,
    List<SubTaskItem>? subtasks,
  }) {
    return TaskItem(
      id: id ?? this.id,
      title: title ?? this.title,
      team: team ?? this.team,
      priority: priority ?? this.priority,
      dueDate: dueDate ?? this.dueDate,
      status: status ?? this.status,
      description: description ?? this.description,
      assigneeName: assigneeName ?? this.assigneeName,
      assigneeAvatarUrl: assigneeAvatarUrl ?? this.assigneeAvatarUrl,
      attachments: attachments ?? this.attachments,
      subtasks: subtasks ?? this.subtasks,
    );
  }

  factory TaskItem.fromJson(Map<String, dynamic> json) {
    return TaskItem(
      id: json['id'] as String,
      title: json['title'] as String,
      team: TeamCategory.values.firstWhere(
        (e) => e.name == json['team'],
        orElse: () => TeamCategory.software,
      ),
      priority: Priority.values.firstWhere(
        (e) => e.name == json['priority'],
        orElse: () => Priority.medium,
      ),
      dueDate: DateTime.parse(json['dueDate'] as String),
      status: TaskStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => TaskStatus.inProgress,
      ),
      description: json['description'] as String? ?? '',
      assigneeName: json['assigneeName'] as String? ?? 'Acar Acay',
      assigneeAvatarUrl: json['assigneeAvatarUrl'] as String?,
      attachments: (json['attachments'] as List<dynamic>?)
              ?.map((e) => TaskAttachment.fromJson(e as Map<String, dynamic>))
              .toList() ??
          kDefaultAttachments,
      subtasks: (json['subtasks'] as List<dynamic>?)
              ?.map((e) => SubTaskItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          kDefaultSubtasks,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'team': team.name,
        'priority': priority.name,
        'dueDate': dueDate.toIso8601String(),
        'status': status.name,
        'description': description,
        'assigneeName': assigneeName,
        'assigneeAvatarUrl': assigneeAvatarUrl,
        'attachments': attachments.map((e) => e.toJson()).toList(),
        'subtasks': subtasks.map((e) => e.toJson()).toList(),
      };
}
