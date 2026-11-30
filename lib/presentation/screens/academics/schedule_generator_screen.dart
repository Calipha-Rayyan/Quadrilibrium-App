import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../app/route_names.dart';
import '../../../app/spacing.dart';
import '../../../app/theme_tokens.dart';
import '../../providers/tasks_provider.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_header.dart';
import '../../widgets/aurora_scaffold.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/primary_button.dart';

/// Screen 12 — Schedule Generator, backed by the shared [tasksProvider].
class ScheduleGeneratorScreen extends ConsumerWidget {
  const ScheduleGeneratorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(tasksProvider);

    return AuroraScaffold(
      auroraColor: AppColors.academics,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppHeader(
            title: 'Schedule Generator',
            subtitle: tasks.isEmpty
                ? 'Your study plan'
                : 'Your study plan · ${tasks.length} tasks',
            titleColor: AppColors.academics,
          ),
          const SizedBox(height: Gap.m),
          Expanded(
            child: tasks.isEmpty
                ? const Center(
                    child: EmptyState(
                      icon: LucideIcons.calendar,
                      title: 'No tasks scheduled',
                      message:
                          'Add your upcoming quizzes, assignments, or exams to build your study plan.',
                      accentColor: AppColors.academics,
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.only(bottom: Gap.m),
                    itemCount: tasks.length,
                    separatorBuilder: (_, _) => const SizedBox(height: Gap.s),
                    itemBuilder: (context, index) {
                      final task = tasks[index];
                      return AppCard(
                        title: task.title,
                        subtitle:
                            '${task.type.label} · ${task.deadlineLabel}',
                        icon: task.isCompleted
                            ? LucideIcons.check
                            : LucideIcons.calendar,
                        accentColor: task.isCompleted
                            ? AppColors.success
                            : AppColors.academics,
                        showChevron: false,
                        onTap: () =>
                            context.push(RouteNames.taskDetailPath(task.id)),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              task.durationLabel,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: AppColors.academics,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                            const SizedBox(width: Gap.s),
                            IconButton(
                              tooltip: task.isCompleted
                                  ? 'Mark incomplete'
                                  : 'Mark complete',
                              onPressed: () => ref
                                  .read(tasksProvider.notifier)
                                  .toggleTask(task.id),
                              icon: Icon(
                                task.isCompleted
                                    ? LucideIcons.circleCheck
                                    : LucideIcons.circle,
                                size: 18,
                                color: task.isCompleted
                                    ? AppColors.success
                                    : AppColors.textSecondary,
                              ),
                            ),
                            IconButton(
                              tooltip: 'Delete task',
                              onPressed: () {
                                final removed = task;
                                ref
                                    .read(tasksProvider.notifier)
                                    .removeTask(task.id);
                                final messenger = ScaffoldMessenger.of(context);
                                messenger.clearSnackBars();
                                messenger.showSnackBar(
                                  SnackBar(
                                    content: Text('Removed "${task.title}"'),
                                    action: SnackBarAction(
                                      label: 'Undo',
                                      onPressed: () => ref
                                          .read(tasksProvider.notifier)
                                          .restoreTask(removed, index: index),
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(
                                LucideIcons.trash2,
                                size: 18,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
          const SizedBox(height: Gap.s),
          PrimaryButton(
            label: 'Add Task',
            backgroundColor: AppColors.academics,
            onPressed: () => context.push(RouteNames.newTask),
          ),
          const SizedBox(height: Gap.l),
        ],
      ),
    );
  }
}
