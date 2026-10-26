import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/database/app_database.dart';
import '../../../core/providers/feature_providers.dart';
import 'task_edit_dialog.dart';

class TaskBoardScreen extends ConsumerStatefulWidget {
  const TaskBoardScreen({super.key});

  @override
  ConsumerState<TaskBoardScreen> createState() => _TaskBoardScreenState();
}

class _TaskBoardScreenState extends ConsumerState<TaskBoardScreen> {
  String _selectedStatus = 'all'; // all, todo, in_progress, done
  String? _selectedMember; // null = all

  @override
  Widget build(BuildContext context) {
    final tasksAsync = ref.watch(tasksStreamProvider);
    final membersAsync = ref.watch(bandMembersStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Band Tasks'),
        actions: [
          IconButton(
            icon: const Icon(Icons.sync, size: 20),
            tooltip: 'Reseed Moondyne Tasks',
            onPressed: () async {
              final repo = ref.read(taskRepositoryProvider);
              await repo?.seedInitialTasks();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Moondyne band tasks synchronized.')),
                );
              }
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add, size: 20),
        label: const Text('Add Task', style: TextStyle(fontWeight: FontWeight.bold)),
        onPressed: () {
          showDialog(
            context: context,
            builder: (_) => TaskEditDialog(
              defaultStatus: _selectedStatus != 'all' ? _selectedStatus : 'todo',
            ),
          );
        },
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Sleek Status & Filter Bar
          Container(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
            child: Row(
              children: [
                _buildStatusPill('All', 'all'),
                const SizedBox(width: 6),
                _buildStatusPill('To Do', 'todo'),
                const SizedBox(width: 6),
                _buildStatusPill('In Progress', 'in_progress'),
                const SizedBox(width: 6),
                _buildStatusPill('Done', 'done'),
              ],
            ),
          ),

          // 2. Member Avatar Filter Row
          membersAsync.when(
            data: (members) {
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Row(
                  children: [
                    _buildMemberChip('Everyone', null, null),
                    const SizedBox(width: 6),
                    ...members.map((m) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: _buildMemberChip(m.name, m.name, Color(m.avatarColorValue)),
                      );
                    }),
                  ],
                ),
              );
            },
            loading: () => const SizedBox.shrink(),
            error: (_, _) => const SizedBox.shrink(),
          ),
          const SizedBox(height: 6),

          // 3. Clean Task Cards List
          Expanded(
            child: tasksAsync.when(
              data: (allTasks) {
                final filtered = allTasks.where((t) {
                  if (_selectedStatus != 'all' && t.status != _selectedStatus) return false;
                  if (_selectedMember != null && t.assignedTo != _selectedMember) return false;
                  return true;
                }).toList();

                if (filtered.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.check_circle_outline, size: 44, color: AppColors.textMuted),
                          const SizedBox(height: 12),
                          Text(
                            _selectedStatus == 'done'
                                ? 'No completed tasks yet.'
                                : 'No tasks in this view.',
                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 15, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Tap + Add Task to create an assignment.',
                            style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
                  itemCount: filtered.length,
                  itemBuilder: (context, idx) {
                    final task = filtered[idx];
                    return _buildTaskCard(context, task);
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error loading tasks: $e')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusPill(String label, String value) {
    final isSelected = _selectedStatus == value;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedStatus = value),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary.withValues(alpha: 0.15) : AppColors.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: isSelected ? AppColors.primary : AppColors.border),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? AppColors.primary : AppColors.textMuted,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMemberChip(String label, String? memberName, Color? color) {
    final isSelected = _selectedMember == memberName;
    return FilterChip(
      selected: isSelected,
      showCheckmark: false,
      avatar: color != null
          ? CircleAvatar(
              radius: 8,
              backgroundColor: color,
              child: Text(label[0], style: const TextStyle(fontSize: 8, color: Colors.black87, fontWeight: FontWeight.bold)),
            )
          : null,
      label: Text(label),
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
        color: isSelected ? AppColors.primary : AppColors.textSecondary,
      ),
      backgroundColor: AppColors.surface,
      selectedColor: AppColors.primary.withValues(alpha: 0.15),
      side: BorderSide(color: isSelected ? AppColors.primary : AppColors.border),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      onSelected: (_) {
        setState(() => _selectedMember = isSelected ? null : memberName);
      },
    );
  }

  Widget _buildTaskCard(BuildContext context, Task task) {
    final isDone = task.status == 'done';

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isDone ? AppColors.border.withValues(alpha: 0.5) : AppColors.border,
          width: 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          showDialog(
            context: context,
            builder: (_) => TaskEditDialog(existingTask: task),
          );
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1-Tap Complete Checkbox Circle
              GestureDetector(
                onTap: () async {
                  final repo = ref.read(taskRepositoryProvider);
                  final newStatus = isDone ? 'todo' : 'done';
                  await repo?.updateTaskStatus(task.id, newStatus);
                },
                child: Container(
                  margin: const EdgeInsets.only(top: 2, right: 12),
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isDone ? AppColors.success : Colors.transparent,
                    border: Border.all(
                      color: isDone ? AppColors.success : AppColors.textMuted,
                      width: 2,
                    ),
                  ),
                  child: isDone
                      ? const Icon(Icons.check, size: 14, color: Color(0xFF0E1015))
                      : null,
                ),
              ),

              // Task Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: isDone ? AppColors.textMuted : AppColors.textPrimary,
                        decoration: isDone ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    if (task.description != null && task.description!.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        task.description!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDone ? AppColors.textMuted : AppColors.textSecondary,
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        // Assignee Pill
                        if (task.assignedTo != null && task.assignedTo!.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceLight,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.person_outline, size: 11, color: AppColors.textMuted),
                                const SizedBox(width: 4),
                                Text(
                                  task.assignedTo!,
                                  style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                          ),

                        // Priority Badge
                        _buildPriorityChip(task.priority),

                        // Due Date Badge
                        if (task.dueDate != null)
                          _buildDueDateBadge(task.dueDate!, isDone),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, size: 16, color: AppColors.textMuted),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPriorityChip(String priority) {
    Color color;
    String label = priority.toUpperCase();
    switch (priority.toLowerCase()) {
      case 'urgent':
        color = AppColors.error;
        break;
      case 'high':
        color = const Color(0xFFF97316);
        break;
      case 'medium':
        color = const Color(0xFF60A5FA);
        break;
      default:
        color = AppColors.textMuted;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: color, letterSpacing: 0.3),
      ),
    );
  }

  Widget _buildDueDateBadge(DateTime due, bool isDone) {
    final now = DateTime.now();
    final isOverdue = due.isBefore(DateTime(now.year, now.month, now.day)) && !isDone;
    final diff = due.difference(DateTime(now.year, now.month, now.day)).inDays;

    String text;
    if (diff == 0) {
      text = 'Today';
    } else if (diff == 1) {
      text = 'Tomorrow';
    } else if (diff < 0) {
      text = 'Overdue';
    } else {
      text = DateFormat('d MMM').format(due);
    }

    final color = isOverdue ? AppColors.error : AppColors.textMuted;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.calendar_today, size: 11, color: color),
        const SizedBox(width: 3),
        Text(
          text,
          style: TextStyle(
            fontSize: 11,
            color: color,
            fontWeight: isOverdue ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
