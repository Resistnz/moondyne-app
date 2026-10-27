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
        title: const Text('Gigs'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showDialog(
            context: context,
            builder: (_) => const GigEditDialog(),
          );
        },
        child: const Icon(Icons.add, size: 24),
      ),
      body: Column(
        children: [
          // Filter Tabs (Upcoming vs Past)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
            child: Row(
              children: [
                Expanded(
                  child: _buildTabButton('Upcoming', _showUpcomingOnly, () {
                    setState(() => _showUpcomingOnly = true);
                  }),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildTabButton('Past', !_showUpcomingOnly, () {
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
                        const Icon(Icons.stadium_outlined, size: 36, color: AppColors.textMuted),
                        const SizedBox(height: 10),
                        Text(
                          _showUpcomingOnly ? 'No Upcoming Gigs' : 'No Past Shows',
                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 14, fontWeight: FontWeight.w600),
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
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.secondary.withValues(alpha: 0.18) : AppColors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: isSelected ? AppColors.secondary : AppColors.border),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? AppColors.secondary : AppColors.textMuted,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            fontSize: 12,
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
        borderRadius: BorderRadius.circular(10),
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
              // Date Box (Electric Cyan Accent)
              Container(
                width: 46,
                padding: const EdgeInsets.symmetric(vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.secondary.withValues(alpha: 0.25)),
                ),
                child: Column(
                  children: [
                    Text(
                      monthStr,
                      style: const TextStyle(
                        color: AppColors.secondary,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                    Text(
                      dayStr,
                      style: const TextStyle(
                        fontSize: 16,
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
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                          ),
                        ),
                        if (gig.payAmount > 0)
                          Text(
                            '\$${gig.payAmount.toStringAsFixed(0)}',
                            style: const TextStyle(
                              color: AppColors.success,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(Icons.location_on, size: 11, color: AppColors.textMuted),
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
                          _buildMiniBadge(Icons.move_to_inbox, DateFormat("h:mm a").format(gig.loadInTime!), AppColors.secondary),
                        if (gig.callTime != null)
                          _buildMiniBadge(Icons.alarm, DateFormat("h:mm a").format(gig.callTime!), AppColors.warning),
                        if (gig.setStartTime != null)
                          _buildMiniBadge(Icons.play_circle_outline, DateFormat("h:mm a").format(gig.setStartTime!), AppColors.accent),
                        if (!gig.gigDate.isAfter(DateTime.now())) ...[
                          if (!gig.isPaid)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                              decoration: BoxDecoration(
                                color: AppColors.warning.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text('Pending', style: TextStyle(color: AppColors.warning, fontSize: 9, fontWeight: FontWeight.bold)),
                            )
                          else
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                              decoration: BoxDecoration(
                                color: AppColors.success.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text('Paid', style: TextStyle(color: AppColors.success, fontSize: 9, fontWeight: FontWeight.bold)),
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

  Widget _buildMiniBadge(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: color),
          const SizedBox(width: 3),
          Text(text, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
