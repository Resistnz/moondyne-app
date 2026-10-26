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
import '../../gigs/presentation/gig_detail_screen.dart';
import '../../gigs/presentation/gig_edit_dialog.dart';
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
        title: Row(
          children: [
            // Typographic Moondyne Brand
            RichText(
              text: const TextSpan(
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.0,
                  color: AppColors.textPrimary,
                ),
                children: [
                  TextSpan(text: 'MOONDYNE '),
                  TextSpan(
                    text: 'HQ',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),

            // Active Member Switcher Pill
            membersAsync.when(
              data: (members) {
                final current = members.firstWhere(
                  (m) => m.name == activeMember,
                  orElse: () => members.first,
                );
                return InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () {
                    _showMemberPicker(context, ref, members, activeMember);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
                            style: const TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Colors.black87),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          current.name,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const Icon(Icons.arrow_drop_down, size: 16, color: AppColors.textMuted),
                      ],
                    ),
                  ),
                );
              },
              loading: () => const SizedBox.shrink(),
              error: (_, _) => const SizedBox.shrink(),
            ),
          ],
        ),
        actions: [
          // Minimalist Sync Indicator
          syncStatusAsync.when(
            data: (sync) {
              final isOnline = sync.isConnected;
              return Tooltip(
                message: sync.isSyncing ? 'Syncing with Oracle VM...' : (isOnline ? 'VM Cloud Sync Active' : 'Offline Mode (Local Queue)'),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Center(
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isOnline ? AppColors.success : AppColors.textMuted,
                      ),
                    ),
                  ),
                ),
              );
            },
            loading: () => const SizedBox.shrink(),
            error: (_, _) => const SizedBox.shrink(),
          ),

          // Gmail & AI Drafts Quick Action
          emailsAsync.when(
            data: (emails) {
              final pendingDrafts = emails.where((e) => e.draftStatus == 'pending_review').length;
              return Stack(
                alignment: Alignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.mail_outline, size: 22),
                    tooltip: 'Band Gmail & AI Drafts',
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
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '$pendingDrafts',
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF0E1015),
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
        color: AppColors.primary,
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
              // 0. High-Priority Outstanding Email Task Banner (Top of Screen)
              _buildTopOutstandingTaskBanner(context, ref, emailsAsync, tasksAsync),

              // 1. Next Upcoming Gig Stage Card
              upcomingGigsAsync.when(
                data: (upcoming) {
                  if (upcoming.isEmpty) {
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_month, color: AppColors.primary, size: 28),
                            const SizedBox(width: 14),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('No Upcoming Shows', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                  SizedBox(height: 2),
                                  Text('Book a gig to activate schedule and call time alerts.', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                                ],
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
                                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    'NEXT SHOW • $daysText',
                                    style: const TextStyle(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 11,
                                      letterSpacing: 0.6,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceLight,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: AppColors.border),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.info_outline, size: 13, color: AppColors.primary),
                                      SizedBox(width: 4),
                                      Text(
                                        'Info',
                                        style: TextStyle(
                                          color: AppColors.primary,
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Icon(Icons.chevron_right, size: 14, color: AppColors.primary),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              nextGig.title,
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.location_on, size: 14, color: AppColors.textMuted),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    nextGig.venueAddress != null && nextGig.venueAddress!.isNotEmpty
                                        ? '${nextGig.venueName} • ${nextGig.venueAddress}'
                                        : nextGig.venueName,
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
                                _buildBriefTag(Icons.calendar_today, DateFormat('EEE, d MMM').format(nextGig.gigDate)),
                                if (nextGig.loadInTime != null)
                                  _buildBriefTag(Icons.local_shipping_outlined, 'Load-in ${DateFormat("h:mm a").format(nextGig.loadInTime!)}')
                                else if (nextGig.callTime != null)
                                  _buildBriefTag(Icons.access_time, 'Call ${DateFormat("h:mm a").format(nextGig.callTime!)}'),
                                if (nextGig.setStartTime != null)
                                  _buildBriefTag(
                                    Icons.play_circle_outline,
                                    'Set ${DateFormat("h:mm a").format(nextGig.setStartTime!)}${nextGig.playDurationMinutes != null ? " (${nextGig.playDurationMinutes}m)" : ""}',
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

              const SizedBox(height: 12),

              // 2. Quick Action Row (4 Simple, Matching Tiles)
              Row(
                children: [
                  Expanded(
                    child: _buildActionTile(
                      icon: Icons.camera_alt_outlined,
                      label: 'Scan Setlist',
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
                      onTap: () => showDialog(context: context, builder: (_) => const GigEditDialog()),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildActionTile(
                      icon: Icons.music_note_outlined,
                      label: 'Add Song',
                      onTap: () => showDialog(context: context, builder: (_) => const SongEditDialog()),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildActionTile(
                      icon: Icons.receipt_long_outlined,
                      label: 'Log Trans.',
                      onTap: () => showDialog(context: context, builder: (_) => const FinanceEntryDialog()),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // 4. Financial Summary Snapshot
              financeSummaryAsync.when(
                data: (summary) {
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Band Treasury', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                              TextButton(
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  minimumSize: Size.zero,
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                                onPressed: () {
                                  Navigator.push(context, MaterialPageRoute(builder: (_) => const FinanceScreen()));
                                },
                                child: const Text('View Full Ledger', style: TextStyle(fontSize: 12)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Net Balance', style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
                                    const SizedBox(height: 2),
                                    Text(
                                      '\$${summary.currentBalance.toStringAsFixed(2)}',
                                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                                    ),
                                  ],
                                ),
                              ),
                              Container(width: 1, height: 28, color: AppColors.border),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Owed to Band', style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
                                    const SizedBox(height: 2),
                                    Text(
                                      '\$${summary.owedToBandTotal.toStringAsFixed(0)}',
                                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.warning),
                                    ),
                                  ],
                                ),
                              ),
                              if (summary.needToPayTotal > 0) ...[
                                Container(width: 1, height: 28, color: AppColors.border),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text('Need to Pay', style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
                                      const SizedBox(height: 2),
                                      Text(
                                        '\$${summary.needToPayTotal.toStringAsFixed(0)}',
                                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFFF97316)),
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
                  );
                },
                loading: () => const SizedBox.shrink(),
                error: (_, _) => const SizedBox.shrink(),
              ),
              const SizedBox(height: 16),

              // 5. Active Tasks
              tasksAsync.when(
                data: (tasks) {
                  final activeTasks = tasks.where((t) => t.status != 'done').take(3).toList();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Tasks for $activeMember', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                          TextButton(
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            onPressed: () => showDialog(context: context, builder: (_) => const TaskEditDialog()),
                            child: const Text('+ Add Task', style: TextStyle(fontSize: 12)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (activeTasks.isEmpty)
                        const Card(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                            child: Center(
                              child: Text('All tasks completed. Ready for the next gig!', style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
                            ),
                          ),
                        )
                      else
                        ...activeTasks.map((t) {
                          return Card(
                            margin: const EdgeInsets.only(bottom: 6),
                            child: ListTile(
                              dense: true,
                              visualDensity: VisualDensity.compact,
                              leading: IconButton(
                                iconSize: 20,
                                icon: const Icon(Icons.radio_button_unchecked, color: AppColors.textMuted),
                                onPressed: () async {
                                  final repo = ref.read(taskRepositoryProvider);
                                  await repo?.updateTaskStatus(t.id, 'done');
                                },
                              ),
                              title: Text(t.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                              subtitle: Text(
                                '${t.assignedTo ?? "Band"} • ${t.dueDate != null ? DateFormat("d MMM").format(t.dueDate!) : "No date"}',
                                style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                              ),
                              trailing: t.priority == 'urgent'
                                  ? Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: AppColors.error.withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: const Text('URGENT', style: TextStyle(color: AppColors.error, fontSize: 9, fontWeight: FontWeight.bold)),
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
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: Text(
                    'Select Active Profile',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
                const Divider(),
                ...members.map((m) {
                  final isSelected = m.name == activeMember;
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Color(m.avatarColorValue),
                      child: Text(m.name[0], style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
                    ),
                    title: Text(m.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(m.role, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                    trailing: isSelected ? const Icon(Icons.check, color: AppColors.primary) : null,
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
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Icon(icon, color: AppColors.primary, size: 20),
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

  Widget _buildBriefTag(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: AppColors.textMuted),
          const SizedBox(width: 4),
          Text(text, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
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
    return emailsAsync.when(
      data: (emails) {
        final pendingActionEmails = emails
            .where((e) => e.draftStatus == 'pending_review' || e.draftStatus == 'needs_action')
            .toList();
        if (pendingActionEmails.isEmpty) return const SizedBox.shrink();

        final firstEmail = pendingActionEmails.first;
        final combined = '${firstEmail.subject}\n${firstEmail.bodyText}'.toLowerCase();
        final isInvoice = combined.contains('invoice') || combined.contains('tax invoice') || combined.contains('remittance');
        final isStagePlot = combined.contains('stage plot') || combined.contains('stageplot') || combined.contains('input list');
        final isRunsheet = combined.contains('runsheet') || combined.contains('.pdf');

        String actionLabel = 'Action Required';
        Color accentColor = AppColors.primary;
        IconData actionIcon = Icons.auto_awesome;

        if (isInvoice) {
          actionLabel = 'Tax Invoice Requested';
          accentColor = AppColors.warning;
          actionIcon = Icons.receipt_long;
        } else if (isStagePlot) {
          actionLabel = 'Stage Plot Requested';
          accentColor = AppColors.accent;
          actionIcon = Icons.speaker_group_outlined;
        } else if (isRunsheet) {
          actionLabel = 'Runsheet Received';
          accentColor = AppColors.primary;
          actionIcon = Icons.picture_as_pdf_outlined;
        } else {
          actionLabel = 'Inquiry Requires Reply';
          accentColor = const Color(0xFFA855F7);
          actionIcon = Icons.help_outline;
        }

        Task? matchingTask;
        tasksAsync.whenData((tasks) {
          matchingTask = tasks.where((t) => t.status != 'done' && (t.title.contains(firstEmail.senderName ?? '') || t.description?.contains(firstEmail.subject) == true)).firstOrNull;
        });

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: accentColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: accentColor.withValues(alpha: 0.4), width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: accentColor,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'OUTSTANDING TASK (${pendingActionEmails.length})',
                      style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: Color(0xFF0E1015), letterSpacing: 0.5),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(actionIcon, size: 14, color: accentColor),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      actionLabel,
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: accentColor),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'From ${firstEmail.senderName ?? firstEmail.sender}: "${firstEmail.subject}"',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
              ),
              const SizedBox(height: 4),
              Text(
                isInvoice
                    ? 'Automated Moondyne Tax Invoice generated with BSB & bank details. Tap to review & assign.'
                    : (isStagePlot
                        ? 'Moondyne stage plot and tech spec attached. Tap to review & assign.'
                        : 'Tap to review auto-drafted reply, assign to yourself, or confirm sending.'),
                style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accentColor,
                      foregroundColor: const Color(0xFF0E1015),
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    ),
                    icon: const Icon(Icons.touch_app, size: 14),
                    label: const Text('Review & Assign', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                    onPressed: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        builder: (_) => EmailDraftSheet(
                          email: firstEmail,
                          linkedTask: matchingTask,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
    );
  }
}
