import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/database/app_database.dart';
import '../../../core/providers/feature_providers.dart';
import '../../../core/theme/design_tokens.dart';
import 'demo_meta.dart';

Future<void> showDemoSheet(BuildContext context, Widget sheet) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => sheet,
  );
}

class _SheetFrame extends StatelessWidget {
  final String title;
  final Widget child;

  const _SheetFrame({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: AppSpacing.screen,
          right: AppSpacing.screen,
          top: AppSpacing.lg,
          bottom: MediaQuery.viewInsetsOf(context).bottom + AppSpacing.xl,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 22),
                    tooltip: 'Close',
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

/// Band feedback on a demo: everyone's notes plus the active member's editor.
class FeedbackSheet extends ConsumerStatefulWidget {
  final Demo demo;

  const FeedbackSheet({super.key, required this.demo});

  @override
  ConsumerState<FeedbackSheet> createState() => _FeedbackSheetState();
}

class _FeedbackSheetState extends ConsumerState<FeedbackSheet> {
  late TextEditingController _controller;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final member = ref.read(activeMemberProvider);
    final feedback = ref.read(demoFeedbackStreamProvider).value ?? [];
    final own = feedback.where((f) => f.demoId == widget.demo.id && f.member == member).firstOrNull;
    _controller = TextEditingController(text: own?.body ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final member = ref.watch(activeMemberProvider);
    final members = ref.watch(bandMembersStreamProvider).value ?? [];
    final all = ref.watch(demoFeedbackStreamProvider).value ?? [];
    final feedback = all.where((f) => f.demoId == widget.demo.id).toList()
      ..sort((a, b) => a.updatedAt.compareTo(b.updatedAt));
    final hasOwn = feedback.any((f) => f.member == member);
    final repo = ref.read(demoRepositoryProvider);

    Color colorFor(String name) {
      final m = members.where((m) => m.name == name).firstOrNull;
      return m != null ? Color(m.avatarColorValue) : AppColors.textMuted;
    }

    return _SheetFrame(
      title: widget.demo.title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (feedback.isEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: Text(
                'No feedback yet.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
              ),
            )
          else
            ...feedback.map((f) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 14,
                        backgroundColor: colorFor(f.member),
                        child: Text(
                          f.member.isNotEmpty ? f.member[0] : '?',
                          style: const TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(f.member, style: Theme.of(context).textTheme.titleSmall),
                                const SizedBox(width: AppSpacing.sm),
                                Text(
                                  DateFormat('d MMM').format(f.updatedAt),
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(f.body, style: Theme.of(context).textTheme.bodyMedium),
                          ],
                        ),
                      ),
                    ],
                  ),
                )),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _controller,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Your feedback'),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              if (hasOwn)
                TextButton(
                  onPressed: _saving
                      ? null
                      : () async {
                          await repo?.removeFeedback(widget.demo.id, member);
                          if (context.mounted) Navigator.pop(context);
                        },
                  child: const Text('Remove'),
                ),
              const Spacer(),
              FilledButton(
                onPressed: _saving || _controller.text.trim().isEmpty
                    ? null
                    : () async {
                        setState(() => _saving = true);
                        await repo?.saveFeedback(widget.demo.id, member, _controller.text);
                        if (context.mounted) Navigator.pop(context);
                      },
                child: Text(_saving ? 'Saving…' : 'Save'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Pick the demo kind.
class KindSheet extends ConsumerWidget {
  final Demo demo;

  const KindSheet({super.key, required this.demo});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.read(demoRepositoryProvider);
    return _SheetFrame(
      title: 'Kind',
      child: Column(
        children: kDemoKinds.map((kind) {
          final selected = demo.kind == kind;
          return ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(kindIcon(kind), color: kindColor(kind), size: 22),
            title: Text(kindLabel(kind), style: Theme.of(context).textTheme.bodyLarge),
            trailing: selected ? const Icon(Icons.check, color: AppColors.primaryLight) : null,
            onTap: () async {
              await repo?.setKind(demo.id, kind);
              if (context.mounted) Navigator.pop(context);
            },
          );
        }).toList(),
      ),
    );
  }
}

/// Pick which band members wrote the demo.
class AuthorsSheet extends ConsumerStatefulWidget {
  final Demo demo;

  const AuthorsSheet({super.key, required this.demo});

  @override
  ConsumerState<AuthorsSheet> createState() => _AuthorsSheetState();
}

class _AuthorsSheetState extends ConsumerState<AuthorsSheet> {
  late Set<String> _selected;

  @override
  void initState() {
    super.initState();
    _selected = decodeAuthors(widget.demo.authors).toSet();
  }

  @override
  Widget build(BuildContext context) {
    final members = ref.watch(bandMembersStreamProvider).value ?? [];
    final repo = ref.read(demoRepositoryProvider);

    return _SheetFrame(
      title: 'Writers',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: members.map((m) {
              final selected = _selected.contains(m.name);
              return FilterChip(
                avatar: CircleAvatar(
                  radius: 10,
                  backgroundColor: Color(m.avatarColorValue),
                  child: Text(
                    m.name.isNotEmpty ? m.name[0] : '?',
                    style: const TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.w700),
                  ),
                ),
                label: Text(m.name),
                selected: selected,
                showCheckmark: false,
                onSelected: (on) {
                  setState(() {
                    if (on) {
                      _selected.add(m.name);
                    } else {
                      _selected.remove(m.name);
                    }
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: AppSpacing.xl),
          FilledButton(
            onPressed: () async {
              await repo?.setAuthors(widget.demo.id, _selected.toList());
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }
}

/// Link the demo to a song in the catalog (groups its recordings & charts).
class SongPickerSheet extends ConsumerStatefulWidget {
  final Demo demo;

  const SongPickerSheet({super.key, required this.demo});

  @override
  ConsumerState<SongPickerSheet> createState() => _SongPickerSheetState();
}

class _SongPickerSheetState extends ConsumerState<SongPickerSheet> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final songs = ref.watch(allSongsStreamProvider).value ?? [];
    final repo = ref.read(demoRepositoryProvider);
    final q = _query.toLowerCase().trim();
    final filtered = q.isEmpty
        ? songs
        : songs.where((s) => '${s.title} ${s.artist}'.toLowerCase().contains(q)).toList();

    return _SheetFrame(
      title: 'Link song',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _searchController,
            decoration: const InputDecoration(
              hintText: 'Search songs…',
              prefixIcon: Icon(Icons.search, size: 20),
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
          const SizedBox(height: AppSpacing.sm),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.link_off, size: 22),
            title: const Text('None'),
            trailing: widget.demo.songId == null ? const Icon(Icons.check, color: AppColors.primaryLight) : null,
            onTap: () async {
              await repo?.linkSong(widget.demo.id, null);
              if (context.mounted) Navigator.pop(context);
            },
          ),
          ...filtered.map((s) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.music_note_outlined, size: 22),
                title: Text(s.title, style: Theme.of(context).textTheme.bodyLarge),
                subtitle: Text(s.artist),
                trailing: widget.demo.songId == s.id ? const Icon(Icons.check, color: AppColors.primaryLight) : null,
                onTap: () async {
                  await repo?.linkSong(widget.demo.id, s.id);
                  if (context.mounted) Navigator.pop(context);
                },
              )),
        ],
      ),
    );
  }
}
