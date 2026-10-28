import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/database/app_database.dart';
import '../../../core/providers/feature_providers.dart';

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

  @override
  ConsumerState<TaskEditDialog> createState() => _TaskEditDialogState();
}

class _TaskEditDialogState extends ConsumerState<TaskEditDialog> {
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

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingTask != null;
    final membersAsync = ref.watch(bandMembersStreamProvider);

    return Dialog(
      child: Container(
        padding: const EdgeInsets.all(20),
        constraints: const BoxConstraints(maxWidth: 480),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      isEditing ? 'Edit Task' : 'New Task',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: AppColors.textMuted),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Action Required (Band Alert) Toggle Banner
                InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () {
                    setState(() {
                      _isActionRequired = !_isActionRequired;
                      if (_isActionRequired) {
                        _priority = 'urgent';
                        _dueDate ??= DateTime.now().add(const Duration(days: 1));
                      } else {
                        _priority = 'medium';
                      }
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: _isActionRequired ? AppColors.error.withValues(alpha: 0.12) : AppColors.surfaceLight,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: _isActionRequired ? AppColors.error : AppColors.border,
                        width: _isActionRequired ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: (_isActionRequired ? AppColors.error : AppColors.textMuted).withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.bolt,
                            size: 16,
                            color: _isActionRequired ? AppColors.error : AppColors.textMuted,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Action Required (Band Alert)',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                  color: _isActionRequired ? AppColors.error : AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                _isActionRequired
                                    ? 'Urgent • Surfaces as top alert banner for band'
                                    : 'Toggle to flag as urgent action for the band',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: _isActionRequired ? AppColors.error : AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: _isActionRequired,
                          activeThumbColor: AppColors.error,
                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          onChanged: (val) {
                            setState(() {
                              _isActionRequired = val;
                              if (val) {
                                _priority = 'urgent';
                                _dueDate ??= DateTime.now().add(const Duration(days: 1));
                              } else {
                                _priority = 'medium';
                              }
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(labelText: 'Title'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter title' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descController,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Description'),
                ),
                const SizedBox(height: 12),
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
                      decoration: const InputDecoration(labelText: 'Assignee'),
                      items: [
                        DropdownMenuItem(
                          value: 'Whole Band',
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(3),
                                decoration: BoxDecoration(
                                  color: AppColors.secondary.withValues(alpha: 0.2),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.groups, size: 14, color: AppColors.secondary),
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'Whole Band (All Members)',
                                style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.secondary),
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
                                  radius: 10,
                                  backgroundColor: Color(m.avatarColorValue),
                                  child: Text(m.name[0], style: const TextStyle(fontSize: 10, color: Colors.white)),
                                ),
                                const SizedBox(width: 8),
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
                const SizedBox(height: 12),
                // Priority & Status
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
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
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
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
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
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
                      suffixIcon: Icon(Icons.event, size: 18),
                    ),
                    child: Text(_dueDate != null ? DateFormat('EEEE, d MMM yyyy').format(_dueDate!) : 'No deadline'),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    if (isEditing) ...[
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(foregroundColor: AppColors.error),
                        onPressed: () async {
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
                            if (context.mounted) Navigator.pop(context);
                          }
                        },
                        child: const Text('Delete'),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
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

                          if (isEditing) {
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

                          if (context.mounted) {
                            Navigator.pop(context);
                          }
                        },
                        child: Text(isEditing ? 'Save Changes' : 'Create Task'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
