import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../app/spacing.dart';
import '../../../app/theme_tokens.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../core/utils/input_validators.dart';
import '../../../data/models/task_model.dart';
import '../../providers/tasks_provider.dart';
import '../../widgets/app_header.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/aurora_scaffold.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/secondary_button.dart';

/// Screen 13 — New Task / Edit Task form backed by [tasksProvider].
class NewTaskScreen extends ConsumerStatefulWidget {
  const NewTaskScreen({super.key, this.taskId});

  final String? taskId;

  @override
  ConsumerState<NewTaskScreen> createState() => _NewTaskScreenState();
}

class _NewTaskScreenState extends ConsumerState<NewTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _deadlineController = TextEditingController(
    text: DateTimeUtils.formatShortDate(
      DateTime.now().add(const Duration(days: 3)),
      includeYear: true,
    ),
  );
  final _durationController = TextEditingController(text: '30');
  final _descriptionController = TextEditingController();
  TaskType _selectedType = TaskType.quiz;
  bool _initializedFromTask = false;

  bool get _isEditing => widget.taskId != null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initializedFromTask || widget.taskId == null) return;
    _initializedFromTask = true;
    final tasks = ref.read(tasksProvider);
    for (final t in tasks) {
      if (t.id == widget.taskId) {
        _titleController.text = t.title;
        _deadlineController.text = t.deadlineLabel;
        _durationController.text = '${t.durationMinutes}';
        _descriptionController.text = t.description;
        _selectedType = t.type;
        break;
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _deadlineController.dispose();
    _durationController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDeadline() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 3)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && mounted) {
      setState(() {
        _deadlineController.text = DateTimeUtils.formatShortDate(
          picked,
          includeYear: true,
        );
      });
    }
  }

  String? _validateDuration(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    final parsed = int.tryParse(trimmed);
    if (parsed == null || parsed <= 0) {
      return 'Enter a valid positive number of minutes.';
    }
    return null;
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final title = _titleController.text.trim();
    final deadline = _deadlineController.text.trim();
    final description = _descriptionController.text.trim();
    final minutes = int.tryParse(_durationController.text.trim()) ?? 30;
    final safeMinutes = minutes > 0 ? minutes : 30;

    final notifier = ref.read(tasksProvider.notifier);
    if (_isEditing) {
      notifier.updateTask(
        id: widget.taskId!,
        title: title,
        type: _selectedType,
        deadlineLabel: deadline,
        durationMinutes: safeMinutes,
        description: description,
      );
    } else {
      notifier.addTask(
        title: title,
        type: _selectedType,
        deadlineLabel: deadline,
        durationMinutes: safeMinutes,
        description: description,
      );
    }

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Saved')));
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return AuroraScaffold(
      auroraColor: AppColors.academics,
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: Gap.l),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppHeader(
                title: _isEditing ? 'Edit Task' : 'New Task',
                subtitle: _isEditing
                    ? 'Update task details'
                    : 'Add to your schedule',
                titleColor: AppColors.academics,
              ),
              const SizedBox(height: Gap.l),
              AppTextField(
                label: 'Task name',
                controller: _titleController,
                hintText: 'DSA Quiz 3',
                textInputAction: TextInputAction.next,
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Please enter a title'
                    : null,
              ),
              const SizedBox(height: Gap.m),
              Text(
                'Task type',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: Gap.s),
              Wrap(
                spacing: Gap.s,
                runSpacing: Gap.s,
                children: TaskType.values.map((type) {
                  final selected = type == _selectedType;
                  return ChoiceChip(
                    label: Text(type.label),
                    selected: selected,
                    showCheckmark: true,
                    checkmarkColor: AppColors.academics,
                    selectedColor: AppColors.academics.withValues(alpha: 0.2),
                    backgroundColor: isDark
                        ? AppColors.surfaceCard
                        : theme.colorScheme.surfaceContainerHighest,
                    side: BorderSide(
                      color: selected
                          ? AppColors.academics
                          : theme.colorScheme.outline,
                    ),
                    labelStyle: TextStyle(
                      color: selected
                          ? AppColors.academics
                          : theme.colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                    onSelected: (_) => setState(() => _selectedType = type),
                  );
                }).toList(),
              ),
              const SizedBox(height: Gap.m),
              AppTextField(
                label: 'Deadline',
                controller: _deadlineController,
                readOnly: true,
                onTap: _pickDeadline,
                suffixIcon: Icon(
                  LucideIcons.calendar,
                  size: 18,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                validator: (v) =>
                    InputValidators.requiredField(v, label: 'Deadline'),
              ),
              const SizedBox(height: Gap.m),
              AppTextField(
                label: 'Duration in minutes (optional)',
                controller: _durationController,
                hintText: '30',
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                validator: _validateDuration,
              ),
              const SizedBox(height: Gap.m),
              AppTextField(
                label: 'Notes (optional)',
                controller: _descriptionController,
                hintText: 'Chapters 1–4, review lecture slides',
                maxLines: 3,
                textInputAction: TextInputAction.done,
              ),
              const SizedBox(height: Gap.l),
              PrimaryButton(
                label: 'Save',
                backgroundColor: AppColors.academics,
                onPressed: _save,
              ),
              const SizedBox(height: Gap.s),
              SecondaryButton(label: 'Discard', onPressed: () => context.pop()),
            ],
          ),
        ),
      ),
    );
  }
}
