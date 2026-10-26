import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/database/app_database.dart';
import '../../../core/providers/feature_providers.dart';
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
        title: const Text('Repertoire Catalog'),
        actions: [
          IconButton(
            icon: const Icon(Icons.camera_alt_outlined),
            tooltip: 'Scan Written Setlist Photo',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SetlistScannerScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.sync),
            tooltip: 'Sync Moondyne Catalog',
            onPressed: () async {
              final repo = ref.read(songRepositoryProvider);
              if (repo != null) {
                await repo.seedMoondyneRepertoire();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Moondyne repertoire catalog synchronized.')),
                  );
                }
              }
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add, size: 20),
        label: const Text('Add Song', style: TextStyle(fontWeight: FontWeight.bold)),
        onPressed: () {
          showDialog(
            context: context,
            builder: (_) => const SongEditDialog(),
          );
        },
      ),
      body: Column(
        children: [
          // Search & Filter Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search songs, original artists, or keys...',
                prefixIcon: const Icon(Icons.search, size: 20, color: AppColors.textMuted),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18, color: AppColors.textMuted),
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
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
            child: Row(
              children: [
                _buildFilterChip('All Songs', SongFilter.all),
                const SizedBox(width: 8),
                _buildFilterChip('Originals', SongFilter.originals, badgeColor: AppColors.originalBadge),
                const SizedBox(width: 8),
                _buildFilterChip('Covers', SongFilter.covers, badgeColor: AppColors.coverBadge),
              ],
            ),
          ),
          const SizedBox(height: 6),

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
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.music_off, size: 40, color: AppColors.textMuted),
                        const SizedBox(height: 12),
                        Text(
                          query.isNotEmpty ? 'No songs matching "$query"' : 'No songs in repertoire yet',
                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 15),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton(
                          onPressed: () async {
                            final repo = ref.read(songRepositoryProvider);
                            await repo?.seedMoondyneRepertoire();
                          },
                          child: const Text('Load Moondyne Setlist Catalog'),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final song = filtered[index];
                    return _buildSongCard(context, song);
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text('Error loading songs: $err')),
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
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.15) : AppColors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: isSelected ? color : AppColors.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? color : AppColors.textSecondary,
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildSongCard(BuildContext context, Song song) {
    return Card(
      margin: const EdgeInsets.only(bottom: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          showDialog(
            context: context,
            builder: (_) => SongEditDialog(
              songId: song.id,
              initialTitle: song.title,
              initialArtist: song.artist,
              initialIsCover: song.isCover,
              initialKey: song.songKey,
              initialTempo: song.tempo,
              initialTuning: song.tuning,
              initialNotes: song.notes,
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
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
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          song.artist,
                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: (song.isCover ? AppColors.coverBadge : AppColors.originalBadge).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: (song.isCover ? AppColors.coverBadge : AppColors.originalBadge).withValues(alpha: 0.3),
                      ),
                    ),
                    child: Text(
                      song.isCover ? 'Cover' : 'Original',
                      style: TextStyle(
                        color: song.isCover ? AppColors.coverBadge : AppColors.originalBadge,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  if (song.songKey != null && song.songKey!.isNotEmpty)
                    _buildTag(Icons.key, song.songKey!),
                  if (song.tempo != null && song.tempo! > 0)
                    _buildTag(Icons.speed, '${song.tempo} BPM'),
                  if (song.tuning != null && song.tuning!.isNotEmpty)
                    _buildTag(Icons.tune, song.tuning!),
                  _buildTag(Icons.playlist_play, '${song.timesPlayed} plays', color: AppColors.textMuted),
                ],
              ),
              if (song.notes != null && song.notes!.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  song.notes!,
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 11, fontStyle: FontStyle.italic),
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

  Widget _buildTag(IconData icon, String label, {Color? color}) {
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
          Icon(icon, size: 11, color: color ?? AppColors.textSecondary),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(color: color ?? AppColors.textSecondary, fontSize: 10, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
