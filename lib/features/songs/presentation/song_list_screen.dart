import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/database/app_database.dart';
import '../../../core/providers/feature_providers.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../setlist_ocr/presentation/setlist_scanner_screen.dart';
import 'song_edit_dialog.dart';

enum SongFilter { all, originals, covers }

class SongListScreen extends ConsumerStatefulWidget {
  const SongListScreen({super.key});

  @override
  ConsumerState<SongListScreen> createState() => _SongListScreenState();
}

class _SongListScreenState extends ConsumerState<SongListScreen> {
  final TextEditingController _searchController = TextEditingController();
  SongFilter _selectedFilter = SongFilter.all;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final songsAsync = ref.watch(allSongsStreamProvider);

    return Scaffold(
      appBar: AppBar(
        leading: const DrawerMenuButton(),
        title: const Text('Songs'),
        actions: [
          IconButton(
            icon: const Icon(Icons.camera_alt_outlined),
            tooltip: 'Scan Setlist',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SetlistScannerScreen()),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          SongEditDialog.show(context);
        },
        child: const Icon(Icons.add, size: 24),
      ),
      body: Column(
        children: [
          // Search & Filter Header
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.sm, AppSpacing.screen, AppSpacing.sm),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search songs, artists...',
                prefixIcon: const Icon(Icons.search, size: 20, color: AppColors.textMuted),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18, color: AppColors.textMuted),
                        tooltip: 'Clear search',
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                      )
                    : null,
              ),
            ),
          ),

          // Filter Segment Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen, vertical: AppSpacing.xs),
            child: Row(
              children: [
                _buildFilterChip('All', SongFilter.all),
                const SizedBox(width: AppSpacing.sm),
                _buildFilterChip('Originals', SongFilter.originals, badgeColor: AppColors.originalBadge),
                const SizedBox(width: AppSpacing.sm),
                _buildFilterChip('Covers', SongFilter.covers, badgeColor: AppColors.coverBadge),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),

          // Songs List
          Expanded(
            child: songsAsync.when(
              data: (allSongs) {
                final query = _searchController.text.trim().toLowerCase();
                final filtered = allSongs.where((s) {
                  if (_selectedFilter == SongFilter.originals && s.isCover) return false;
                  if (_selectedFilter == SongFilter.covers && !s.isCover) return false;
                  if (query.isNotEmpty) {
                    final matchTitle = s.title.toLowerCase().contains(query);
                    final matchArtist = s.artist.toLowerCase().contains(query);
                    final matchKey = s.songKey?.toLowerCase().contains(query) ?? false;
                    return matchTitle || matchArtist || matchKey;
                  }
                  return true;
                }).toList();

                if (filtered.isEmpty) {
                  return Center(
                    child: EmptyState(
                      icon: Icons.music_off,
                      title: query.isNotEmpty ? 'No songs matching "$query"' : 'No songs found',
                      message: query.isNotEmpty
                          ? 'Try a different search or filter.'
                          : 'Tap + to add your first song.',
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.xs, AppSpacing.screen, 96),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final song = filtered[index];
                    return _buildSongCard(context, song);
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(
                child: Text('Error loading songs: $err', style: Theme.of(context).textTheme.bodyMedium),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, SongFilter filter, {Color? badgeColor}) {
    final isSelected = _selectedFilter == filter;
    final color = badgeColor ?? AppColors.primary;
    return InkWell(
      onTap: () => setState(() => _selectedFilter = filter),
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.14) : AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          border: Border.all(color: isSelected ? color : AppColors.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? color : AppColors.textSecondary,
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildSongCard(BuildContext context, Song song) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.cardGap),
      child: InkWell(
        borderRadius: AppRadius.card,
        onTap: () {
          SongEditDialog.show(
            context,
            songId: song.id,
            initialTitle: song.title,
            initialArtist: song.artist,
            initialIsCover: song.isCover,
            initialKey: song.songKey,
            initialTempo: song.tempo,
            initialTuning: song.tuning,
            initialNotes: song.notes,
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          song.title,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          song.artist,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  AppBadge(
                    label: song.isCover ? 'Cover' : 'Original',
                    color: song.isCover ? AppColors.coverBadge : AppColors.originalBadge,
                    compact: true,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm + 2),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs + 2,
                children: [
                  if (song.songKey != null && song.songKey!.isNotEmpty)
                    AppBadge(label: song.songKey!, color: AppColors.textSecondary, icon: Icons.key, compact: true),
                  if (song.tempo != null && song.tempo! > 0)
                    AppBadge(label: '${song.tempo} BPM', color: AppColors.textSecondary, icon: Icons.speed, compact: true),
                  if (song.tuning != null && song.tuning!.isNotEmpty)
                    AppBadge(label: song.tuning!, color: AppColors.textSecondary, icon: Icons.tune, compact: true),
                  AppBadge(
                    label: '${song.timesPlayed} plays',
                    color: AppColors.textMuted,
                    icon: Icons.playlist_play,
                    compact: true,
                  ),
                ],
              ),
              if (song.notes != null && song.notes!.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  song.notes!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textMuted,
                    fontStyle: FontStyle.italic,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}