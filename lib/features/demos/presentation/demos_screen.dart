import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/database/app_database.dart';
import '../../../core/providers/feature_providers.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../settings/presentation/connections_page.dart';
import '../services/dropbox_service.dart';
import 'demo_meta.dart';
import 'demo_sheets.dart';

/// Outstanding song demos detected from Dropbox: listen, leave feedback,
/// tag writers / kind / song, and drag-order what to work on next.
class DemosScreen extends ConsumerStatefulWidget {
  const DemosScreen({super.key});

  @override
  ConsumerState<DemosScreen> createState() => _DemosScreenState();
}

class _DemosScreenState extends ConsumerState<DemosScreen> {
  bool? _configured;
  bool _scanning = false;
  String _scope = 'outstanding';
  String _sort = 'mine';
  String? _songFilter;

  @override
  void initState() {
    super.initState();
    _refreshConfig(scan: true);
  }

  Future<void> _refreshConfig({bool scan = false}) async {
    final dropbox = ref.read(dropboxServiceProvider);
    final configured = await dropbox.isConfigured;
    if (!mounted) return;
    setState(() => _configured = configured);
    if (configured && scan) await _scan();
  }

  Future<void> _scan() async {
    final repo = ref.read(demoRepositoryProvider);
    final dropbox = ref.read(dropboxServiceProvider);
    if (repo == null) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _scanning = true);
    try {
      final added = await repo.importFromDropbox(dropbox);
      if (!mounted) return;
      if (added > 0) {
        messenger.showSnackBar(SnackBar(
          content: Text('$added new demos detected.'),
          duration: const Duration(seconds: 2),
        ));
      }
    } on DropboxAuthException {
      if (!mounted) return;
      setState(() => _configured = false);
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Dropbox token invalid — update it in Settings.'),
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      if (mounted) {
        messenger.showSnackBar(SnackBar(
          content: Text('Scan failed: $e'),
          duration: const Duration(seconds: 2),
        ));
      }
    } finally {
      if (mounted) setState(() => _scanning = false);
    }
  }

  Future<void> _openSettings() async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => const ConnectionsPage()));
    await _refreshConfig(scan: true);
  }

  Future<void> _play(Demo demo) async {
    final dropbox = ref.read(dropboxServiceProvider);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final link = await dropbox.temporaryLink(demo.dropboxPath);
      await launchUrl(Uri.parse(link), mode: LaunchMode.externalApplication);
    } catch (_) {
      messenger.showSnackBar(const SnackBar(content: Text('Could not open file')));
    }
  }

  Future<void> _confirmRemove(Demo demo) async {
    final repo = ref.read(demoRepositoryProvider);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove demo?'),
        content: const Text('This removes the card for everyone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirm == true) await repo?.deleteDemo(demo.id);
  }

  void _onReorder(int oldIndex, int newIndex, List<Demo> visible, List<Demo> allDemos, DemoRanking? myRanking, String member) {
    // onReorderItem already adjusts newIndex for the removed item.
    final repo = ref.read(demoRepositoryProvider);
    if (repo == null) return;
    final full = repo.effectiveOrder(myRanking, allDemos);
    final visibleIds = visible.map((d) => d.id).toSet();
    final orderedVisible = full.where((id) => visibleIds.contains(id)).toList();
    if (oldIndex >= orderedVisible.length) return;
    final moved = orderedVisible.removeAt(oldIndex);
    orderedVisible.insert(newIndex, moved);
    final it = orderedVisible.iterator;
    final newFull = full.map((id) {
      if (visibleIds.contains(id)) {
        it.moveNext();
        return it.current;
      }
      return id;
    }).toList();
    repo.saveOrder(member, newFull);
  }

  @override
  Widget build(BuildContext context) {
    final appBar = AppBar(
      leading: const DrawerMenuButton(),
      title: const Text('Demos'),
      actions: [
        IconButton(
          tooltip: 'Scan Dropbox',
          icon: _scanning
              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.refresh, size: 22),
          onPressed: _scanning ? null : _scan,
        ),
      ],
    );

    if (_configured == null) {
      return Scaffold(appBar: appBar, body: const Center(child: CircularProgressIndicator()));
    }

    if (_configured == false) {
      return Scaffold(
        appBar: appBar,
        body: Center(
          child: EmptyState(
            icon: Icons.cloud_outlined,
            title: 'Connect Dropbox',
            message: 'Auto-detect demos from your Dropbox folders.',
            action: FilledButton.icon(
              onPressed: _openSettings,
              icon: const Icon(Icons.settings_outlined, size: 18),
              label: const Text('Open Settings'),
            ),
          ),
        ),
      );
    }

    final demosAsync = ref.watch(demosStreamProvider);
    final feedback = ref.watch(demoFeedbackStreamProvider).value ?? [];
    final rankings = ref.watch(demoRankingsStreamProvider).value ?? [];
    final members = ref.watch(bandMembersStreamProvider).value ?? [];
    final songs = ref.watch(allSongsStreamProvider).value ?? [];
    final member = ref.watch(activeMemberProvider);
    final repo = ref.watch(demoRepositoryProvider);

    return Scaffold(
      appBar: appBar,
      body: demosAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => EmptyState(
          icon: Icons.error_outline,
          title: 'Could not load demos',
          message: '$e',
          action: FilledButton(onPressed: _scan, child: const Text('Retry')),
        ),
        data: (demos) {
          if (demos.isEmpty) {
            return EmptyState(
              icon: Icons.audio_file_outlined,
              title: 'No demos yet',
              message: 'Drop files into your watched folders, then scan.',
              action: FilledButton.icon(
                onPressed: _scanning ? null : _scan,
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text('Scan now'),
              ),
            );
          }

          final feedbackByDemo = <String, List<DemoFeedbackData>>{};
          for (final f in feedback) {
            feedbackByDemo.putIfAbsent(f.demoId, () => []).add(f);
          }
          bool isOutstanding(Demo d) =>
              !(feedbackByDemo[d.id]?.any((f) => f.member == member) ?? false);

          final outstandingCount = demos.where(isOutstanding).length;

          // Scope + song filters
          var visible = demos.where((d) {
            if (_scope == 'outstanding' && !isOutstanding(d)) return false;
            if (_songFilter != null && d.songId != _songFilter) return false;
            return true;
          }).toList();

          // Sorting
          final myRanking = rankings.where((r) => r.member == member).firstOrNull;
          if (_sort == 'mine' && repo != null) {
            final order = repo.effectiveOrder(myRanking, demos);
            final rank = {for (var i = 0; i < order.length; i++) order[i]: i};
            visible.sort((a, b) => (rank[a.id] ?? 1 << 30).compareTo(rank[b.id] ?? 1 << 30));
          } else if (_sort == 'band' && rankings.isNotEmpty && repo != null) {
            final scores = <String, double>{};
            final counts = <String, int>{};
            for (final r in rankings) {
              final order = repo.effectiveOrder(r, demos);
              final denom = order.length > 1 ? order.length - 1 : 1;
              for (var i = 0; i < order.length; i++) {
                scores[order[i]] = (scores[order[i]] ?? 0) + i / denom;
                counts[order[i]] = (counts[order[i]] ?? 0) + 1;
              }
            }
            double score(Demo d) => (counts[d.id] ?? 0) == 0 ? 1.0 : scores[d.id]! / counts[d.id]!;
            visible.sort((a, b) {
              final c = score(a).compareTo(score(b));
              return c != 0 ? c : b.detectedAt.compareTo(a.detectedAt);
            });
          } else {
            visible.sort((a, b) => b.detectedAt.compareTo(a.detectedAt));
          }

          final linkedSongIds = demos.map((d) => d.songId).whereType<String>().toSet();
          final linkedSongs = songs.where((s) => linkedSongIds.contains(s.id)).toList();
          final songTitles = {for (final s in songs) s.id: s.title};

          return RefreshIndicator(
            onRefresh: _scan,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.sm, AppSpacing.screen, 0),
                  child: Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      ChoiceChip(
                        label: Text('Outstanding ($outstandingCount)'),
                        selected: _scope == 'outstanding',
                        onSelected: (_) => setState(() => _scope = 'outstanding'),
                      ),
                      ChoiceChip(
                        label: const Text('All'),
                        selected: _scope == 'all',
                        onSelected: (_) => setState(() => _scope = 'all'),
                      ),
                      PopupMenuButton<String>(
                        tooltip: 'Sort',
                        onSelected: (v) => setState(() => _sort = v),
 itemBuilder: (_) => [
                          _sortEntry('mine', 'My order'),
                          _sortEntry('band', 'Band focus'),
                          _sortEntry('newest', 'Newest'),
                        ],
                        child: _FilterPill(
                          icon: Icons.sort,
                          label: _sort == 'mine' ? 'My order' : (_sort == 'band' ? 'Band focus' : 'Newest'),
                        ),
                      ),
                      PopupMenuButton<String>(
                        tooltip: 'Filter by song',
                        onSelected: (v) => setState(() => _songFilter = v.isEmpty ? null : v),
                        itemBuilder: (_) => [
                          const PopupMenuItem(value: '', child: Text('All songs')),
                          ...linkedSongs.map((s) => PopupMenuItem(value: s.id, child: Text(s.title))),
                        ],
                        child: _FilterPill(
                          icon: Icons.music_note_outlined,
                          label: _songFilter == null ? 'All songs' : (songTitles[_songFilter] ?? 'Song'),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: visible.isEmpty
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [
                            EmptyState(
                              icon: Icons.check_circle_outline,
                              title: _scope == 'outstanding' ? 'All caught up' : 'No matches',
                              message: _scope == 'outstanding' ? 'You\u2019ve reviewed every demo.' : 'Try a different filter.',
                            ),
                          ],
                        )
                      : _sort == 'mine'
                          ? ReorderableListView.builder(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.md, AppSpacing.screen, 96),
                              buildDefaultDragHandles: false,
                              itemCount: visible.length,
                              onReorderItem: (oldI, newI) => _onReorder(oldI, newI, visible, demos, myRanking, member),
                              itemBuilder: (context, i) => _buildCard(
                                visible[i],
                                index: i,
                                isOutstanding: isOutstanding(visible[i]),
                                feedbackCount: feedbackByDemo[visible[i].id]?.length ?? 0,
                                memberCount: members.length,
                                songTitle: visible[i].songId != null ? songTitles[visible[i].songId] : null,
                                members: members,
                                reorderable: true,
                              ),
                            )
                          : ListView.builder(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.md, AppSpacing.screen, 96),
                              itemCount: visible.length,
                              itemBuilder: (context, i) => _buildCard(
                                visible[i],
                                index: i,
                                isOutstanding: isOutstanding(visible[i]),
                                feedbackCount: feedbackByDemo[visible[i].id]?.length ?? 0,
                                memberCount: members.length,
                                songTitle: visible[i].songId != null ? songTitles[visible[i].songId] : null,
                                members: members,
                                reorderable: false,
                              ),
                            ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  PopupMenuItem<String> _sortEntry(String value, String label) {
    return PopupMenuItem(
      value: value,
      child: Row(
        children: [
          Expanded(child: Text(label)),
          if (_sort == value) const Icon(Icons.check, size: 18, color: AppColors.primaryLight),
        ],
      ),
    );
  }

  Widget _buildCard(
    Demo demo, {
    required int index,
    required bool isOutstanding,
    required int feedbackCount,
    required int memberCount,
    required String? songTitle,
    required List<BandMember> members,
    required bool reorderable,
  }) {
    final authors = decodeAuthors(demo.authors);
    final ownFeedback = (ref.read(demoFeedbackStreamProvider).value ?? [])
        .any((f) => f.demoId == demo.id && f.member == ref.read(activeMemberProvider));
    final color = kindColor(demo.kind);

    Color memberColor(String name) {
      final m = members.where((m) => m.name == name).firstOrNull;
      return m != null ? Color(m.avatarColorValue) : AppColors.textMuted;
    }

    return Card(
      key: ValueKey(demo.id),
      margin: const EdgeInsets.only(bottom: AppSpacing.cardGap),
      child: InkWell(
        borderRadius: AppRadius.card,
        onTap: () => showDemoSheet(context, FeedbackSheet(demo: demo)),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(demo.fileType == 'chart' ? Icons.description_outlined : Icons.audio_file_outlined, size: 20, color: color),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      demo.title,
                      style: Theme.of(context).textTheme.titleSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  isOutstanding
                      ? const AppBadge(label: 'Outstanding', color: AppColors.warning)
                      : AppBadge(
                          label: '$feedbackCount/$memberCount',
                          color: AppColors.success,
                          icon: Icons.check,
                          compact: true,
                        ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  InkWell(
                    borderRadius: AppRadius.badge,
                    onTap: () => showDemoSheet(context, KindSheet(demo: demo)),
                    child: AppBadge(label: kindLabel(demo.kind), color: color, icon: kindIcon(demo.kind), compact: true),
                  ),
                  InkWell(
                    borderRadius: AppRadius.badge,
                    onTap: () => showDemoSheet(context, SongPickerSheet(demo: demo)),
                    child: songTitle != null
                        ? AppBadge(label: songTitle, color: AppColors.info, icon: Icons.music_note, compact: true)
                        : const AppBadge(label: 'Link song', color: AppColors.textMuted, compact: true),
                  ),
                  InkWell(
                    borderRadius: AppRadius.badge,
                    onTap: () => showDemoSheet(context, AuthorsSheet(demo: demo)),
                    child: authors.isEmpty
                        ? const AppBadge(label: 'Writers', color: AppColors.textMuted, compact: true)
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              for (final a in authors.take(4))
                                Padding(
                                  padding: const EdgeInsets.only(right: 4),
                                  child: CircleAvatar(
                                    radius: 11,
                                    backgroundColor: memberColor(a),
                                    child: Text(
                                      a.isNotEmpty ? a[0] : '?',
                                      style: const TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () => _play(demo),
                          icon: const Icon(Icons.play_arrow, size: 18),
                          label: const Text('Play'),
                        ),
                        FilledButton.icon(
                          onPressed: () => showDemoSheet(context, FeedbackSheet(demo: demo)),
                          icon: const Icon(Icons.rate_review_outlined, size: 18),
                          label: Text(ownFeedback ? 'Edit feedback' : 'Feedback'),
                        ),
                      ],
                    ),
                  ),
                  if (reorderable)
                    ReorderableDragStartListener(
                      index: index,
                      child: const Padding(
                        padding: EdgeInsets.all(AppSpacing.sm),
                        child: Icon(Icons.drag_handle, size: 22, color: AppColors.textMuted),
                      ),
                    ),
                  PopupMenuButton<String>(
                    tooltip: 'More',
                    icon: const Icon(Icons.more_vert, size: 20, color: AppColors.textMuted),
                    onSelected: (_) => _confirmRemove(demo),
                    itemBuilder: (_) => [
                      const PopupMenuItem(value: 'remove', child: Text('Remove demo')),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final IconData icon;
  final String label;

  const _FilterPill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: AppRadius.field,
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.textSecondary),
          const SizedBox(width: 6),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 110),
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(color: AppColors.textPrimary),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const Icon(Icons.arrow_drop_down, size: 18, color: AppColors.textMuted),
        ],
      ),
    );
  }
}
