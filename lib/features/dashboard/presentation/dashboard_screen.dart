import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/database/app_database.dart';
import '../../../core/providers/feature_providers.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/widgets/app_widgets.dart';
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
import '../../settings/presentation/settings_screen.dart';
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
        leading: const DrawerMenuButton(),
        titleSpacing: AppSpacing.lg,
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
                  borderRadius: BorderRadius.circular(22),
                  onTap: () {
                    _showMemberPicker(context, ref, members, activeMember);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceLight,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircleAvatar(
                          radius: 11,
                          backgroundColor: Color(current.avatarColorValue),
                          child: Text(
                            current.name[0],
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          current.name,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                        ),
                        const SizedBox(width: 2),
                        const Icon(Icons.arrow_drop_down, size: 18, color: AppColors.textMuted),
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
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                  child: Center(
                    child: Container(
                      width: 10,
                      height: 10,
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
                      top: 6,
                      right: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                        constraints: const BoxConstraints(minWidth: 18),
                        decoration: BoxDecoration(
                          color: AppColors.accent,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Text(
                          '$pendingDrafts',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            height: 1.2,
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

          // Settings
          IconButton(
            icon: const Icon(Icons.settings_outlined, size: 22),
            tooltip: 'Settings',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
          ),
          const SizedBox(width: AppSpacing.sm),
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
          padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.md, AppSpacing.screen, 90),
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
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.lg),
                        child: Row(
                          children: [
                            const Icon(Icons.stadium_outlined, color: AppColors.secondary, size: 24),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Text(
                                'No Upcoming Gigs',
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            ElevatedButton(
                              onPressed: () => GigEditDialog.show(context),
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
                      borderRadius: AppRadius.card,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => GigDetailScreen(gigId: nextGig.id)),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.cardPadding),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                AppBadge(
                                  label: 'NEXT SHOW • $daysText',
                                  color: AppColors.secondary,
                                ),
                                const Icon(Icons.chevron_right, size: 20, color: AppColors.textMuted),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              nextGig.title,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Row(
                              children: [
                                const Icon(Icons.location_on_outlined, size: 16, color: AppColors.textMuted),
                                const SizedBox(width: AppSpacing.xs),
                                Expanded(
                                  child: Text(
                                    nextGig.venueName,
                                    style: Theme.of(context).textTheme.bodySmall,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            Wrap(
                              spacing: AppSpacing.sm,
                              runSpacing: AppSpacing.sm,
                              children: [
                                AppBadge(
                                  label: DateFormat('EEE, d MMM').format(nextGig.gigDate),
                                  color: AppColors.secondary,
                                  icon: Icons.calendar_today,
                                ),
                                if (nextGig.callTime != null)
                                  AppBadge(
                                    label: DateFormat('h:mm a').format(nextGig.callTime!),
                                    color: AppColors.warning,
                                    icon: Icons.access_time,
                                  ),
                                if (nextGig.setStartTime != null)
                                  AppBadge(
                                    label: DateFormat('h:mm a').format(nextGig.setStartTime!),
                                    color: AppColors.accent,
                                    icon: Icons.play_circle_outline,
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
              const SizedBox(height: AppSpacing.cardGap),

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
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: _buildActionTile(
                          icon: Icons.calendar_today_outlined,
                          label: 'Book Gig',
                          color: AppColors.secondary, // Eucalyptus Green
                          onTap: () => GigEditDialog.show(context),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: _buildActionTile(
                          icon: Icons.music_note_outlined,
                          label: 'Add Song',
                          color: AppColors.primary, // Terracotta Red
                          onTap: () => SongEditDialog.show(context),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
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
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: _buildActionTile(
                          icon: Icons.add_card_outlined,
                          label: 'Log Money',
                          color: AppColors.success, // Forest Moss
                          onTap: () => FinanceEntryDialog.show(context),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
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
              const SizedBox(height: AppSpacing.sectionGap),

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
                        padding: const EdgeInsets.all(AppSpacing.cardPadding),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Treasury', style: Theme.of(context).textTheme.titleMedium),
                                const Icon(Icons.chevron_right, size: 20, color: AppColors.textMuted),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildTreasuryMetric(
                                    context,
                                    'Balance',
                                    '\$${summary.currentBalance.toStringAsFixed(0)}',
                                    AppColors.success,
                                    emphasized: true,
                                  ),
                                ),
                                Container(width: 1, height: 36, color: AppColors.border),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: _buildTreasuryMetric(
                                    context,
                                    'Owed',
                                    '\$${summary.owedToBandTotal.toStringAsFixed(0)}',
                                    AppColors.info,
                                  ),
                                ),
                                if (summary.needToPayTotal > 0) ...[
                                  Container(width: 1, height: 36, color: AppColors.border),
                                  const SizedBox(width: AppSpacing.md),
                                  Expanded(
                                    child: _buildTreasuryMetric(
                                      context,
                                      'Bills',
                                      '\$${summary.needToPayTotal.toStringAsFixed(0)}',
                                      AppColors.error,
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
              const SizedBox(height: AppSpacing.sectionGap),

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
                      SectionHeader(
                        'Tasks • $activeMember',
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              iconSize: 20,
                              tooltip: 'Action Required Alert',
                              icon: const Icon(Icons.bolt, color: AppColors.error),
                              onPressed: () => TaskEditDialog.show(context, isActionRequiredDefault: true),
                            ),
                            IconButton(
                              iconSize: 20,
                              tooltip: 'New Task',
                              icon: const Icon(Icons.add, color: AppColors.primaryLight),
                              onPressed: () => TaskEditDialog.show(context),
                            ),
                          ],
                        ),
                      ),
                      if (activeTasks.isEmpty)
                        const Card(
                          child: EmptyState(
                            icon: Icons.check_circle_outline,
                            title: 'All caught up',
                            message: 'No open tasks right now.',
                          ),
                        )
                      else
                        ...activeTasks.map((t) {
                          final isHighOrUrgent = t.priority.toLowerCase() == 'urgent' || t.priority.toLowerCase() == 'high';
                          final isWholeBand = t.assignedTo == 'Whole Band' || t.assignedTo == 'Band';
                          return Card(
                            margin: const EdgeInsets.only(bottom: AppSpacing.cardGap),
                            color: isHighOrUrgent ? AppColors.error.withValues(alpha: 0.12) : AppColors.surface,
                            shape: RoundedRectangleBorder(
                              borderRadius: AppRadius.card,
                              side: BorderSide(
                                color: isHighOrUrgent ? AppColors.error : AppColors.border,
                              ),
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                              leading: IconButton(
                                iconSize: 22,
                                tooltip: 'Mark done',
                                icon: Icon(
                                  Icons.radio_button_unchecked,
                                  color: isHighOrUrgent ? AppColors.error : AppColors.textMuted,
                                ),
                                onPressed: () async {
                                  final repo = ref.read(taskRepositoryProvider);
                                  await repo?.updateTaskStatus(t.id, 'done');
                                },
                              ),
                              title: Text(t.title),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: AppSpacing.xs),
                                child: Row(
                                  children: [
                                    if (isWholeBand) ...[
                                      const AppBadge(
                                        label: 'Whole Band',
                                        color: AppColors.secondary,
                                        icon: Icons.groups,
                                        compact: true,
                                      ),
                                      const SizedBox(width: AppSpacing.sm),
                                    ],
                                    if (t.dueDate != null)
                                      Text(
                                        DateFormat('d MMM').format(t.dueDate!),
                                        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
                                      ),
                                  ],
                                ),
                              ),
                              trailing: isHighOrUrgent
                                  ? AppBadge(
                                      label: t.priority.toUpperCase(),
                                      color: AppColors.error,
                                      compact: true,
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
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.sm),
                  child: Text('Switch Member', style: Theme.of(ctx).textTheme.titleMedium),
                ),
                const Divider(),
                ...members.map((m) {
                  final isSelected = m.name == activeMember;
                  return ListTile(
                    leading: CircleAvatar(
                      radius: 16,
                      backgroundColor: Color(m.avatarColorValue),
                      child: Text(m.name[0], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                    ),
                    title: Text(m.name),
                    subtitle: Text(m.role),
                    trailing: isSelected ? const Icon(Icons.check, color: AppColors.primaryLight, size: 22) : null,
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
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg, horizontal: AppSpacing.sm),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            // Quiet flat tinted square — no glow, no circle badge.
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              label,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTreasuryMetric(
    BuildContext context,
    String label,
    String value,
    Color color, {
    bool emphasized = false,
  }) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: theme.textTheme.labelSmall),
        const SizedBox(height: AppSpacing.xs),
        Text(
          value,
          style: (emphasized ? theme.textTheme.headlineSmall : theme.textTheme.titleLarge)?.copyWith(color: color),
        ),
      ],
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
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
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
      TaskEditDialog.show(context, existingTask: task);
    }

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.cardGap),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.4)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.md),
          onTap: openDetails,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
            child: Row(
              children: [
                const Icon(Icons.bolt, size: 22, color: AppColors.error),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.xs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          const AppBadge(
                            label: 'ACTION REQUIRED',
                            color: AppColors.error,
                            compact: true,
                          ),
                          if (task.assignedTo != null && task.assignedTo!.isNotEmpty)
                            if (isWholeBand)
                              const AppBadge(
                                label: 'Whole Band',
                                color: AppColors.secondary,
                                icon: Icons.groups,
                                compact: true,
                              )
                            else
                              Text(
                                task.assignedTo!,
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
                              ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        cleanTitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.error,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: openDetails,
                  child: const Text('Resolve'),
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
      margin: const EdgeInsets.only(bottom: AppSpacing.cardGap),
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: accentColor.withValues(alpha: 0.35)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.md),
          onTap: openDetails,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
            child: Row(
              children: [
                Icon(actionIcon, size: 20, color: accentColor),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    email.subject,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accentColor,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: openDetails,
                  child: const Text('Review'),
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
              margin: const EdgeInsets.only(bottom: AppSpacing.cardGap),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.35)),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadius.md),
                onTap: () => PhotoUploadSheet.show(context, preselectedGigId: gigNeedingPhotos.id),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
                  child: Row(
                    children: [
                      const Icon(Icons.add_a_photo_outlined, color: AppColors.primary, size: 22),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Photos needed: ${gigNeedingPhotos.venueName}',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Tap to upload stage shots to BandHQ & Immich',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      const Icon(Icons.chevron_right, size: 20, color: AppColors.primary),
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
