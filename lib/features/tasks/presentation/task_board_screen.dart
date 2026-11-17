import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/database/app_database.dart';
import '../../../core/providers/feature_providers.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/widgets/app_widgets.dart';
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
        leading: const DrawerMenuButton(),
        title: const Text('Tasks'),
        actions: [
          IconButton(
            tooltip: 'New Action Required Alert',
            icon: const Icon(Icons.bolt, color: AppColors.error),
            onPressed: () {
              TaskEditDialog.show(context, isActionRequiredDefault: true);
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          TaskEditDialog.show(
            context,
            defaultStatus: _selectedStatus != 'all' ? _selectedStatus : 'todo',
          );
        },
        child: const Icon(Icons.add, size: 24),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Status Filter Pills
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.sm, AppSpacing.screen, AppSpacing.sm),
            child: Row(
              children: [
                _buildStatusPill('All', 'all'),
                const SizedBox(width: AppSpacing.sm),
                _buildStatusPill('To Do', 'todo'),
                const SizedBox(width: AppSpacing.sm),
                _buildStatusPill('In Progress', 'in_progress'),
                const SizedBox(width: AppSpacing.sm),
                _buildStatusPill('Done', 'done'),
              ],
            ),
          ),

          // 2. Member Filter Chips
          membersAsync.when(
            data: (members) {
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen, vertical: AppSpacing.xs),
                child: Row(
                  children: [
                    _buildMemberChip('All', null, null),
                    const SizedBox(width: AppSpacing.sm),
                    _buildMemberChip('Whole Band', 'Whole Band', AppColors.secondary, icon: Icons.groups),
                    const SizedBox(width: AppSpacing.sm),
                    ...members.map((m) {
                      return Padding(
                        padding: const EdgeInsets.only(right: AppSpacing.sm),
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
          const SizedBox(height: AppSpacing.sm),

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
                    child: EmptyState(
                      icon: Icons.check_circle_outline,
                      title: 'No Tasks',
                      message: 'Nothing matches the current filters. Add a task with the + button.',
                    ),
                  );
                }

                // Check where completed tasks begin to insert a divider if in 'all' view
                final activeCount = filtered.where((t) => t.status != 'done').length;

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.xs, AppSpacing.screen, 96),
                  itemCount: filtered.length + (_selectedStatus == 'all' && activeCount > 0 && activeCount < filtered.length ? 1 : 0),
                  itemBuilder: (context, idx) {
                    if (_selectedStatus == 'all' && activeCount > 0 && activeCount < filtered.length) {
                      if (idx == activeCount) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                          child: Row(
                            children: [
                              const Expanded(child: Divider(color: AppColors.border)),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                                child: Text(
                                  'COMPLETED (${filtered.length - activeCount})',
                                  style: Theme.of(context).textTheme.labelSmall?.copyWith(letterSpacing: 0.8),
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
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: Container(
          constraints: const BoxConstraints(minHeight: kMinTouchTarget),
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md, horizontal: AppSpacing.xs),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary.withValues(alpha: 0.16) : AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            border: Border.all(color: isSelected ? AppColors.primary : AppColors.border),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: isSelected ? AppColors.primaryLight : AppColors.textSecondary,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              fontSize: 13,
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
          ? Icon(icon, size: 16, color: isSelected ? (color ?? AppColors.primaryLight) : (color ?? AppColors.textSecondary))
          : (color != null
              ? CircleAvatar(
                  radius: 9,
                  backgroundColor: color,
                  child: Text(label[0], style: const TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.bold)),
                )
              : null),
      label: Text(label),
      labelStyle: TextStyle(
        fontSize: 13,
        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
        color: isSelected ? (color ?? AppColors.primaryLight) : AppColors.textSecondary,
      ),
      backgroundColor: AppColors.surface,
      selectedColor: (color ?? AppColors.primary).withValues(alpha: 0.16),
      side: BorderSide(color: isSelected ? (color ?? AppColors.primary) : AppColors.border),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
      onSelected: (_) {
        setState(() => _selectedMember = isSelected ? null : memberName);
      },
    );
  }

  Widget _buildTaskCard(BuildContext context, Task task) {
    final isDone = task.status == 'done';
    final isHighOrUrgent = !isDone && (task.priority.toLowerCase() == 'urgent' || task.priority.toLowerCase() == 'high');
    final textTheme = Theme.of(context).textTheme;

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.cardGap),
      color: isHighOrUrgent ? AppColors.error.withValues(alpha: 0.12) : AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.card,
        side: BorderSide(
          color: isDone
              ? AppColors.border.withValues(alpha: 0.4)
              : isHighOrUrgent
                  ? AppColors.error
                  : AppColors.border,
        ),
      ),
      child: InkWell(
        borderRadius: AppRadius.card,
        onTap: () {
          TaskEditDialog.show(context, existingTask: task);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Checkbox Toggle (44px touch target)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () async {
                  final repo = ref.read(taskRepositoryProvider);
                  final newStatus = isDone ? 'todo' : 'done';
                  await repo?.updateTaskStatus(task.id, newStatus);
                },
                child: SizedBox(
                  width: kMinTouchTarget,
                  height: kMinTouchTarget,
                  child: Center(
                    child: Container(
                      width: 22,
                      height: 22,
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
                          ? const Icon(Icons.check, size: 14, color: Colors.white)
                          : null,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),

              // Title and badges
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: isDone ? AppColors.textMuted : AppColors.textPrimary,
                        decoration: isDone ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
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
              const SizedBox(width: AppSpacing.xs),
              const Icon(Icons.chevron_right, size: 20, color: AppColors.textMuted),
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
      return const AppBadge(
        label: 'Whole Band',
        color: AppColors.secondary,
        icon: Icons.groups,
        compact: true,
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

    return AppBadge(label: name, color: color, compact: true);
  }

  Widget _buildPriorityChip(String priority) {
    Color color;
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

    return AppBadge(
      label: priority.toUpperCase(),
      color: color,
      compact: true,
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

    return AppBadge(
      label: text,
      color: color,
      icon: Icons.calendar_today,
      compact: true,
    );
  }
}
