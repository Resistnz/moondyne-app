import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/database/app_database.dart';
import '../../../core/providers/feature_providers.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/widgets/app_widgets.dart';

class TaskEditDialog extends ConsumerStatefulWidget {
  final Task? existingTask;
  final String? defaultStatus;
  final bool isActionRequiredDefault;

  const TaskEditDialog({
    super.key,
    this.existingTask,
    this.defaultStatus,
    this.isActionRequiredDefault = false,
  });

  /// Responsive form entry point: full-screen page with pinned actions on
  /// phones, centred 560px dialog on wider screens (see [AppFormRoute]).
  static Future<void> show(
    BuildContext context, {
    Task? existingTask,
    String? defaultStatus,
    bool isActionRequiredDefault = false,
  }) {
    final formKey = GlobalKey<_TaskEditFormState>();
    final isEditing = existingTask != null;
    return AppFormRoute.show<void>(
      context: context,
      title: isEditing ? 'Edit Task' : 'New Task',
      child: _TaskEditForm(
        key: formKey,
        existingTask: existingTask,
        defaultStatus: defaultStatus,
        isActionRequiredDefault: isActionRequiredDefault,
      ),
      actions: FormActions(
        primaryLabel: isEditing ? 'Save Changes' : 'Create Task',
        primaryIcon: isEditing ? Icons.check : Icons.add,
        onPrimary: () => formKey.currentState?.save(),
        extra: isEditing
            ? OutlinedButton(
                style: OutlinedButton.styleFrom(foregroundColor: AppColors.error),
                onPressed: () => formKey.currentState?.delete(),
                child: const Text('Delete'),
              )
            : null,
      ),
    );
  }

  @override
  ConsumerState<TaskEditDialog> createState() => _TaskEditDialogState();
}

/// Dialog presentation, kept for existing
/// `showDialog(builder: (_) => TaskEditDialog(...))` call sites (e.g. Dashboard).
/// Renders the exact same fields and save/delete logic as [TaskEditDialog.show].
class _TaskEditDialogState extends ConsumerState<TaskEditDialog> {
  final _formKey = GlobalKey<_TaskEditFormState>();

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingTask != null;
    final maxHeight = math.min(760.0, MediaQuery.sizeOf(context).height * 0.86);

    return Dialog(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 560, maxHeight: maxHeight),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      isEditing ? 'Edit Task' : 'New Task',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 22),
                    tooltip: 'Close',
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Flexible(
                child: SingleChildScrollView(
                  child: _TaskEditForm(
                    key: _formKey,
                    existingTask: widget.existingTask,
                    defaultStatus: widget.defaultStatus,
                    isActionRequiredDefault: widget.isActionRequiredDefault,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              FormActions(
                primaryLabel: isEditing ? 'Save Changes' : 'Create Task',
                primaryIcon: isEditing ? Icons.check : Icons.add,
                onPrimary: () => _formKey.currentState?.save(),
                extra: isEditing
                    ? OutlinedButton(
                        style: OutlinedButton.styleFrom(foregroundColor: AppColors.error),
                        onPressed: () => _formKey.currentState?.delete(),
                        child: const Text('Delete'),
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The task form fields + all save/delete logic, shared by the responsive
/// [AppFormRoute] presentation and the legacy dialog presentation.
class _TaskEditForm extends ConsumerStatefulWidget {
  final Task? existingTask;
  final String? defaultStatus;
  final bool isActionRequiredDefault;

  const _TaskEditForm({
    super.key,
    this.existingTask,
    this.defaultStatus,
    this.isActionRequiredDefault = false,
  });

  @override
  ConsumerState<_TaskEditForm> createState() => _TaskEditFormState();
}

class _TaskEditFormState extends ConsumerState<_TaskEditForm> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descController;

  bool _isActionRequired = false;
  String? _assignedTo;
  DateTime? _dueDate;
  String _priority = 'medium';
  String _status = 'todo';

  @override
  void initState() {
    super.initState();
    final t = widget.existingTask;
    _isActionRequired = widget.isActionRequiredDefault ||
        (t != null && (t.priority.toLowerCase() == 'urgent' || t.title.toLowerCase().contains('action required')));
    _titleController = TextEditingController(text: t?.title ?? '');
    _descController = TextEditingController(text: t?.description ?? '');
    _assignedTo = t?.assignedTo ?? (widget.isActionRequiredDefault ? 'Whole Band' : ref.read(activeMemberProvider));
    _dueDate = t?.dueDate ??
        (widget.isActionRequiredDefault
            ? DateTime.now().add(const Duration(days: 1))
            : DateTime.now().add(const Duration(days: 3)));
    _priority = t?.priority ?? (widget.isActionRequiredDefault ? 'urgent' : 'medium');
    _status = t?.status ?? widget.defaultStatus ?? 'todo';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (!_formKey.currentState!.validate()) return;
    final repo = ref.read(taskRepositoryProvider);
    if (repo == null) return;

    String title = _titleController.text.trim();
    if (_isActionRequired && !title.toUpperCase().contains('ACTION REQUIRED')) {
      title = '[ACTION REQUIRED] $title';
    } else if (!_isActionRequired) {
      title = title.replaceAll(RegExp(r'^\[ACTION REQUIRED\]\s*', caseSensitive: false), '');
    }
    final effectivePriority = _isActionRequired ? 'urgent' : _priority;
    final effectiveAssigned = _assignedTo ?? 'Whole Band';

    if (widget.existingTask != null) {
      await repo.updateTask(
        widget.existingTask!.toCompanion(true).copyWith(
          title: Value(title),
          description: Value(_descController.text.trim()),
          assignedTo: Value(effectiveAssigned),
          dueDate: Value(_dueDate),
          priority: Value(effectivePriority),
          status: Value(_status),
        ),
      );
    } else {
      final taskId = await repo.addTask(
        title: title,
        description: _descController.text.trim(),
        assignedTo: effectiveAssigned,
        dueDate: _dueDate,
        priority: effectivePriority,
        status: _status,
      );

      // Schedule task reminder notification
      final notifications = ref.read(notificationServiceProvider);
      await notifications.showTaskReminderNotification(
        id: taskId.hashCode,
        taskId: taskId,
        title: title,
        assignedTo: effectiveAssigned,
        dueStatus: _dueDate != null ? DateFormat('d MMM').format(_dueDate!) : 'Upcoming',
      );
    }

    if (mounted) {
      Navigator.pop(context);
    }
  }

  Future<void> delete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Task?'),
        content: Text('Delete "${widget.existingTask!.title}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final repo = ref.read(taskRepositoryProvider);
      await repo?.deleteTask(widget.existingTask!.id);
      if (mounted) Navigator.pop(context);
    }
  }

  void _setActionRequired(bool val) {
    setState(() {
      _isActionRequired = val;
      if (val) {
        _priority = 'urgent';
        _dueDate ??= DateTime.now().add(const Duration(days: 1));
      } else {
        _priority = 'medium';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final membersAsync = ref.watch(bandMembersStreamProvider);
    final textTheme = Theme.of(context).textTheme;

    final priorityField = DropdownButtonFormField<String>(
      initialValue: _priority,
      decoration: const InputDecoration(labelText: 'Priority'),
      items: const [
        DropdownMenuItem(value: 'low', child: Text('Low')),
        DropdownMenuItem(value: 'medium', child: Text('Medium')),
        DropdownMenuItem(value: 'high', child: Text('High')),
        DropdownMenuItem(value: 'urgent', child: Text('Urgent')),
      ],
      onChanged: (val) {
        if (val != null) {
          setState(() {
            _priority = val;
            _isActionRequired = val == 'urgent';
          });
        }
      },
    );

    final statusField = DropdownButtonFormField<String>(
      initialValue: _status,
      decoration: const InputDecoration(labelText: 'Status'),
      items: const [
        DropdownMenuItem(value: 'todo', child: Text('To Do')),
        DropdownMenuItem(value: 'in_progress', child: Text('In Progress')),
        DropdownMenuItem(value: 'done', child: Text('Done')),
      ],
      onChanged: (val) {
        if (val != null) setState(() => _status = val);
      },
    );

    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Action Required (Band Alert) Toggle Banner
          InkWell(
            borderRadius: AppRadius.field,
            onTap: () => _setActionRequired(!_isActionRequired),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: _isActionRequired ? AppColors.error.withValues(alpha: 0.12) : AppColors.surfaceLight,
                borderRadius: AppRadius.field,
                border: Border.all(
                  color: _isActionRequired ? AppColors.error : AppColors.border,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: (_isActionRequired ? AppColors.error : AppColors.textMuted).withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.bolt,
                      size: 18,
                      color: _isActionRequired ? AppColors.error : AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Action Required (Band Alert)',
                          style: textTheme.titleSmall?.copyWith(
                            color: _isActionRequired ? AppColors.error : AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _isActionRequired
                              ? 'Urgent • Surfaces as top alert banner for band'
                              : 'Toggle to flag as urgent action for the band',
                          style: textTheme.bodySmall?.copyWith(
                            color: _isActionRequired ? AppColors.error : AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: _isActionRequired,
                    activeThumbColor: AppColors.error,
                    onChanged: _setActionRequired,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          TextFormField(
            controller: _titleController,
            decoration: const InputDecoration(labelText: 'Title'),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter title' : null,
          ),
          const SizedBox(height: AppSpacing.lg),
          TextFormField(
            controller: _descController,
            maxLines: 2,
            decoration: const InputDecoration(labelText: 'Description'),
          ),
          const SizedBox(height: AppSpacing.lg),
          // Assign to Band Member or Whole Band
          membersAsync.when(
            data: (members) {
              final memberNames = members.map((m) => m.name).toList();
              String selectedVal = 'Whole Band';
              if (_assignedTo != null && _assignedTo!.isNotEmpty) {
                if (_assignedTo == 'Band' || _assignedTo == 'Whole Band') {
                  selectedVal = 'Whole Band';
                } else if (memberNames.contains(_assignedTo)) {
                  selectedVal = _assignedTo!;
                }
              }

              return DropdownButtonFormField<String>(
                initialValue: selectedVal,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Assignee'),
                items: [
                  DropdownMenuItem(
                    value: 'Whole Band',
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: AppColors.secondary.withValues(alpha: 0.16),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.groups, size: 16, color: AppColors.secondary),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          'Whole Band (All Members)',
                          style: textTheme.titleSmall?.copyWith(color: AppColors.secondary),
                        ),
                      ],
                    ),
                  ),
                  ...members.map((m) {
                    return DropdownMenuItem(
                      value: m.name,
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 12,
                            backgroundColor: Color(m.avatarColorValue),
                            child: Text(
                              m.name[0],
                              style: const TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.w600),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Text('${m.name} (${m.role})'),
                        ],
                      ),
                    );
                  }),
                ],
                onChanged: (val) => setState(() => _assignedTo = val),
              );
            },
            loading: () => const SizedBox.shrink(),
            error: (_, _) => const SizedBox.shrink(),
          ),
          const SizedBox(height: AppSpacing.lg),
          // Priority & Status — single column on phones, side-by-side on wider screens.
          if (isCompactWidth(context)) ...[
            priorityField,
            const SizedBox(height: AppSpacing.lg),
            statusField,
          ] else
            Row(
              children: [
                Expanded(child: priorityField),
                const SizedBox(width: AppSpacing.lg),
                Expanded(child: statusField),
              ],
            ),
          const SizedBox(height: AppSpacing.lg),
          // Due Date
          InkWell(
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _dueDate ?? DateTime.now(),
                firstDate: DateTime.now().subtract(const Duration(days: 30)),
                lastDate: DateTime.now().add(const Duration(days: 365)),
              );
              if (picked != null) setState(() => _dueDate = picked);
            },
            child: InputDecorator(
              decoration: const InputDecoration(
                labelText: 'Due Date',
                suffixIcon: Icon(Icons.event, size: 20),
              ),
              child: Text(
                _dueDate != null ? DateFormat('EEEE, d MMM yyyy').format(_dueDate!) : 'No deadline',
                style: textTheme.bodyMedium,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
