import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/database/app_database.dart';
import '../../../core/providers/feature_providers.dart';
import '../../emails/presentation/email_draft_sheet.dart';
import '../../emails/presentation/email_inbox_screen.dart';
import '../../finances/presentation/finance_entry_dialog.dart';
import '../../finances/presentation/finance_screen.dart';
import '../../finances/presentation/invoice_generate_dialog.dart';
import '../../gigs/presentation/gig_detail_screen.dart';
import '../../gigs/presentation/gig_edit_dialog.dart';
import '../../photos/presentation/photo_gallery_screen.dart';
import '../../photos/presentation/photo_upload_sheet.dart';
import '../../setlist_ocr/presentation/setlist_scanner_screen.dart';
import '../../songs/presentation/song_edit_dialog.dart';
import '../../tasks/presentation/task_edit_dialog.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final upcomingGigsAsync = ref.watch(upcomingGigsStreamProvider);
    final financeSummaryAsync = ref.watch(financeSummaryStreamProvider);
    final tasksAsync = ref.watch(tasksStreamProvider);
    final emailsAsync = ref.watch(emailsStreamProvider);
    final syncStatusAsync = ref.watch(syncStatusStreamProvider);
    final activeMember = ref.watch(activeMemberProvider);
    final membersAsync = ref.watch(bandMembersStreamProvider);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: membersAsync.when(
          data: (members) {
            final current = members.firstWhere(
              (m) => m.name == activeMember,
              orElse: () => members.first,
            );
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () {
                    _showMemberPicker(context, ref, members, activeMember);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceLight,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircleAvatar(
                          radius: 8,
                          backgroundColor: Color(current.avatarColorValue),
                          child: Text(
                            current.name[0],
                            style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                        ),
                        const SizedBox(width: 7),
                        Text(
                          current.name,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 2),
                        const Icon(Icons.arrow_drop_down, size: 16, color: AppColors.textMuted),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
          loading: () => const SizedBox.shrink(),
          error: (_, _) => const SizedBox.shrink(),
        ),
        actions: [
          // Minimalist Sync Dot
          syncStatusAsync.when(
            data: (sync) {
              final isOnline = sync.isConnected;
              return Tooltip(
                message: sync.isSyncing ? 'Syncing...' : (isOnline ? 'Online' : 'Offline'),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Center(
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: sync.isSyncing
                            ? AppColors.warning
                            : (isOnline ? AppColors.success : AppColors.textMuted),
                      ),
                    ),
                  ),
                ),
              );
            },
            loading: () => const SizedBox.shrink(),
            error: (_, _) => const SizedBox.shrink(),
          ),

          // Gmail Quick Action
          emailsAsync.when(
            data: (emails) {
              final pendingDrafts = emails.where((e) => e.draftStatus == 'pending_review').length;
              return Stack(
                alignment: Alignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.mail_outline, size: 22),
                    tooltip: 'Inbox',
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const EmailInboxScreen()),
                      );
                    },
                  ),
                  if (pendingDrafts > 0)
                    Positioned(
                      top: 10,
                      right: 10,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: AppColors.accent,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '$pendingDrafts',
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
            loading: () => const SizedBox.shrink(),
            error: (_, _) => const SizedBox.shrink(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.primaryLight,
        onRefresh: () async {
          final sync = ref.read(syncServiceProvider);
          await sync?.syncNow();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 0. Top Alert Banner (if pending review)
              _buildTopOutstandingTaskBanner(context, ref, emailsAsync, tasksAsync),

              // Post-Gig Photo Reminder Banner (if recent show has no photos)
              _buildPostGigPhotoReminderBanner(context, ref),

              // 1. Next Upcoming Gig Card
              upcomingGigsAsync.when(
                data: (upcoming) {
                  if (upcoming.isEmpty) {
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        child: Row(
                          children: [
                            const Icon(Icons.stadium_outlined, color: AppColors.secondary, size: 24),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Text(
                                'No Upcoming Gigs',
                                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                              ),
                            ),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                              ),
                              onPressed: () => showDialog(context: context, builder: (_) => const GigEditDialog()),
                              child: const Text('Book Gig'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  final nextGig = upcoming.first;
                  final daysUntil = nextGig.gigDate.difference(DateTime.now()).inDays;
                  final daysText = daysUntil == 0
                      ? 'TONIGHT'
                      : (daysUntil == 1 ? 'TOMORROW' : 'IN $daysUntil DAYS');

                  return Card(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => GigDetailScreen(gigId: nextGig.id)),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: AppColors.secondary.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    'NEXT SHOW • $daysText',
                                    style: const TextStyle(
                                      color: AppColors.secondary,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 10,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ),
                                const Icon(Icons.chevron_right, size: 18, color: AppColors.textMuted),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              nextGig.title,
                              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.location_on, size: 13, color: AppColors.textMuted),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    nextGig.venueName,
                                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                _buildBriefTag(Icons.calendar_today, DateFormat('EEE, d MMM').format(nextGig.gigDate), AppColors.secondary),
                                if (nextGig.callTime != null)
                                  _buildBriefTag(Icons.access_time, DateFormat('h:mm a').format(nextGig.callTime!), AppColors.warning),
                                if (nextGig.setStartTime != null)
                                  _buildBriefTag(
                                    Icons.play_circle_outline,
                                    DateFormat('h:mm a').format(nextGig.setStartTime!),
                                    AppColors.accent,
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
                loading: () => const SizedBox.shrink(),
                error: (_, _) => const SizedBox.shrink(),
              ),
              const SizedBox(height: 12),

              // 2. Action Icons Grid (2 Rows of 3)
              Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _buildActionTile(
                          icon: Icons.camera_alt_outlined,
                          label: 'Scan Set',
                          color: AppColors.accent, // Warm Ochre
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const SetlistScannerScreen()),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildActionTile(
                          icon: Icons.calendar_today_outlined,
                          label: 'Book Gig',
                          color: AppColors.secondary, // Eucalyptus Green
                          onTap: () => showDialog(context: context, builder: (_) => const GigEditDialog()),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildActionTile(
                          icon: Icons.music_note_outlined,
                          label: 'Add Song',
                          color: AppColors.primary, // Terracotta Red
                          onTap: () => showDialog(context: context, builder: (_) => const SongEditDialog()),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _buildActionTile(
                          icon: Icons.receipt_long_outlined,
                          label: 'Invoice',
                          color: AppColors.invoiceColor, // Sunset Copper
                          onTap: () => InvoiceGenerateDialog.show(context),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildActionTile(
                          icon: Icons.add_card_outlined,
                          label: 'Log Money',
                          color: AppColors.success, // Forest Moss
                          onTap: () => showDialog(context: context, builder: (_) => const FinanceEntryDialog()),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildActionTile(
                          icon: Icons.photo_library_outlined,
                          label: 'Photos',
                          color: AppColors.info, // River Stone Blue
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const PhotoGalleryScreen()),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // 3. Financial Summary Card
              financeSummaryAsync.when(
                data: (summary) {
                  return Card(
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const FinanceScreen()));
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: const [
                                Text('Treasury', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                Icon(Icons.chevron_right, size: 16, color: AppColors.textMuted),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text('Balance', style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
                                      const SizedBox(height: 2),
                                      Text(
                                        '\$${summary.currentBalance.toStringAsFixed(0)}',
                                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.success),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(width: 1, height: 26, color: AppColors.border),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text('Owed', style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
                                      const SizedBox(height: 2),
                                      Text(
                                        '\$${summary.owedToBandTotal.toStringAsFixed(0)}',
                                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.info),
                                      ),
                                    ],
                                  ),
                                ),
                                if (summary.needToPayTotal > 0) ...[
                                  Container(width: 1, height: 26, color: AppColors.border),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text('Bills', style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
                                        const SizedBox(height: 2),
                                        Text(
                                          '\$${summary.needToPayTotal.toStringAsFixed(0)}',
                                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.error),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
                loading: () => const SizedBox.shrink(),
                error: (_, _) => const SizedBox.shrink(),
              ),
              const SizedBox(height: 14),

              // 4. Tasks for Active Member
              tasksAsync.when(
                data: (tasks) {
                  // Show active tasks for this member or whole band
                  final activeTasks = tasks
                      .where((t) =>
                          t.status != 'done' &&
                          (t.assignedTo == null ||
                              t.assignedTo!.isEmpty ||
                              t.assignedTo == activeMember ||
                              t.assignedTo == 'Band' ||
                              t.assignedTo == 'Whole Band' ||
                              t.assignedTo?.toLowerCase() == 'whole band'))
                      .take(3)
                      .toList();

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Tasks • $activeMember', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                iconSize: 18,
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                tooltip: 'Action Required Alert',
                                icon: const Icon(Icons.bolt, color: AppColors.error),
                                onPressed: () => showDialog(
                                  context: context,
                                  builder: (_) => const TaskEditDialog(isActionRequiredDefault: true),
                                ),
                              ),
                              const SizedBox(width: 10),
                              IconButton(
                                iconSize: 18,
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                tooltip: 'New Task',
                                icon: const Icon(Icons.add, color: AppColors.primaryLight),
                                onPressed: () => showDialog(context: context, builder: (_) => const TaskEditDialog()),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      if (activeTasks.isEmpty)
                        const Card(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                            child: Center(
                              child: Text('All caught up', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                            ),
                          ),
                        )
                      else
                        ...activeTasks.map((t) {
                          final isHighOrUrgent = t.priority.toLowerCase() == 'urgent' || t.priority.toLowerCase() == 'high';
                          final isWholeBand = t.assignedTo == 'Whole Band' || t.assignedTo == 'Band';
                          return Card(
                            margin: const EdgeInsets.only(bottom: 6),
                            color: isHighOrUrgent ? AppColors.error.withValues(alpha: 0.08) : AppColors.surface,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                              side: BorderSide(
                                color: isHighOrUrgent ? AppColors.error : AppColors.border,
                                width: isHighOrUrgent ? 1.5 : 1,
                              ),
                            ),
                            child: ListTile(
                              dense: true,
                              visualDensity: VisualDensity.compact,
                              leading: IconButton(
                                iconSize: 18,
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                icon: Icon(
                                  Icons.radio_button_unchecked,
                                  color: isHighOrUrgent ? AppColors.error : AppColors.textMuted,
                                ),
                                onPressed: () async {
                                  final repo = ref.read(taskRepositoryProvider);
                                  await repo?.updateTaskStatus(t.id, 'done');
                                },
                              ),
                              title: Text(
                                t.title,
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                              ),
                              subtitle: Row(
                                children: [
                                  if (isWholeBand) ...[
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                                      decoration: BoxDecoration(
                                        color: AppColors.secondary.withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.groups, size: 10, color: AppColors.secondary),
                                          SizedBox(width: 3),
                                          Text(
                                            'Whole Band',
                                            style: TextStyle(
                                              fontSize: 9,
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.secondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                  ],
                                  if (t.dueDate != null)
                                    Text(
                                      DateFormat('d MMM').format(t.dueDate!),
                                      style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                                    ),
                                ],
                              ),
                              trailing: isHighOrUrgent
                                  ? Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                                      decoration: BoxDecoration(
                                        color: AppColors.error.withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(4),
                                        border: Border.all(color: AppColors.error.withValues(alpha: 0.6), width: 0.8),
                                      ),
                                      child: Text(
                                        t.priority.toUpperCase(),
                                        style: const TextStyle(color: AppColors.error, fontSize: 9, fontWeight: FontWeight.bold),
                                      ),
                                    )
                                  : null,
                            ),
                          );
                        }),
                    ],
                  );
                },
                loading: () => const SizedBox.shrink(),
                error: (_, _) => const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showMemberPicker(BuildContext context, WidgetRef ref, List<dynamic> members, String activeMember) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: Text('Switch Member', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                ),
                const Divider(),
                ...members.map((m) {
                  final isSelected = m.name == activeMember;
                  return ListTile(
                    dense: true,
                    leading: CircleAvatar(
                      radius: 12,
                      backgroundColor: Color(m.avatarColorValue),
                      child: Text(m.name[0], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11)),
                    ),
                    title: Text(m.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                    subtitle: Text(m.role, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
                    trailing: isSelected ? const Icon(Icons.check, color: AppColors.primaryLight, size: 18) : null,
                    onTap: () {
                      ref.read(activeMemberProvider.notifier).selectMember(m.name);
                      Navigator.pop(ctx);
                    },
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildActionTile({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBriefTag(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: color),
          const SizedBox(width: 4),
          Text(text, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildTopOutstandingTaskBanner(
    BuildContext context,
    WidgetRef ref,
    AsyncValue<List<Email>> emailsAsync,
    AsyncValue<List<Task>> tasksAsync,
  ) {
    final alertWidgets = <Widget>[];
    final matchedTaskIds = <String>{};

    // 1. Pending Email Action Banners
    emailsAsync.whenData((emails) {
      final pendingActionEmails = emails
          .where((e) => e.draftStatus == 'pending_review' || e.draftStatus == 'needs_action')
          .toList();

      for (final email in pendingActionEmails) {
        Task? matchingTask;
        tasksAsync.whenData((tasks) {
          matchingTask = tasks
              .where((t) =>
                  t.status != 'done' &&
                  (t.title.contains(email.senderName ?? '') ||
                      t.description?.contains(email.subject) == true))
              .firstOrNull;
        });

        if (matchingTask != null) {
          matchedTaskIds.add(matchingTask!.id);
        }

        alertWidgets.add(_buildEmailActionBanner(context, email, matchingTask));
      }
    });

    // 2. Pending Urgent / Action Required Tasks (all of them, deduplicating any displayed above as email banners)
    tasksAsync.whenData((tasks) {
      final urgentTasks = tasks
          .where((t) =>
              t.status != 'done' &&
              !matchedTaskIds.contains(t.id) &&
              (t.priority.toLowerCase() == 'urgent' ||
                  t.title.toUpperCase().contains('ACTION REQUIRED')))
          .toList();

      for (final task in urgentTasks) {
        alertWidgets.add(_buildUrgentTaskBanner(context, task));
      }
    });

    if (alertWidgets.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: alertWidgets,
      ),
    );
  }

  Widget _buildUrgentTaskBanner(BuildContext context, Task task) {
    final cleanTitle = task.title.replaceAll(RegExp(r'^\[ACTION REQUIRED\]\s*', caseSensitive: false), '');
    final isWholeBand = task.assignedTo == 'Whole Band' || task.assignedTo == 'Band';

    void openDetails() {
      showDialog(
        context: context,
        builder: (_) => TaskEditDialog(existingTask: task),
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.4)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: openDetails,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                const Icon(Icons.bolt, size: 20, color: AppColors.error),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                            decoration: BoxDecoration(
                              color: AppColors.error.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(3),
                            ),
                            child: const Text(
                              'ACTION REQUIRED',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w900,
                                color: AppColors.error,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                          if (task.assignedTo != null && task.assignedTo!.isNotEmpty) ...[
                            const SizedBox(width: 6),
                            if (isWholeBand)
                              const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.groups, size: 10, color: AppColors.secondary),
                                  SizedBox(width: 3),
                                  Text(
                                    'Whole Band',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.secondary,
                                    ),
                                  ),
                                ],
                              )
                            else
                              Text(
                                task.assignedTo!,
                                style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
                              ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        cleanTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.error,
                    foregroundColor: Colors.white,
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  ),
                  onPressed: openDetails,
                  child: const Text('Resolve', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmailActionBanner(BuildContext context, Email email, Task? matchingTask) {
    final combined = '${email.subject}\n${email.bodyText}'.toLowerCase();
    final isInvoice = combined.contains('invoice') || combined.contains('tax invoice') || combined.contains('remittance');

    final accentColor = isInvoice ? AppColors.warning : AppColors.accent;
    final actionIcon = isInvoice ? Icons.receipt_long : Icons.mail_outline;

    void openDetails() {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        builder: (_) => EmailDraftSheet(
          email: email,
          linkedTask: matchingTask,
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: accentColor.withValues(alpha: 0.35)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: openDetails,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Icon(actionIcon, size: 18, color: accentColor),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    email.subject,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accentColor,
                    foregroundColor: Colors.white,
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  ),
                  onPressed: openDetails,
                  child: const Text('Review', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPostGigPhotoReminderBanner(BuildContext context, WidgetRef ref) {
    final gigsAsync = ref.watch(allGigsStreamProvider);
    final photosAsync = ref.watch(allPhotosStreamProvider);

    return gigsAsync.when(
      data: (gigs) {
        return photosAsync.when(
          data: (photos) {
            final now = DateTime.now();
            final recentPastGigs = gigs.where((g) {
              final diff = now.difference(g.gigDate);
              return diff.inHours >= 0 && diff.inHours <= 72;
            }).toList();

            if (recentPastGigs.isEmpty) return const SizedBox.shrink();

            final gigNeedingPhotos = recentPastGigs.where((g) => !photos.any((p) => p.gigId == g.id)).firstOrNull;
            if (gigNeedingPhotos == null) return const SizedBox.shrink();

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.35)),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => PhotoUploadSheet.show(context, preselectedGigId: gigNeedingPhotos.id),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.add_a_photo, color: AppColors.primary, size: 18),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Photos needed: ${gigNeedingPhotos.venueName}',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textPrimary),
                            ),
                            const Text(
                              'Tap to upload stage shots to BandHQ & Immich',
                              style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right, size: 18, color: AppColors.primary),
                    ],
                  ),
                ),
              ),
            );
          },
          loading: () => const SizedBox.shrink(),
          error: (_, _) => const SizedBox.shrink(),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
    );
  }
}
