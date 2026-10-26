import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/database/app_database.dart';
import '../../../core/providers/feature_providers.dart';
import '../../auth_members/presentation/member_edit_dialog.dart';
import 'task_edit_dialog.dart';

class TaskBoardScreen extends ConsumerStatefulWidget {
  const TaskBoardScreen({super.key});

  @override
  ConsumerState<TaskBoardScreen> createState() => _TaskBoardScreenState();
}

class _TaskBoardScreenState extends ConsumerState<TaskBoardScreen> {
  int _viewMode = 0; // 0: Tasks, 1: Band Members
  String _selectedStatus = 'all'; // all, todo, in_progress, done
  String? _selectedMember; // null = all members

  @override
  Widget build(BuildContext context) {
    final tasksAsync = ref.watch(tasksStreamProvider);
    final membersAsync = ref.watch(bandMembersStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(_viewMode == 0 ? 'Band Tasks' : 'Band Roster'),
        actions: [
          IconButton(
            icon: const Icon(Icons.sync),
            tooltip: 'Reseed Moondyne Data',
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
        label: Text(
          _viewMode == 0 ? 'Add Task' : 'Add Member',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        onPressed: () {
          if (_viewMode == 0) {
            showDialog(
              context: context,
              builder: (_) => TaskEditDialog(
                defaultStatus: _selectedStatus != 'all' ? _selectedStatus : 'todo',
              ),
            );
          } else {
            showDialog(
              context: context,
              builder: (_) => const MemberEditDialog(),
            );
          }
        },
      ),
      body: Column(
        children: [
          // Segmented Switcher: [ Band Tasks ] | [ Band Members ]
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
            child: Row(
              children: [
                Expanded(
                  child: _buildTopTab('Tasks Tracker', 0),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildTopTab('Band Roster', 1),
                ),
              ],
            ),
          ),

          if (_viewMode == 0) ...[
            // Member Filter Chips
            membersAsync.when(
              data: (members) {
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                  child: Row(
                    children: [
                      _buildMemberFilterChip('All', _selectedMember == null, () {
                        setState(() => _selectedMember = null);
                      }),
                      const SizedBox(width: 6),
                      ...members.map((m) {
                        final isSelected = _selectedMember == m.name;
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: _buildMemberFilterChip(m.name, isSelected, () {
                            setState(() => _selectedMember = isSelected ? null : m.name);
                          }, avatarColor: Color(m.avatarColorValue)),
                        );
                      }),
                    ],
                  ),
                );
              },
              loading: () => const SizedBox.shrink(),
              error: (_, _) => const SizedBox.shrink(),
            ),

            // Status Filter Tabs
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: [
                  _buildStatusTab('All', 'all'),
                  const SizedBox(width: 6),
                  _buildStatusTab('To Do', 'todo'),
                  const SizedBox(width: 6),
                  _buildStatusTab('In Progress', 'in_progress'),
                  const SizedBox(width: 6),
                  _buildStatusTab('Done', 'done'),
                ],
              ),
            ),
            const SizedBox(height: 4),

            // Tasks List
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
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.checklist, size: 40, color: AppColors.textMuted),
                          const SizedBox(height: 12),
                          const Text(
                            'No tasks in this category.',
                            style: TextStyle(color: AppColors.textSecondary, fontSize: 15),
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton(
                            onPressed: () async {
                              final repo = ref.read(taskRepositoryProvider);
                              await repo?.seedInitialTasks();
                            },
                            child: const Text('Load Initial Tasks'),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 2, 16, 90),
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
          ] else ...[
            // Members Roster List
            Expanded(
              child: membersAsync.when(
                data: (members) {
                  if (members.isEmpty) {
                    return const Center(
                      child: Text('No band members found.', style: TextStyle(color: AppColors.textSecondary)),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
                    itemCount: members.length,
                    itemBuilder: (context, idx) {
                      final member = members[idx];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (_) => MemberEditDialog(existingMember: member),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 20,
                                  backgroundColor: Color(member.avatarColorValue),
                                  child: Text(
                                    member.name[0],
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        member.name,
                                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        member.role,
                                        style: const TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.w600),
                                      ),
                                      if (member.email != null && member.email!.isNotEmpty) ...[
                                        const SizedBox(height: 2),
                                        Text(member.email!, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
                                      ],
                                    ],
                                  ),
                                ),
                                if (member.phone != null && member.phone!.isNotEmpty)
                                  IconButton(
                                    icon: const Icon(Icons.phone_outlined, size: 20, color: AppColors.primary),
                                    tooltip: 'Call / SMS',
                                    onPressed: () async {
                                      final uri = Uri.parse('tel:${member.phone!}');
                                      if (await canLaunchUrl(uri)) launchUrl(uri);
                                    },
                                  ),
                                const Icon(Icons.chevron_right, size: 18, color: AppColors.textMuted),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('Error: $e')),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTopTab(String label, int index) {
    final isSelected = _viewMode == index;
    return InkWell(
      onTap: () => setState(() => _viewMode = index),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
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
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildMemberFilterChip(String label, bool isSelected, VoidCallback onTap, {Color? avatarColor}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.surfaceLight : AppColors.surface,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: isSelected ? AppColors.primary : AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (avatarColor != null) ...[
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(shape: BoxShape.circle, color: avatarColor),
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                color: isSelected ? AppColors.primary : AppColors.textSecondary,
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusTab(String label, String status) {
    final isSelected = _selectedStatus == status;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedStatus = status),
        borderRadius: BorderRadius.circular(6),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary.withValues(alpha: 0.15) : AppColors.surface,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: isSelected ? AppColors.primary : AppColors.border),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: isSelected ? AppColors.primary : AppColors.textMuted,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTaskCard(BuildContext context, Task task) {
    final isDone = task.status == 'done';
    final isInProgress = task.status == 'in_progress';

    return Card(
      margin: const EdgeInsets.only(bottom: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          showDialog(
            context: context,
            builder: (_) => TaskEditDialog(existingTask: task),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status Checkbox / Action
                  IconButton(
                    iconSize: 22,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    icon: Icon(
                      isDone
                          ? Icons.check_circle
                          : (isInProgress ? Icons.hourglass_top : Icons.radio_button_unchecked),
                      color: isDone
                          ? AppColors.success
                          : (isInProgress ? AppColors.warning : AppColors.textMuted),
                    ),
                    onPressed: () async {
                      String nextStatus = 'in_progress';
                      if (task.status == 'in_progress') nextStatus = 'done';
                      if (task.status == 'done') nextStatus = 'todo';

                      final repo = ref.read(taskRepositoryProvider);
                      await repo?.updateTaskStatus(task.id, nextStatus);
                    },
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          task.title,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            decoration: isDone ? TextDecoration.lineThrough : null,
                            color: isDone ? AppColors.textMuted : AppColors.textPrimary,
                          ),
                        ),
                        if (task.description != null && task.description!.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            task.description!,
                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                          ),
                        ],
                      ],
                    ),
                  ),
                  _buildPriorityBadge(task.priority),
                ],
              ),
              const SizedBox(height: 8),
              // Footer: Assigned member & Due date
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.person_outline, size: 12, color: AppColors.textMuted),
                      const SizedBox(width: 4),
                      Text(
                        task.assignedTo ?? 'Unassigned',
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                  if (task.dueDate != null)
                    Row(
                      children: [
                        const Icon(Icons.schedule, size: 12, color: AppColors.textMuted),
                        const SizedBox(width: 4),
                        Text(
                          DateFormat('d MMM').format(task.dueDate!),
                          style: TextStyle(
                            color: !isDone && task.dueDate!.isBefore(DateTime.now())
                                ? AppColors.error
                                : AppColors.textMuted,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPriorityBadge(String priority) {
    Color color = AppColors.info;
    if (priority == 'urgent') color = AppColors.error;
    if (priority == 'high') color = AppColors.warning;
    if (priority == 'low') color = AppColors.textMuted;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        priority.toUpperCase(),
        style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.bold),
      ),
    );
  }
}
