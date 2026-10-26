import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/database/app_database.dart';
import '../../../core/providers/feature_providers.dart';

class TaskEditDialog extends ConsumerStatefulWidget {
  final Task? existingTask;
  final String? defaultStatus;

  const TaskEditDialog({super.key, this.existingTask, this.defaultStatus});

  @override
  ConsumerState<TaskEditDialog> createState() => _TaskEditDialogState();
}

class _TaskEditDialogState extends ConsumerState<TaskEditDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descController;

  String? _assignedTo;
  DateTime? _dueDate;
  String _priority = 'medium';
  String _status = 'todo';

  @override
  void initState() {
    super.initState();
    final t = widget.existingTask;
    _titleController = TextEditingController(text: t?.title ?? '');
    _descController = TextEditingController(text: t?.description ?? '');
    _assignedTo = t?.assignedTo ?? ref.read(activeMemberProvider);
    _dueDate = t?.dueDate ?? DateTime.now().add(const Duration(days: 3));
    _priority = t?.priority ?? 'medium';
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
                      isEditing ? 'Edit Band Task' : 'Assign New Band Task',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: AppColors.textMuted),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(labelText: 'Task Title *'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter a title' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descController,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Description / Instructions'),
                ),
                const SizedBox(height: 12),
                // Assign to Band Member
                membersAsync.when(
                  data: (members) {
                    return DropdownButtonFormField<String>(
                      initialValue: members.any((m) => m.name == _assignedTo) ? _assignedTo : members.firstOrNull?.name,
                      decoration: const InputDecoration(labelText: 'Assign To Band Member'),
                      items: members.map((m) {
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
                      }).toList(),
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
                          if (val != null) setState(() => _priority = val);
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

                          if (isEditing) {
                            await repo.updateTask(
                              widget.existingTask!.toCompanion(true).copyWith(
                                title: Value(_titleController.text.trim()),
                                description: Value(_descController.text.trim()),
                                assignedTo: Value(_assignedTo),
                                dueDate: Value(_dueDate),
                                priority: Value(_priority),
                                status: Value(_status),
                              ),
                            );
                          } else {
                            final taskId = await repo.addTask(
                              title: _titleController.text.trim(),
                              description: _descController.text.trim(),
                              assignedTo: _assignedTo,
                              dueDate: _dueDate,
                              priority: _priority,
                              status: _status,
                            );

                            // Schedule task reminder notification
                            final notifications = ref.read(notificationServiceProvider);
                            await notifications.showTaskReminderNotification(
                              id: taskId.hashCode,
                              taskId: taskId,
                              title: _titleController.text.trim(),
                              assignedTo: _assignedTo ?? 'Band Member',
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
