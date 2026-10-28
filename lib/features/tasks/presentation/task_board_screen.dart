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
        title: const Text('Tasks'),
        actions: [
          IconButton(
            tooltip: 'New Action Required Alert',
            icon: const Icon(Icons.bolt, color: AppColors.error),
            onPressed: () {
              showDialog(
                context: context,
                builder: (_) => const TaskEditDialog(isActionRequiredDefault: true),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showDialog(
            context: context,
            builder: (_) => TaskEditDialog(
              defaultStatus: _selectedStatus != 'all' ? _selectedStatus : 'todo',
            ),
          );
        },
        child: const Icon(Icons.add, size: 24),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Status Filter Pills
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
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

          // 2. Member Filter Chips
          membersAsync.when(
            data: (members) {
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Row(
                  children: [
                    _buildMemberChip('All', null, null),
                    const SizedBox(width: 6),
                    _buildMemberChip('Whole Band', 'Whole Band', AppColors.secondary, icon: Icons.groups),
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

          // 3. Task List (Active Tasks First, Completed Tasks at Bottom)
          Expanded(
            child: tasksAsync.when(
              data: (allTasks) {
                final filtered = allTasks.where((t) {
                  if (_selectedStatus != 'all' && t.status != _selectedStatus) return false;
                  if (_selectedMember != null) {
                    final assigned = t.assignedTo ?? '';
                    final isWholeBand = assigned.toLowerCase().contains('whole band') || assigned.toLowerCase() == 'band';
                    if (_selectedMember == 'Whole Band') {
                      if (!isWholeBand) return false;
                    } else {
                      if (assigned != _selectedMember && !isWholeBand) return false;
                    }
                  }
                  return true;
                }).toList();

                // Sort: active tasks first, completed tasks at the bottom
                filtered.sort((a, b) {
                  final aDone = a.status == 'done';
                  final bDone = b.status == 'done';
                  if (aDone != bDone) return aDone ? 1 : -1;

                  final prioMap = {'urgent': 0, 'high': 1, 'medium': 2, 'low': 3};
                  final aPrio = prioMap[a.priority.toLowerCase()] ?? 2;
                  final bPrio = prioMap[b.priority.toLowerCase()] ?? 2;
                  if (aPrio != bPrio) return aPrio.compareTo(bPrio);

                  if (a.dueDate != null && b.dueDate != null) {
                    return a.dueDate!.compareTo(b.dueDate!);
                  } else if (a.dueDate != null) {
                    return -1;
                  } else if (b.dueDate != null) {
                    return 1;
                  }
                  return a.updatedAt.compareTo(b.updatedAt);
                });

                if (filtered.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.check_circle_outline, size: 40, color: AppColors.textMuted),
                          SizedBox(height: 10),
                          Text(
                            'No Tasks',
                            style: TextStyle(color: AppColors.textSecondary, fontSize: 14, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                // Check where completed tasks begin to insert a divider if in 'all' view
                final activeCount = filtered.where((t) => t.status != 'done').length;

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
                  itemCount: filtered.length + (_selectedStatus == 'all' && activeCount > 0 && activeCount < filtered.length ? 1 : 0),
                  itemBuilder: (context, idx) {
                    if (_selectedStatus == 'all' && activeCount > 0 && activeCount < filtered.length) {
                      if (idx == activeCount) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Row(
                            children: [
                              const Expanded(child: Divider(color: AppColors.border)),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 10),
                                child: Text(
                                  'COMPLETED (${filtered.length - activeCount})',
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textMuted,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                              ),
                              const Expanded(child: Divider(color: AppColors.border)),
                            ],
                          ),
                        );
                      }
                      final taskIndex = idx > activeCount ? idx - 1 : idx;
                      return _buildTaskCard(context, filtered[taskIndex]);
                    }

                    return _buildTaskCard(context, filtered[idx]);
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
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
          padding: const EdgeInsets.symmetric(vertical: 7),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary.withValues(alpha: 0.18) : AppColors.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: isSelected ? AppColors.primary : AppColors.border),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? AppColors.primaryLight : AppColors.textMuted,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              fontSize: 11,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMemberChip(String label, String? memberName, Color? color, {IconData? icon}) {
    final isSelected = _selectedMember == memberName;
    return FilterChip(
      selected: isSelected,
      showCheckmark: false,
      avatar: icon != null
          ? Icon(icon, size: 13, color: isSelected ? Colors.white : (color ?? AppColors.textSecondary))
          : (color != null
              ? CircleAvatar(
                  radius: 7,
                  backgroundColor: color,
                  child: Text(label[0], style: const TextStyle(fontSize: 8, color: Colors.white, fontWeight: FontWeight.bold)),
                )
              : null),
      label: Text(label),
      labelStyle: TextStyle(
        fontSize: 11,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
        color: isSelected ? Colors.white : AppColors.textSecondary,
      ),
      backgroundColor: AppColors.surface,
      selectedColor: color != null ? color.withValues(alpha: 0.25) : AppColors.primary.withValues(alpha: 0.25),
      side: BorderSide(color: isSelected ? (color ?? AppColors.primary) : AppColors.border),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      onSelected: (_) {
        setState(() => _selectedMember = isSelected ? null : memberName);
      },
    );
  }

  Widget _buildTaskCard(BuildContext context, Task task) {
    final isDone = task.status == 'done';
    final isHighOrUrgent = !isDone && (task.priority.toLowerCase() == 'urgent' || task.priority.toLowerCase() == 'high');

    return Card(
      margin: const EdgeInsets.only(bottom: 6),
      color: isHighOrUrgent ? AppColors.error.withValues(alpha: 0.08) : AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: isDone
              ? AppColors.border.withValues(alpha: 0.4)
              : isHighOrUrgent
                  ? AppColors.error
                  : AppColors.border,
          width: isHighOrUrgent ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () {
          showDialog(
            context: context,
            builder: (_) => TaskEditDialog(existingTask: task),
          );
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Checkbox Toggle
              GestureDetector(
                onTap: () async {
                  final repo = ref.read(taskRepositoryProvider);
                  final newStatus = isDone ? 'todo' : 'done';
                  await repo?.updateTaskStatus(task.id, newStatus);
                },
                child: Container(
                  margin: const EdgeInsets.only(right: 10),
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isDone ? AppColors.success : Colors.transparent,
                    border: Border.all(
                      color: isDone
                          ? AppColors.success
                          : isHighOrUrgent
                              ? AppColors.error
                              : AppColors.textMuted,
                      width: 1.8,
                    ),
                  ),
                  child: isDone
                      ? const Icon(Icons.check, size: 13, color: Colors.white)
                      : null,
                ),
              ),

              // Title and badges
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isDone ? AppColors.textMuted : AppColors.textPrimary,
                        decoration: isDone ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (task.assignedTo != null && task.assignedTo!.isNotEmpty)
                          _buildAssigneeBadge(task.assignedTo!),
                        _buildPriorityChip(task.priority),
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

  Widget _buildAssigneeBadge(String name) {
    Color color = AppColors.primary;
    final lower = name.toLowerCase();
    final isWholeBand = lower.contains('whole band') || lower == 'band' || lower == 'all';

    if (isWholeBand) {
      color = AppColors.secondary;
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.groups, size: 11, color: color),
            const SizedBox(width: 4),
            Text(
              'Whole Band',
              style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      );
    }

    if (lower.contains('toby')) {
      color = AppColors.memberToby;
    } else if (lower.contains('zeke')) {
      color = AppColors.memberZeke;
    } else if (lower.contains('taya')) {
      color = AppColors.memberTaya;
    } else if (lower.contains('ewen')) {
      color = AppColors.memberEwen;
    } else if (lower.contains('rhys')) {
      color = AppColors.memberRhys;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 4,
            backgroundColor: color,
          ),
          const SizedBox(width: 4),
          Text(
            name,
            style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildPriorityChip(String priority) {
    Color color;
    final isHighOrUrgent = priority.toLowerCase() == 'urgent' || priority.toLowerCase() == 'high';

    switch (priority.toLowerCase()) {
      case 'urgent':
      case 'high':
        color = AppColors.error;
        break;
      case 'medium':
        color = AppColors.secondary;
        break;
      default:
        color = AppColors.textMuted;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isHighOrUrgent ? 0.18 : 0.12),
        borderRadius: BorderRadius.circular(4),
        border: isHighOrUrgent ? Border.all(color: AppColors.error.withValues(alpha: 0.6), width: 0.8) : null,
      ),
      child: Text(
        priority.toUpperCase(),
        style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: color, letterSpacing: 0.3),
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
      text = 'Tmrw';
    } else if (diff < 0) {
      text = 'Overdue';
    } else {
      text = DateFormat('d MMM').format(due);
    }

    final color = isOverdue ? AppColors.error : AppColors.textMuted;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.calendar_today, size: 10, color: color),
        const SizedBox(width: 3),
        Text(
          text,
          style: TextStyle(
            fontSize: 10,
            color: color,
            fontWeight: isOverdue ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
