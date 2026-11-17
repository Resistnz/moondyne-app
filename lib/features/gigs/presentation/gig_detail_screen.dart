import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/database/app_database.dart';
import '../../../core/providers/feature_providers.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../finances/presentation/finance_entry_dialog.dart';
import '../../finances/presentation/invoice_generate_dialog.dart';
import '../../photos/data/photo_repository.dart';
import '../../photos/presentation/photo_upload_sheet.dart';
import '../../photos/presentation/photo_viewer_screen.dart';
import '../../setlist_ocr/presentation/setlist_scanner_screen.dart';
import 'gig_edit_dialog.dart';

class GigDetailScreen extends ConsumerWidget {
  final String gigId;

  const GigDetailScreen({super.key, required this.gigId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gigsAsync = ref.watch(allGigsStreamProvider);
    final setlistAsync = ref.watch(setlistForGigStreamProvider(gigId));
    final theme = Theme.of(context);
    final compact = isCompactWidth(context);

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
                icon: const Icon(Icons.edit_outlined),
                tooltip: 'Edit Gig',
                onPressed: () {
                  GigEditDialog.show(context, existingGig: gig);
                },
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: AppColors.error),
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
            padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.lg, AppSpacing.screen, AppSpacing.xxxl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Payment & Outstanding Settlement Status Card
                _buildPaymentStatusCard(context, ref, gig),
                const SizedBox(height: AppSpacing.cardGap),

                // 2. Runsheet & Schedule Details
                AppSection(
                  title: 'Schedule',
                  icon: Icons.stadium_outlined,
                  iconColor: AppColors.secondary,
                  trailing: _buildStatusBadge(gig.status),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        gig.venueName,
                        style: theme.textTheme.titleMedium,
                      ),
                      if (gig.venueAddress != null && gig.venueAddress!.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Row(
                          children: [
                            const Icon(Icons.place_outlined, size: 14, color: AppColors.textSecondary),
                            const SizedBox(width: AppSpacing.xs + 2),
                            Expanded(
                              child: Text(
                                gig.venueAddress!,
                                style: theme.textTheme.bodySmall,
                              ),
                            ),
                          ],
                        ),
                      ],
                      const Divider(height: AppSpacing.xxl),

                      // Key Times Grid
                      if (compact)
                        Column(
                          children: [
                            _buildDetailTile(
                              context,
                              Icons.calendar_today,
                              'Date',
                              DateFormat('EEE, d MMM yyyy').format(gig.gigDate),
                              iconColor: AppColors.secondary,
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            _buildDetailTile(
                              context,
                              Icons.move_to_inbox_outlined,
                              'Load-in',
                              gig.loadInTime != null ? DateFormat('h:mm a').format(gig.loadInTime!) : 'TBD',
                              iconColor: AppColors.warning,
                              highlightColor: gig.loadInTime != null ? AppColors.warning : null,
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            _buildDetailTile(
                              context,
                              Icons.play_arrow,
                              'Set Time',
                              gig.setStartTime != null
                                  ? '${DateFormat("h:mm a").format(gig.setStartTime!)} - ${gig.setEndTime != null ? DateFormat("h:mm a").format(gig.setEndTime!) : ""}'
                                  : 'Evening Slot',
                              iconColor: AppColors.primary,
                              highlightColor: AppColors.primary,
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            _buildDetailTile(
                              context,
                              Icons.attach_money,
                              'Fee',
                              '\$${gig.payAmount.toStringAsFixed(0)}',
                              iconColor: AppColors.success,
                              highlightColor: AppColors.success,
                            ),
                          ],
                        )
                      else ...[
                        Row(
                          children: [
                            Expanded(
                              child: _buildDetailTile(
                                context,
                                Icons.calendar_today,
                                'Date',
                                DateFormat('EEE, d MMM yyyy').format(gig.gigDate),
                                iconColor: AppColors.secondary,
                              ),
                            ),
                            Expanded(
                              child: _buildDetailTile(
                                context,
                                Icons.move_to_inbox_outlined,
                                'Load-in',
                                gig.loadInTime != null ? DateFormat('h:mm a').format(gig.loadInTime!) : 'TBD',
                                iconColor: AppColors.warning,
                                highlightColor: gig.loadInTime != null ? AppColors.warning : null,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Row(
                          children: [
                            Expanded(
                              child: _buildDetailTile(
                                context,
                                Icons.play_arrow,
                                'Set Time',
                                gig.setStartTime != null
                                    ? '${DateFormat("h:mm a").format(gig.setStartTime!)} - ${gig.setEndTime != null ? DateFormat("h:mm a").format(gig.setEndTime!) : ""}'
                                    : 'Evening Slot',
                                iconColor: AppColors.primary,
                                highlightColor: AppColors.primary,
                              ),
                            ),
                            Expanded(
                              child: _buildDetailTile(
                                context,
                                Icons.attach_money,
                                'Fee',
                                '\$${gig.payAmount.toStringAsFixed(0)}',
                                iconColor: AppColors.success,
                                highlightColor: AppColors.success,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.cardGap),

                // 3. The Bill / Lineup & Set Times
                if (gig.otherBands != null && gig.otherBands!.trim().isNotEmpty) ...[
                  AppSection(
                    title: 'Lineup',
                    icon: Icons.groups_outlined,
                    iconColor: AppColors.secondary,
                    child: _buildLineupTimeline(context, gig.otherBands!),
                  ),
                  const SizedBox(height: AppSpacing.cardGap),
                ],

                // 4. What We Need to Bring / Backline Checklist
                if (gig.whatToBring != null && gig.whatToBring!.trim().isNotEmpty) ...[
                  AppSection(
                    title: 'Gear & Backline',
                    icon: Icons.inventory_2_outlined,
                    iconColor: AppColors.warning,
                    child: _buildWhatToBringList(context, gig.whatToBring!),
                  ),
                  const SizedBox(height: AppSpacing.cardGap),
                ],

                // 5. Notes & Tech Contact
                if (gig.notes != null && gig.notes!.isNotEmpty) ...[
                  AppSection(
                    title: 'Notes',
                    icon: Icons.notes_outlined,
                    child: Text(
                      gig.notes!,
                      style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.cardGap),
                ],

                const SizedBox(height: AppSpacing.sm),

                // Action Buttons
                if (compact)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      OutlinedButton.icon(
                        icon: const Icon(Icons.camera_alt_outlined, size: 18, color: AppColors.accent),
                        label: const Text('Scan Setlist'),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => SetlistScannerScreen(targetGigId: gig.id),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: AppSpacing.md),
                      OutlinedButton.icon(
                        icon: const Icon(Icons.picture_as_pdf, size: 18, color: AppColors.secondary),
                        label: const Text('Invoice PDF'),
                        onPressed: () {
                          InvoiceGenerateDialog.show(
                            context,
                            initialRecipient: gig.venueName,
                            initialAmount: gig.payAmount,
                            initialGigId: gig.id,
                            initialDate: gig.gigDate,
                            initialDescription: 'Live Musical Performance at ${gig.venueName}',
                          );
                        },
                      ),
                    ],
                  )
                else
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.camera_alt_outlined, size: 18, color: AppColors.accent),
                          label: const Text('Scan Setlist'),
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
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.picture_as_pdf, size: 18, color: AppColors.secondary),
                          label: const Text('Invoice PDF'),
                          onPressed: () {
                            InvoiceGenerateDialog.show(
                              context,
                              initialRecipient: gig.venueName,
                              initialAmount: gig.payAmount,
                              initialGigId: gig.id,
                              initialDate: gig.gigDate,
                              initialDescription: 'Live Musical Performance at ${gig.venueName}',
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: AppSpacing.sectionGap),

                // Setlist
                AppSection(
                  title: 'Setlist',
                  icon: Icons.queue_music_outlined,
                  trailing: TextButton.icon(
                    icon: const Icon(Icons.camera_alt_outlined, size: 18, color: AppColors.accent),
                    label: Text('Scan', style: theme.textTheme.labelLarge?.copyWith(color: AppColors.accent)),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => SetlistScannerScreen(targetGigId: gig.id),
                        ),
                      );
                    },
                  ),
                  child: setlistAsync.when(
                    data: (setlist) {
                      if (setlist.isEmpty) {
                        return EmptyState(
                          icon: Icons.library_music_outlined,
                          title: 'No setlist linked',
                          message: 'Scan a printed setlist to build the song order for this gig.',
                          action: ElevatedButton.icon(
                            icon: const Icon(Icons.camera_alt, size: 18),
                            label: const Text('Scan Setlist'),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => SetlistScannerScreen(targetGigId: gig.id),
                                ),
                              );
                            },
                          ),
                        );
                      }

                      return ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: setlist.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (context, idx) {
                          final item = setlist[idx];
                          return ListTile(
                            contentPadding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                            horizontalTitleGap: AppSpacing.md,
                            leading: CircleAvatar(
                              radius: 16,
                              backgroundColor: AppColors.surfaceLight,
                              child: Text(
                                '${item.orderIndex}',
                                style: theme.textTheme.titleSmall?.copyWith(color: AppColors.primary),
                              ),
                            ),
                            title: Text(item.songTitle),
                            subtitle: item.notes != null && item.notes!.isNotEmpty
                                ? Text(
                                    item.notes!,
                                    style: theme.textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
                                  )
                                : null,
                            trailing: item.songId != null
                                ? const Tooltip(
                                    message: 'Catalog Matched',
                                    child: Icon(Icons.check_circle_outline, color: AppColors.success, size: 18),
                                  )
                                : null,
                          );
                        },
                      );
                    },
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (e, _) => Text('Error loading setlist: $e', style: theme.textTheme.bodyMedium),
                  ),
                ),
                const SizedBox(height: AppSpacing.cardGap),

                // Stage Photos
                AppSection(
                  title: 'Stage Photos',
                  icon: Icons.photo_camera_outlined,
                  trailing: TextButton.icon(
                    icon: const Icon(Icons.add_a_photo_outlined, size: 18, color: AppColors.primary),
                    label: Text('Add', style: theme.textTheme.labelLarge?.copyWith(color: AppColors.primary)),
                    onPressed: () => PhotoUploadSheet.show(context, preselectedGigId: gig.id),
                  ),
                  child: Consumer(
                    builder: (context, ref, _) {
                      final photosAsync = ref.watch(photosForGigStreamProvider(gig.id));
                      return photosAsync.when(
                        data: (photos) {
                          if (photos.isEmpty) {
                            return InkWell(
                              onTap: () => PhotoUploadSheet.show(context, preselectedGigId: gig.id),
                              borderRadius: BorderRadius.circular(AppRadius.md),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(AppRadius.md),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: const EmptyState(
                                  icon: Icons.add_a_photo_outlined,
                                  title: 'No stage photos yet',
                                  message: 'Tap to upload',
                                ),
                              ),
                            );
                          }

                          return SizedBox(
                            height: 120,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: photos.length,
                              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
                              itemBuilder: (context, idx) {
                                final p = photos[idx];
                                return GestureDetector(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => PhotoViewerScreen(
                                          photo: PhotoFeedItem.fromGigPhoto(p, venue: gig.venueName, gigTitle: gig.title),
                                        ),
                                      ),
                                    );
                                  },
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(AppRadius.md),
                                    child: Container(
                                      width: 120,
                                      height: 120,
                                      color: AppColors.surfaceLight,
                                      child: _buildPhotoThumbnail(ref, p),
                                    ),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                        loading: () => const SizedBox(
                          height: 60,
                          child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
                        ),
                        error: (_, _) => const SizedBox.shrink(),
                      );
                    },
                  ),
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

  Widget _buildDetailTile(
    BuildContext context,
    IconData icon,
    String title,
    String value, {
    Color? highlightColor,
    Color? iconColor,
  }) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 18, color: iconColor ?? AppColors.textMuted),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title.toUpperCase(), style: theme.textTheme.labelSmall),
              const SizedBox(height: 2),
              Text(
                value,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: highlightColor ?? AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color = AppColors.info;
    if (status == 'confirmed') color = AppColors.success;
    if (status == 'completed') color = AppColors.primary;
    if (status == 'cancelled') color = AppColors.error;

    return AppBadge(label: status.toUpperCase(), color: color);
  }

  Widget _buildPaymentStatusCard(BuildContext context, WidgetRef ref, Gig gig) {
    final theme = Theme.of(context);
    final isPaid = gig.isPaid;
    final isPast = gig.gigDate.isBefore(DateTime.now()) || gig.status == 'completed';

    if (isPaid) {
      return Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.success.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.success.withValues(alpha: 0.35)),
        ),
        child: Row(
          children: [
            const Icon(Icons.check_circle_outline, color: AppColors.success, size: 20),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                'Paid • \$${gig.payAmount.toStringAsFixed(0)}',
                style: theme.textTheme.titleSmall?.copyWith(color: AppColors.success),
              ),
            ),
            TextButton(
              onPressed: () async {
                final repo = ref.read(gigRepositoryProvider);
                await repo?.markGigPaymentStatus(gig.id, false);
              },
              child: Text(
                'Undo',
                style: theme.textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
              ),
            ),
          ],
        ),
      );
    }

    if (isPast) {
      // Completed gig but awaiting payment from venue
      return Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.warning.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.warning.withValues(alpha: 0.35)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.pending_actions, color: AppColors.warning, size: 20),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    'Pending • \$${gig.payAmount.toStringAsFixed(0)}',
                    style: theme.textTheme.titleSmall?.copyWith(color: AppColors.warning),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.warning,
                      side: const BorderSide(color: AppColors.warning),
                    ),
                    icon: const Icon(Icons.receipt_long, size: 18, color: AppColors.warning),
                    label: const Text('Invoice'),
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (_) => FinanceEntryDialog(
                          initialTitle: 'Invoice: ${gig.title}',
                          initialType: 'income',
                          initialInvoiceStatus: 'pending',
                          initialAmount: gig.payAmount,
                          initialCategory: 'Gig',
                          initialGigId: gig.id,
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.success,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.check, size: 18),
                    label: const Text('Mark Paid'),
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
                ),
              ],
            ),
          ],
        ),
      );
    }

    // Future upcoming gig
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(Icons.hourglass_bottom_rounded, color: AppColors.accent, size: 20),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              'Agreed Fee: \$${gig.payAmount.toStringAsFixed(0)}',
              style: theme.textTheme.titleSmall,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLineupTimeline(BuildContext context, String otherBands) {
    final theme = Theme.of(context);
    final lines = otherBands.split('\n').where((l) => l.trim().isNotEmpty).toList();

    return Column(
      children: lines.map((line) {
        final isMoondyne = line.toLowerCase().contains('moondyne') || line.toLowerCase().contains('us');
        return Container(
          margin: const EdgeInsets.only(bottom: AppSpacing.sm),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm + 2),
          decoration: BoxDecoration(
            color: isMoondyne ? AppColors.primary.withValues(alpha: 0.14) : AppColors.surfaceLight,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: isMoondyne ? AppColors.primary.withValues(alpha: 0.35) : AppColors.border,
            ),
          ),
          child: Row(
            children: [
              Icon(
                isMoondyne ? Icons.star : Icons.music_note_outlined,
                size: 18,
                color: isMoondyne ? AppColors.primary : AppColors.textMuted,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  line.trim(),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: isMoondyne ? FontWeight.w600 : FontWeight.normal,
                    color: isMoondyne ? AppColors.textPrimary : AppColors.textSecondary,
                  ),
                ),
              ),
              if (isMoondyne) ...[
                const SizedBox(width: AppSpacing.sm),
                const AppBadge(label: 'OUR SET', color: AppColors.primary, compact: true),
              ],
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildWhatToBringList(BuildContext context, String whatToBring) {
    final theme = Theme.of(context);
    // If multiline, render list items, else render formatted paragraph
    final items = whatToBring.contains('\n')
        ? whatToBring.split('\n').where((s) => s.trim().isNotEmpty).toList()
        : [whatToBring];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: items.map((item) {
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 2),
                child: Icon(Icons.check_circle_outline, size: 16, color: AppColors.warning),
              ),
              const SizedBox(width: AppSpacing.sm + 2),
              Expanded(
                child: Text(
                  item.trim(),
                  style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPhotoThumbnail(WidgetRef ref, GigPhoto photo) {
    return FutureBuilder<String>(
      future: ref.read(photoRepositoryProvider)?.getThumbnailUrl(photo.id),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(
            child: SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
            ),
          );
        }
        final url = snapshot.data!;
        return FutureBuilder<String?>(
          future: ref.read(secureStorageProvider).getServerToken(),
          builder: (context, tokenSnap) {
            final token = tokenSnap.data ?? '';
            return Image.network(
              url,
              headers: token.isNotEmpty ? {'Authorization': 'Bearer $token'} : null,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const Center(
                child: Icon(Icons.broken_image, color: AppColors.textSecondary, size: 24),
              ),
            );
          },
        );
      },
    );
  }
}