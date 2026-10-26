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
                // Gig Overview Card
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
                                  if (gig.venueAddress != null && gig.venueAddress!.isNotEmpty)
                                    Text(
                                      gig.venueAddress!,
                                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                                    ),
                                ],
                              ),
                            ),
                            _buildStatusBadge(gig.status),
                          ],
                        ),
                        const SizedBox(height: 14),
                        const Divider(color: AppColors.border),
                        const SizedBox(height: 10),
                        // Schedule Details Grid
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
                                Icons.access_time,
                                'Call Time',
                                gig.callTime != null ? DateFormat('h:mm a').format(gig.callTime!) : 'TBD',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: _buildDetailTile(
                                Icons.play_arrow,
                                'Set Times',
                                gig.setStartTime != null
                                    ? '${DateFormat("h:mm a").format(gig.setStartTime!)} - ${gig.setEndTime != null ? DateFormat("h:mm a").format(gig.setEndTime!) : ""}'
                                    : 'Evening Slot',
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
                        if (gig.notes != null && gig.notes!.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          const Text('Notes & Backline:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                          const SizedBox(height: 4),
                          Text(gig.notes!, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Action Buttons (Unified matching row)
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
}
