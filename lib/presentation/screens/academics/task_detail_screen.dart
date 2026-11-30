import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../app/route_names.dart';
import '../../../app/spacing.dart';
import '../../../app/theme_tokens.dart';
import '../../../data/models/task_model.dart';
import '../../providers/tasks_provider.dart';
import '../../widgets/app_header.dart';
import '../../widgets/aurora_scaffold.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/secondary_button.dart';

/// Task Detail screen — displays a single task looked up by [taskId] from
/// [tasksProvider], with toggle complete, favourite, edit, and delete with
/// confirmation dialog.
class TaskDetailScreen extends ConsumerWidget {
  const TaskDetailScreen({super.key, required this.taskId});

  final String taskId;

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    TaskModel task,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Delete this item?'),
        content: Text('Remove "${task.title}" from your task list?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      context.pop();
      ref.read(tasksProvider.notifier).removeTask(task.id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(tasksProvider);
    TaskModel? task;
    for (final t in tasks) {
      if (t.id == taskId) {
        task = t;
        break;
      }
    }

    if (task == null) {
      return AuroraScaffold(
        auroraColor: AppColors.academics,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AppHeader(
              title: 'Task Detail',
              subtitle: 'Unable to locate item',
              titleColor: AppColors.academics,
            ),
            const Spacer(),
            const EmptyState(
              icon: LucideIcons.searchX,
              title: 'Task not found',
              message:
                  'This task may have been deleted or the link is no longer valid.',
              accentColor: AppColors.academics,
            ),
            const SizedBox(height: Gap.l),
            SecondaryButton(
              label: 'Back to Home',
              onPressed: () => context.go(RouteNames.home),
            ),
            const Spacer(),
          ],
        ),
      );
    }

    final currentTask = task;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardBg = isDark
        ? AppColors.surfaceCard
        : theme.colorScheme.surfaceContainerHighest;
    final borderColor = isDark ? AppColors.border : theme.colorScheme.outline;

    return AuroraScaffold(
      auroraColor: AppColors.academics,
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: Gap.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppHeader(
              title: currentTask.title,
              subtitle:
                  '${currentTask.type.label} · ${currentTask.deadlineLabel}',
              titleColor: AppColors.academics,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: currentTask.isFavourite
                        ? 'Remove from favourites'
                        : 'Add to favourites',
                    onPressed: () => ref
                        .read(tasksProvider.notifier)
                        .toggleFavourite(currentTask.id),
                    icon: Icon(
                      LucideIcons.star,
                      color: currentTask.isFavourite
                          ? AppColors.achievementGold
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Edit task',
                    onPressed: () =>
                        context.push(RouteNames.editTaskPath(currentTask.id)),
                    icon: Icon(
                      LucideIcons.pencil,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Delete task',
                    onPressed: () => _confirmDelete(context, ref, currentTask),
                    icon: const Icon(
                      LucideIcons.trash2,
                      color: AppColors.danger,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: Gap.m),
            Wrap(
              spacing: Gap.s,
              runSpacing: Gap.s,
              children: [
                _StatusChip(
                  icon: currentTask.isCompleted
                      ? LucideIcons.circleCheck
                      : LucideIcons.clock,
                  label: currentTask.isCompleted ? 'Completed' : 'In Progress',
                  color: currentTask.isCompleted
                      ? AppColors.success
                      : AppColors.academics,
                ),
                if (currentTask.isFavourite)
                  const _StatusChip(
                    icon: LucideIcons.star,
                    label: 'Favourite',
                    color: AppColors.achievementGold,
                  ),
              ],
            ),
            const SizedBox(height: Gap.l),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(Gap.m),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(AppRadii.lg),
                border: Border.all(color: borderColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _DetailRow(label: 'Category', value: currentTask.type.label),
                  const Divider(height: Gap.l),
                  _DetailRow(
                    label: 'Deadline',
                    value: currentTask.deadlineLabel,
                  ),
                  const Divider(height: Gap.l),
                  _DetailRow(
                    label: 'Estimated Duration',
                    value: currentTask.durationLabel,
                  ),
                ],
              ),
            ),
            const SizedBox(height: Gap.m),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(Gap.m),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(AppRadii.lg),
                border: Border.all(color: borderColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Notes', style: theme.textTheme.titleMedium),
                  const SizedBox(height: Gap.s),
                  Text(
                    currentTask.description.isEmpty
                        ? 'No additional notes provided.'
                        : currentTask.description,
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            const SizedBox(height: Gap.l),
            PrimaryButton(
              label: currentTask.isCompleted
                  ? 'Mark as In Progress'
                  : 'Mark as Completed',
              backgroundColor: currentTask.isCompleted
                  ? AppColors.surfaceElevated
                  : AppColors.academics,
              foregroundColor: currentTask.isCompleted
                  ? AppColors.textPrimary
                  : AppColors.background,
              onPressed: () =>
                  ref.read(tasksProvider.notifier).toggleTask(currentTask.id),
            ),
            const SizedBox(height: Gap.s),
            SecondaryButton(
              label: 'Edit Task',
              onPressed: () =>
                  context.push(RouteNames.editTaskPath(currentTask.id)),
            ),
            const SizedBox(height: Gap.s),
            SecondaryButton(
              label: 'Delete Task',
              borderColor: AppColors.danger,
              foregroundColor: AppColors.danger,
              onPressed: () => _confirmDelete(context, ref, currentTask),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(AppRadii.pill),
        border: Border.all(color: color.withValues(alpha: 0.6)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: theme.textTheme.bodyMedium),
        const SizedBox(width: Gap.m),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: theme.textTheme.titleMedium,
          ),
        ),
      ],
    );
  }
}
