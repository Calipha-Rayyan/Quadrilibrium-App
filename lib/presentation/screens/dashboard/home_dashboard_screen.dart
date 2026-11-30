import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../app/route_names.dart';
import '../../../app/spacing.dart';
import '../../../app/theme_tokens.dart';
import '../../../data/models/task_model.dart';
import '../../providers/tasks_provider.dart';
import '../../view_models/app_state.dart';
import '../../widgets/app_bottom_nav.dart';
import '../../widgets/aurora_scaffold.dart';
import '../../widgets/dimension_card.dart';

enum _TaskFilter {
  all('All'),
  active('Active'),
  done('Done'),
  favourites('Favourites');

  const _TaskFilter(this.label);
  final String label;
}

/// Screen 05 — Home Dashboard.
/// Displays "4 DIMENSIONS TRACKED" in the center ring, 2×2 dimension cards,
/// summary bar, and the shared Riverpod task list with search, filter,
/// swipe-to-delete + Undo, and responsive 1/2/3-column grid.
class HomeDashboardScreen extends ConsumerStatefulWidget {
  const HomeDashboardScreen({super.key});

  @override
  ConsumerState<HomeDashboardScreen> createState() =>
      _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends ConsumerState<HomeDashboardScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  _TaskFilter _filter = _TaskFilter.all;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<TaskModel> _applyFilters(List<TaskModel> tasks) {
    final q = _query.trim().toLowerCase();
    return tasks.where((t) {
      final matchesFilter = switch (_filter) {
        _TaskFilter.all => true,
        _TaskFilter.active => !t.isCompleted,
        _TaskFilter.done => t.isCompleted,
        _TaskFilter.favourites => t.isFavourite,
      };
      if (!matchesFilter) return false;
      if (q.isEmpty) return true;
      return t.title.toLowerCase().contains(q) ||
          t.type.label.toLowerCase().contains(q) ||
          t.description.toLowerCase().contains(q);
    }).toList();
  }

  void _deleteWithUndo(TaskModel task, int index) {
    ref.read(tasksProvider.notifier).removeTask(task.id);
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text('Removed "${task.title}"'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            ref
                .read(tasksProvider.notifier)
                .restoreTask(task, index: index);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final tasks = ref.watch(tasksProvider);
    final filteredTasks = _applyFilters(tasks);
    final completedCount = tasks.where((t) => t.isCompleted).length;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardBg = isDark
        ? AppColors.surfaceCard
        : theme.colorScheme.surfaceContainerHighest;
    final borderColor = isDark ? AppColors.border : theme.colorScheme.outline;

    return AuroraScaffold(
      auroraColor: AppColors.brandViolet,
      maxContentWidth: 1120,
      bottomNavigationBar: const AppBottomNav(currentIndex: 0),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add task',
        backgroundColor: AppColors.academics,
        foregroundColor: AppColors.background,
        onPressed: () => context.push(RouteNames.newTask),
        child: const Icon(LucideIcons.plus),
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([
          state.auth,
          state.dashboard,
          state.trophies,
        ]),
        builder: (context, _) {
          final user = state.auth.currentUser;
          final progress = state.dashboard.progress;
          final focusHours = progress.weeklyFocusHours;
          final activityMin = progress.weeklyActivityMinutes;
          final who5 = progress.latestWho5Score;
          final avgSleep = progress.averageSleepHours;
          final trophies = state.trophies.unlockedAchievements.length;

          final periodPrefix = progress.isSampleData
              ? 'Sample week'
              : 'This week';

          return SingleChildScrollView(
            padding: const EdgeInsets.only(top: Gap.m, bottom: 96),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$periodPrefix · ${user.firstName}',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 4),
                Text(
                  'Your dimensions at a glance',
                  style: theme.textTheme.headlineMedium,
                ),
                const SizedBox(height: Gap.l),
                Center(
                  child: Semantics(
                    label:
                        'Four dimensions tracked: Academics, Physical Fitness, Mental Wellbeing, and Sleep',
                    child: SizedBox(
                      width: 210,
                      height: 210,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CustomPaint(
                            size: const Size(210, 210),
                            painter: _FourDimensionsRingPainter(
                              academicsFraction: (focusHours / 12.0).clamp(
                                0.15,
                                1.0,
                              ),
                              fitnessFraction: (activityMin / 300.0).clamp(
                                0.15,
                                1.0,
                              ),
                              mentalFraction: ((who5 ?? 0) / 100.0).clamp(
                                0.15,
                                1.0,
                              ),
                              sleepFraction: ((avgSleep ?? 0) / 8.0).clamp(
                                0.15,
                                1.0,
                              ),
                              trackColor: isDark
                                  ? AppColors.surfaceElevated
                                  : theme.colorScheme.surfaceContainerHigh,
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '4',
                                style: theme.textTheme.displaySmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  height: 1.0,
                                ),
                              ),
                              const SizedBox(height: Gap.s),
                              Text(
                                'DIMENSIONS TRACKED',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  letterSpacing: 1.0,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: Gap.l),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final dimCols = constraints.maxWidth > 900 ? 4 : 2;
                    return GridView(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: dimCols,
                        mainAxisSpacing: Gap.s,
                        crossAxisSpacing: Gap.s,
                        mainAxisExtent: 108,
                      ),
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        DimensionCard(
                          title: 'Academics',
                          metricSubtitle:
                              '${focusHours.toStringAsFixed(1)} h · $completedCount/${tasks.length} tasks',
                          accentColor: AppColors.academics,
                          onTap: () => context.push(RouteNames.academics),
                        ),
                        DimensionCard(
                          title: 'Physical Fitness',
                          metricSubtitle: '$activityMin min activity/week',
                          accentColor: AppColors.physicalFitness,
                          onTap: () => context.push(RouteNames.fitness),
                        ),
                        DimensionCard(
                          title: 'Mental Wellbeing',
                          metricSubtitle: who5 != null
                              ? 'WHO-5 $who5/100'
                              : 'Not assessed',
                          accentColor: AppColors.mentalWellbeing,
                          onTap: () => context.push(RouteNames.mental),
                        ),
                        DimensionCard(
                          title: 'Sleep',
                          metricSubtitle: avgSleep != null
                              ? '${avgSleep.toStringAsFixed(1)} h avg/night'
                              : 'No data yet',
                          accentColor: AppColors.sleep,
                          onTap: () => context.push(RouteNames.sleep),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: Gap.m),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: Gap.m,
                    vertical: Gap.m,
                  ),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(AppRadii.lg),
                    border: Border.all(color: borderColor),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _SummaryStat(
                          value: '${progress.streakDays} days',
                          label: 'Streak',
                        ),
                      ),
                      Expanded(
                        child: _SummaryStat(
                          value: avgSleep != null
                              ? '${avgSleep.toStringAsFixed(1)} h'
                              : '—',
                          label: 'Avg sleep',
                        ),
                      ),
                      Expanded(
                        child: _SummaryStat(
                          value: '$trophies',
                          label: 'Trophies',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: Gap.l),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Upcoming Tasks',
                            style: theme.textTheme.titleLarge,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            tasks.isEmpty
                                ? 'No tasks yet'
                                : '$completedCount of ${tasks.length} completed',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Add task',
                      onPressed: () => context.push(RouteNames.newTask),
                      icon: const Icon(
                        LucideIcons.plus,
                        color: AppColors.academics,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: Gap.s),
                TextField(
                  controller: _searchController,
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: 'Search tasks...',
                    prefixIcon: const Icon(LucideIcons.search, size: 18),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            tooltip: 'Clear search',
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                            icon: const Icon(LucideIcons.x, size: 18),
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: Gap.s),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _TaskFilter.values.map((f) {
                      final selected = f == _filter;
                      return Padding(
                        padding: const EdgeInsets.only(right: Gap.s),
                        child: ChoiceChip(
                          label: Text(f.label),
                          selected: selected,
                          selectedColor: AppColors.academics.withValues(
                            alpha: 0.2,
                          ),
                          onSelected: (_) => setState(() => _filter = f),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: Gap.m),
                if (tasks.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(Gap.l),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(AppRadii.lg),
                      border: Border.all(color: borderColor),
                    ),
                    child: Center(
                      child: Text(
                        'Nothing here yet. Tap + to add one.',
                        style: theme.textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                else if (filteredTasks.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(Gap.l),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(AppRadii.lg),
                      border: Border.all(color: borderColor),
                    ),
                    child: Center(
                      child: Text(
                        'No tasks match your search.',
                        style: theme.textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                else
                  LayoutBuilder(
                    builder: (context, c) {
                      final cols = c.maxWidth > 900
                          ? 3
                          : c.maxWidth > 600
                          ? 2
                          : 1;
                      return GridView.builder(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: cols,
                          mainAxisSpacing: Gap.s,
                          crossAxisSpacing: Gap.s,
                          mainAxisExtent: 104,
                        ),
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: filteredTasks.length,
                        itemBuilder: (context, i) {
                          final task = filteredTasks[i];
                          final originalIndex = tasks.indexWhere(
                            (t) => t.id == task.id,
                          );
                          return Dismissible(
                            key: ValueKey(task.id),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.symmetric(
                                horizontal: Gap.m,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.danger.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(
                                  AppRadii.lg,
                                ),
                                border: Border.all(color: AppColors.danger),
                              ),
                              child: const Icon(
                                LucideIcons.trash2,
                                color: AppColors.danger,
                              ),
                            ),
                            onDismissed: (_) =>
                                _deleteWithUndo(task, originalIndex),
                            child: _HomeTaskCard(
                              task: task,
                              cardBg: cardBg,
                              borderColor: borderColor,
                              onTap: () => context.push(
                                RouteNames.taskDetailPath(task.id),
                              ),
                              onToggleComplete: () => ref
                                  .read(tasksProvider.notifier)
                                  .toggleTask(task.id),
                              onToggleFavourite: () => ref
                                  .read(tasksProvider.notifier)
                                  .toggleFavourite(task.id),
                            ),
                          );
                        },
                      );
                    },
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _HomeTaskCard extends StatelessWidget {
  const _HomeTaskCard({
    required this.task,
    required this.cardBg,
    required this.borderColor,
    required this.onTap,
    required this.onToggleComplete,
    required this.onToggleFavourite,
  });

  final TaskModel task;
  final Color cardBg;
  final Color borderColor;
  final VoidCallback onTap;
  final VoidCallback onToggleComplete;
  final VoidCallback onToggleFavourite;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = task.isCompleted ? AppColors.success : AppColors.academics;
    return Material(
      color: cardBg,
      borderRadius: BorderRadius.circular(AppRadii.lg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: Gap.m,
            vertical: Gap.s,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.lg),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            children: [
              IconButton(
                tooltip: task.isCompleted ? 'Mark incomplete' : 'Mark complete',
                onPressed: onToggleComplete,
                icon: Icon(
                  task.isCompleted
                      ? LucideIcons.circleCheck
                      : LucideIcons.circle,
                  color: accent,
                  size: 22,
                ),
              ),
              const SizedBox(width: Gap.s),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        decoration: task.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${task.type.label} · ${task.deadlineLabel} · ${task.durationLabel}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: task.isFavourite
                    ? 'Remove favourite'
                    : 'Add favourite',
                onPressed: onToggleFavourite,
                icon: Icon(
                  LucideIcons.star,
                  size: 18,
                  color: task.isFavourite
                      ? AppColors.achievementGold
                      : theme.colorScheme.onSurfaceVariant,
                ),
              ),
              Icon(
                LucideIcons.chevronRight,
                size: 18,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryStat extends StatelessWidget {
  const _SummaryStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 2),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _FourDimensionsRingPainter extends CustomPainter {
  const _FourDimensionsRingPainter({
    required this.academicsFraction,
    required this.fitnessFraction,
    required this.mentalFraction,
    required this.sleepFraction,
    required this.trackColor,
  });

  final double academicsFraction;
  final double fitnessFraction;
  final double mentalFraction;
  final double sleepFraction;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 14.0;
    final rect = (Offset.zero & size).deflate(strokeWidth / 2 + 4);
    const gap = 0.22;
    const quadrantSweep = (math.pi / 2) - gap;

    final quadrants = <(double, double, Color)>[
      (-math.pi / 2 + gap / 2, academicsFraction, AppColors.academics),
      (0 + gap / 2, fitnessFraction, AppColors.physicalFitness),
      (math.pi / 2 + gap / 2, mentalFraction, AppColors.mentalWellbeing),
      (math.pi + gap / 2, sleepFraction, AppColors.sleep),
    ];

    for (final (start, fraction, color) in quadrants) {
      final trackPaint = Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(rect, start, quadrantSweep, false, trackPaint);

      final activePaint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        rect,
        start,
        quadrantSweep * fraction.clamp(0.0, 1.0),
        false,
        activePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _FourDimensionsRingPainter oldDelegate) =>
      oldDelegate.academicsFraction != academicsFraction ||
      oldDelegate.fitnessFraction != fitnessFraction ||
      oldDelegate.mentalFraction != mentalFraction ||
      oldDelegate.sleepFraction != sleepFraction ||
      oldDelegate.trackColor != trackColor;
}
