import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/database/app_database.dart';
import '../../../core/providers/feature_providers.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/widgets/app_widgets.dart';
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
        leading: const DrawerMenuButton(),
        title: const Text('Gigs'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          GigEditDialog.show(context);
        },
        child: const Icon(Icons.add, size: 24),
      ),
      body: Column(
        children: [
          // Filter Tabs (Upcoming vs Past)
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.sm, AppSpacing.screen, AppSpacing.sm),
            child: Row(
              children: [
                Expanded(
                  child: _buildTabButton('Upcoming', _showUpcomingOnly, () {
                    setState(() => _showUpcomingOnly = true);
                  }),
                ),
                const SizedBox(width: AppSpacing.md),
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
                    child: EmptyState(
                      icon: Icons.stadium_outlined,
                      title: _showUpcomingOnly ? 'No Upcoming Gigs' : 'No Past Shows',
                      message: _showUpcomingOnly
                          ? 'New gigs you add will appear here.'
                          : 'Completed shows will appear here.',
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.xs, AppSpacing.screen, 96),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final gig = filtered[index];
                    return _buildGigCard(context, gig);
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(
                child: Text('Error loading gigs: $e', style: Theme.of(context).textTheme.bodyMedium),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton(String label, bool isSelected, VoidCallback onTap) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.secondary.withValues(alpha: 0.14) : AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: isSelected ? AppColors.secondary : AppColors.border),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: theme.textTheme.labelLarge?.copyWith(
            color: isSelected ? AppColors.secondary : AppColors.textMuted,
          ),
        ),
      ),
    );
  }

  Widget _buildGigCard(BuildContext context, Gig gig) {
    final theme = Theme.of(context);
    final monthStr = DateFormat('MMM').format(gig.gigDate).toUpperCase();
    final dayStr = DateFormat('d').format(gig.gigDate);

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.cardGap),
      child: InkWell(
        borderRadius: AppRadius.card,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => GigDetailScreen(gigId: gig.id),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Date Box (eucalyptus accent)
              Container(
                width: 52,
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: AppColors.secondary.withValues(alpha: 0.25)),
                ),
                child: Column(
                  children: [
                    Text(
                      monthStr,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: AppColors.secondary,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      dayStr,
                      style: theme.textTheme.headlineSmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.lg),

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
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                        if (gig.payAmount > 0)
                          Text(
                            '\$${gig.payAmount.toStringAsFixed(0)}',
                            style: theme.textTheme.titleSmall?.copyWith(color: AppColors.success),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        const Icon(Icons.location_on, size: 14, color: AppColors.textMuted),
                        const SizedBox(width: AppSpacing.xs + 2),
                        Expanded(
                          child: Text(
                            gig.venueName,
                            style: theme.textTheme.bodySmall,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm + 2),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs + 2,
                      children: [
                        if (gig.loadInTime != null)
                          AppBadge(
                            label: DateFormat("h:mm a").format(gig.loadInTime!),
                            color: AppColors.secondary,
                            icon: Icons.move_to_inbox,
                            compact: true,
                          ),
                        if (gig.callTime != null)
                          AppBadge(
                            label: DateFormat("h:mm a").format(gig.callTime!),
                            color: AppColors.warning,
                            icon: Icons.alarm,
                            compact: true,
                          ),
                        if (gig.setStartTime != null)
                          AppBadge(
                            label: DateFormat("h:mm a").format(gig.setStartTime!),
                            color: AppColors.accent,
                            icon: Icons.play_circle_outline,
                            compact: true,
                          ),
                        if (!gig.gigDate.isAfter(DateTime.now())) ...[
                          if (!gig.isPaid)
                            const AppBadge(label: 'Pending', color: AppColors.warning, compact: true)
                          else
                            const AppBadge(label: 'Paid', color: AppColors.success, compact: true),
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
}