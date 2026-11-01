import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/task_item.dart';

/// Holds the active filter on the Tasks screen (can be set from Home metric cards).
final selectedTaskFilterProvider = NotifierProvider<SelectedTaskFilterNotifier, TaskFilter>(
  SelectedTaskFilterNotifier.new,
);

class SelectedTaskFilterNotifier extends Notifier<TaskFilter> {
  @override
  TaskFilter build() => TaskFilter.all;

  void select(TaskFilter filter) => state = filter;
}

