import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/database/app_database.dart';
import '../../../core/providers/feature_providers.dart';
import '../../finances/presentation/finance_entry_dialog.dart';
import '../../setlist_ocr/presentation/setlist_scanner_screen.dart';
import 'gig_edit_dialog.dart';

class GigDetailScreen extends ConsumerWidget {
  final String gigId;

  const GigDetailScreen({super.key, required this.gigId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gigsAsync = ref.watch(allGigsStreamProvider);
    final setlistAsync = ref.watch(setlistForGigStreamProvider(gigId));

    return gigsAsync.when(
      data: (gigs) {
        final gig = gigs.firstWhere(
          (g) => g.id == gigId,
          orElse: () => Gig(
            id: gigId,
            title: 'Gig Not Found',
            venueName: '',
            gigDate: DateTime.now(),
            payAmount: 0,
            status: 'draft',
            isPaid: false,
            updatedAt: DateTime.now(),
            syncStatus: 'synced',
          ),
        );

        return Scaffold(
          appBar: AppBar(
            title: Text(gig.title),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_outlined, size: 20),
                tooltip: 'Edit Gig',
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (_) => GigEditDialog(existingGig: gig),
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, size: 20, color: AppColors.error),
                tooltip: 'Delete Gig',
                onPressed: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Delete Gig?'),
                      content: Text('Are you sure you want to remove "${gig.title}"?'),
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
                    final repo = ref.read(gigRepositoryProvider);
                    await repo?.deleteGig(gig.id);
                    if (context.mounted) Navigator.pop(context);
                  }
                },
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Payment & Outstanding Settlement Status Card
                _buildPaymentStatusCard(context, ref, gig),
                const SizedBox(height: 12),

                // 2. Runsheet & Schedule Details Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.stadium_outlined, color: AppColors.primary, size: 24),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    gig.venueName,
                                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                                  ),
                                  if (gig.venueAddress != null && gig.venueAddress!.isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Row(
                                      children: [
                                        const Icon(Icons.place_outlined, size: 13, color: AppColors.textSecondary),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            gig.venueAddress!,
                                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            _buildStatusBadge(gig.status),
                          ],
                        ),
                        const SizedBox(height: 14),
                        const Divider(color: AppColors.border),
                        const SizedBox(height: 10),

                        // Key Times Grid
                        Row(
                          children: [
                            Expanded(
                              child: _buildDetailTile(
                                Icons.calendar_today,
                                'Date',
                                DateFormat('EEE, d MMM yyyy').format(gig.gigDate),
                              ),
                            ),
                            Expanded(
                              child: _buildDetailTile(
                                Icons.move_to_inbox_outlined,
                                'Load-in Time',
                                gig.loadInTime != null ? DateFormat('h:mm a').format(gig.loadInTime!) : 'TBD',
                                highlightColor: gig.loadInTime != null ? AppColors.accent : null,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _buildDetailTile(
                                Icons.alarm,
                                'Band Call Time',
                                gig.callTime != null ? DateFormat('h:mm a').format(gig.callTime!) : 'TBD',
                              ),
                            ),
                            Expanded(
                              child: _buildDetailTile(
                                Icons.timer_outlined,
                                'Play Length',
                                '${gig.playDurationMinutes ?? 60} mins',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _buildDetailTile(
                                Icons.play_arrow,
                                'Our Set Time',
                                gig.setStartTime != null
                                    ? '${DateFormat("h:mm a").format(gig.setStartTime!)} - ${gig.setEndTime != null ? DateFormat("h:mm a").format(gig.setEndTime!) : ""}'
                                    : 'Evening Slot',
                                highlightColor: AppColors.primary,
                              ),
                            ),
                            Expanded(
                              child: _buildDetailTile(
                                Icons.attach_money,
                                'Agreed Fee',
                                '\$${gig.payAmount.toStringAsFixed(0)}',
                                highlightColor: AppColors.success,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // 3. The Bill / Lineup & Set Times
                if (gig.otherBands != null && gig.otherBands!.trim().isNotEmpty) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: const [
                              Icon(Icons.groups_outlined, size: 18, color: AppColors.primary),
                              SizedBox(width: 8),
                              Text(
                                'The Bill & Stage Set Times',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          _buildLineupTimeline(gig.otherBands!),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                // 4. What We Need to Bring / Backline Checklist
                if (gig.whatToBring != null && gig.whatToBring!.trim().isNotEmpty) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: const [
                              Icon(Icons.inventory_2_outlined, size: 18, color: AppColors.warning),
                              SizedBox(width: 8),
                              Text(
                                'What We Need to Bring (Backline & Gear)',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          _buildWhatToBringList(gig.whatToBring!),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                // 5. Notes & Tech Contact
                if (gig.notes != null && gig.notes!.isNotEmpty) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: const [
                              Icon(Icons.notes_outlined, size: 18, color: AppColors.textSecondary),
                              SizedBox(width: 8),
                              Text(
                                'Runsheet Notes & Tech Contacts',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            gig.notes!,
                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.4),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                // Action Buttons Row
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.camera_alt_outlined, size: 16, color: AppColors.primary),
                        label: const Text('Scan Setlist Photo', style: TextStyle(fontSize: 12)),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => SetlistScannerScreen(targetGigId: gig.id),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.receipt_long_outlined, size: 16, color: AppColors.warning),
                        label: const Text('Create Invoice', style: TextStyle(fontSize: 12)),
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (_) => FinanceEntryDialog(
                              initialTitle: 'Invoice: ${gig.title}',
                              initialType: 'invoice',
                              initialAmount: gig.payAmount,
                              initialCategory: 'Gig',
                              initialGigId: gig.id,
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                const SizedBox(height: 18),

                // Setlist Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Gig Setlist',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      icon: const Icon(Icons.camera_alt_outlined, size: 16),
                      label: const Text('AI OCR Scan', style: TextStyle(fontSize: 12)),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => SetlistScannerScreen(targetGigId: gig.id),
                          ),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Setlist Items Stream
                setlistAsync.when(
                  data: (setlist) {
                    if (setlist.isEmpty) {
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                          child: Column(
                            children: [
                              const Icon(Icons.library_music_outlined, size: 36, color: AppColors.textMuted),
                              const SizedBox(height: 8),
                              const Text(
                                'No setlist linked yet for this show.',
                                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                              ),
                              const SizedBox(height: 12),
                              ElevatedButton.icon(
                                icon: const Icon(Icons.photo_camera, size: 16),
                                label: const Text('Snap Photo of Written Setlist'),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => SetlistScannerScreen(targetGigId: gig.id),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: setlist.length,
                      itemBuilder: (context, idx) {
                        final item = setlist[idx];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 6),
                          child: ListTile(
                            dense: true,
                            visualDensity: VisualDensity.compact,
                            leading: CircleAvatar(
                              radius: 14,
                              backgroundColor: AppColors.surfaceLight,
                              child: Text(
                                '${item.orderIndex}',
                                style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 11),
                              ),
                            ),
                            title: Text(
                              item.songTitle,
                              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                            ),
                            subtitle: item.notes != null && item.notes!.isNotEmpty
                                ? Text(item.notes!, style: const TextStyle(color: AppColors.textMuted, fontSize: 11))
                                : null,
                            trailing: item.songId != null
                                ? const Tooltip(
                                    message: 'Catalog Matched',
                                    child: Icon(Icons.check_circle_outline, color: AppColors.success, size: 16),
                                  )
                                : null,
                          ),
                        );
                      },
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Text('Error loading setlist: $e'),
                ),
              ],
            ),
          ),
        );
      },
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
    );
  }

  Widget _buildDetailTile(IconData icon, String title, String value, {Color? highlightColor}) {
    return Row(
      children: [
        Icon(icon, size: 15, color: AppColors.textMuted),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(color: AppColors.textMuted, fontSize: 10)),
            Text(
              value,
              style: TextStyle(
                color: highlightColor ?? AppColors.textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color = AppColors.info;
    if (status == 'confirmed') color = AppColors.success;
    if (status == 'completed') color = AppColors.primary;
    if (status == 'cancelled') color = AppColors.error;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildPaymentStatusCard(BuildContext context, WidgetRef ref, Gig gig) {
    final isPaid = gig.isPaid;
    final isPast = gig.gigDate.isBefore(DateTime.now()) || gig.status == 'completed';

    if (isPaid) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.success.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.success.withValues(alpha: 0.35)),
        ),
        child: Row(
          children: [
            const Icon(Icons.check_circle_outline, color: AppColors.success, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Paid in Full (\$${gig.payAmount.toStringAsFixed(0)})',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.success),
                  ),
                  const Text(
                    'Venue settlement has been received and accounted for.',
                    style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: () async {
                final repo = ref.read(gigRepositoryProvider);
                await repo?.markGigPaymentStatus(gig.id, false);
              },
              child: const Text('Undo', style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
            ),
          ],
        ),
      );
    }

    if (isPast) {
      // Completed gig but awaiting payment from venue
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.warning.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.warning.withValues(alpha: 0.35)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.pending_actions, color: AppColors.warning, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pending Invoice - Owed to Band (\$${gig.payAmount.toStringAsFixed(0)})',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.warning),
                      ),
                      const Text(
                        'Show played. Venue confirmation and EFT payment pending.',
                        style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    side: const BorderSide(color: AppColors.warning),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  ),
                  icon: const Icon(Icons.receipt_long, size: 14, color: AppColors.warning),
                  label: const Text('Create Invoice', style: TextStyle(fontSize: 11, color: AppColors.warning)),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (_) => FinanceEntryDialog(
                        initialTitle: 'Invoice: ${gig.title}',
                        initialType: 'invoice',
                        initialAmount: gig.payAmount,
                        initialCategory: 'Gig',
                        initialGigId: gig.id,
                      ),
                    );
                  },
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.success,
                    foregroundColor: Colors.white,
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  ),
                  icon: const Icon(Icons.check, size: 14),
                  label: const Text('Mark as Paid', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                  onPressed: () async {
                    final repo = ref.read(gigRepositoryProvider);
                    await repo?.markGigPaymentStatus(gig.id, true);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Marked "${gig.title}" as paid (\$${gig.payAmount.toStringAsFixed(0)})'),
                          backgroundColor: AppColors.success,
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
          ],
        ),
      );
    }

    // Future upcoming gig
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(Icons.hourglass_bottom_rounded, color: AppColors.accent, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Agreed Performance Fee: \$${gig.payAmount.toStringAsFixed(0)}',
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
                ),
                const Text(
                  'Invoice will be issued upon performance completion.',
                  style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLineupTimeline(String otherBands) {
    final lines = otherBands.split('\n').where((l) => l.trim().isNotEmpty).toList();

    return Column(
      children: lines.map((line) {
        final isMoondyne = line.toLowerCase().contains('moondyne') || line.toLowerCase().contains('us');
        return Container(
          margin: const EdgeInsets.only(bottom: 6),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: isMoondyne ? AppColors.primary.withValues(alpha: 0.15) : AppColors.surfaceLight,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isMoondyne ? AppColors.primary.withValues(alpha: 0.4) : AppColors.border,
            ),
          ),
          child: Row(
            children: [
              Icon(
                isMoondyne ? Icons.star : Icons.music_note_outlined,
                size: 16,
                color: isMoondyne ? AppColors.primary : AppColors.textMuted,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  line.trim(),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isMoondyne ? FontWeight.bold : FontWeight.w500,
                    color: isMoondyne ? AppColors.textPrimary : AppColors.textSecondary,
                  ),
                ),
              ),
              if (isMoondyne)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'OUR SET',
                    style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildWhatToBringList(String whatToBring) {
    // If multiline, render list items, else render formatted paragraph
    final items = whatToBring.contains('\n')
        ? whatToBring.split('\n').where((s) => s.trim().isNotEmpty).toList()
        : [whatToBring];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: items.map((item) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 2),
                child: Icon(Icons.check_circle_outline, size: 14, color: AppColors.warning),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  item.trim(),
                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.3),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
