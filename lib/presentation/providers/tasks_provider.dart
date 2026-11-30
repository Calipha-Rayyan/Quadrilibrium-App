import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/task_model.dart';
import '../../data/sample_data.dart';

/// Centralized in-memory Riverpod Notifier for academic tasks.
/// All task additions, edits, toggles, favourites, and deletions flow through
/// this single class so every watching screen updates automatically.
class TasksNotifier extends Notifier<List<TaskModel>> {
  int _nextId = 5;

  @override
  List<TaskModel> build() => SampleData.initialTasks();

  /// Adds a new task with a unique ID and returns the created task.
  TaskModel addTask({
    required String title,
    required TaskType type,
    required String deadlineLabel,
    required int durationMinutes,
    String description = '',
  }) {
    final task = TaskModel(
      id: 'task-${_nextId++}',
      title: title.trim(),
      type: type,
      deadlineLabel: deadlineLabel.trim(),
      durationMinutes: durationMinutes > 0 ? durationMinutes : 30,
      description: description.trim(),
    );
    state = [task, ...state];
    return task;
  }

  /// Updates an existing task by [id].
  void updateTask({
    required String id,
    required String title,
    required TaskType type,
    required String deadlineLabel,
    required int durationMinutes,
    String description = '',
  }) {
    state = [
      for (final t in state)
        if (t.id == id)
          t.copyWith(
            title: title.trim(),
            type: type,
            deadlineLabel: deadlineLabel.trim(),
            durationMinutes: durationMinutes > 0 ? durationMinutes : 30,
            description: description.trim(),
          )
        else
          t,
    ];
  }

  /// Toggles completion status for the task with [id].
  void toggleTask(String id) {
    state = [
      for (final t in state)
        if (t.id == id) t.copyWith(isCompleted: !t.isCompleted) else t,
    ];
  }

  /// Toggles favourite status for the task with [id].
  void toggleFavourite(String id) {
    state = [
      for (final t in state)
        if (t.id == id) t.copyWith(isFavourite: !t.isFavourite) else t,
    ];
  }

  /// Removes the task with [id] from the shared list.
  void removeTask(String id) {
    state = state.where((t) => t.id != id).toList();
  }

  /// Restores a previously deleted task (used for Undo SnackBarAction).
  void restoreTask(TaskModel task, {int? index}) {
    if (state.any((t) => t.id == task.id)) return;
    final next = [...state];
    if (index != null && index >= 0 && index <= next.length) {
      next.insert(index, task);
    } else {
      next.insert(0, task);
    }
    state = next;
  }

  /// Clears all tasks (used by Reset All Progress).
  void resetAll() {
    state = const [];
  }
}

/// Shared Riverpod provider for the centralized task list.
final tasksProvider = NotifierProvider<TasksNotifier, List<TaskModel>>(
  TasksNotifier.new,
);

/// Manages the active [ThemeMode] (Midnight Aurora dark vs. Porcelain Plum light).
class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.dark;

  void toggleDarkLight(bool isDark) {
    state = isDark ? ThemeMode.dark : ThemeMode.light;
  }

  void setThemeMode(ThemeMode mode) {
    state = mode;
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);
