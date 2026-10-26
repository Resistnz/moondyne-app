import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/database/app_database.dart';
import '../../../core/providers/feature_providers.dart';
import 'gig_detail_screen.dart';
import 'gig_edit_dialog.dart';

class GigListScreen extends ConsumerStatefulWidget {
  const GigListScreen({super.key});

  @override
  ConsumerState<GigListScreen> createState() => _GigListScreenState();
}

class _GigListScreenState extends ConsumerState<GigListScreen> {
  bool _showUpcomingOnly = true;

  @override
  Widget build(BuildContext context) {
    final gigsAsync = ref.watch(allGigsStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gigs & Performances'),
        actions: [
          IconButton(
            icon: const Icon(Icons.sync),
            tooltip: 'Reseed Moondyne Gigs',
            onPressed: () async {
              final repo = ref.read(gigRepositoryProvider);
              await repo?.seedInitialGigs();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Moondyne gig schedule synchronized.')),
                );
              }
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add, size: 20),
        label: const Text('Book Gig', style: TextStyle(fontWeight: FontWeight.bold)),
        onPressed: () {
          showDialog(
            context: context,
            builder: (_) => const GigEditDialog(),
          );
        },
      ),
      body: Column(
        children: [
          // Filter Tabs (Upcoming vs Past)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: _buildTabButton('Upcoming Shows', _showUpcomingOnly, () {
                    setState(() => _showUpcomingOnly = true);
                  }),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildTabButton('Past Shows', !_showUpcomingOnly, () {
                    setState(() => _showUpcomingOnly = false);
                  }),
                ),
              ],
            ),
          ),

          // Gigs List
          Expanded(
            child: gigsAsync.when(
              data: (allGigs) {
                final now = DateTime.now().subtract(const Duration(hours: 6));
                final filtered = allGigs.where((g) {
                  if (_showUpcomingOnly) {
                    return g.gigDate.isAfter(now);
                  } else {
                    return g.gigDate.isBefore(now);
                  }
                }).toList();

                if (filtered.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.event_busy, size: 40, color: AppColors.textMuted),
                        const SizedBox(height: 12),
                        Text(
                          _showUpcomingOnly ? 'No upcoming gigs booked.' : 'No past gig history recorded.',
                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 15),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton(
                          onPressed: () async {
                            final repo = ref.read(gigRepositoryProvider);
                            await repo?.seedInitialGigs();
                          },
                          child: const Text('Load Moondyne Gig Calendar'),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final gig = filtered[index];
                    return _buildGigCard(context, gig);
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error loading gigs: $e')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton(String label, bool isSelected, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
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

  Widget _buildGigCard(BuildContext context, Gig gig) {
    final monthStr = DateFormat('MMM').format(gig.gigDate).toUpperCase();
    final dayStr = DateFormat('d').format(gig.gigDate);

    return Card(
      margin: const EdgeInsets.only(bottom: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => GigDetailScreen(gigId: gig.id),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Date Box
              Container(
                width: 50,
                padding: const EdgeInsets.symmetric(vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    Text(
                      monthStr,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      dayStr,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),

              // Gig Information
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            gig.title,
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                          ),
                        ),
                        if (gig.payAmount > 0)
                          Text(
                            '\$${gig.payAmount.toStringAsFixed(0)}',
                            style: const TextStyle(
                              color: AppColors.success,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        const Icon(Icons.location_on, size: 12, color: AppColors.textMuted),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            gig.venueName,
                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        if (gig.loadInTime != null)
                          _buildMiniBadge(Icons.move_to_inbox, 'Load ${DateFormat("h:mm a").format(gig.loadInTime!)}'),
                        if (gig.callTime != null)
                          _buildMiniBadge(Icons.alarm, 'Call ${DateFormat("h:mm a").format(gig.callTime!)}'),
                        if (gig.setStartTime != null)
                          _buildMiniBadge(Icons.music_note, 'Set ${DateFormat("h:mm a").format(gig.setStartTime!)}'),
                        if (!gig.gigDate.isAfter(DateTime.now())) ...[
                          if (!gig.isPaid)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.warning.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: AppColors.warning.withValues(alpha: 0.35), width: 0.5),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.pending_actions, size: 10, color: AppColors.warning),
                                  SizedBox(width: 4),
                                  Text('Pending Invoice', style: TextStyle(color: AppColors.warning, fontSize: 10, fontWeight: FontWeight.bold)),
                                ],
                              ),
                            )
                          else
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.success.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: AppColors.success.withValues(alpha: 0.35), width: 0.5),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.check, size: 10, color: AppColors.success),
                                  SizedBox(width: 4),
                                  Text('Paid', style: TextStyle(color: AppColors.success, fontSize: 10, fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMiniBadge(IconData icon, String text) {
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
          Icon(icon, size: 10, color: AppColors.textMuted),
          const SizedBox(width: 4),
          Text(text, style: const TextStyle(color: AppColors.textMuted, fontSize: 10)),
        ],
      ),
    );
  }
}
