import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/providers/feature_providers.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/widgets/app_widgets.dart';

class SongEditDialog extends ConsumerStatefulWidget {
  final String? songId;
  final String? initialTitle;
  final String? initialArtist;
  final bool initialIsCover;
  final String? initialKey;
  final int? initialTempo;
  final String? initialTuning;
  final String? initialNotes;

  /// True when hosted inside [AppFormRoute] (via [show]): the route supplies
  /// the title bar and pinned actions, so this widget renders only the fields.
  /// Legacy callers that wrap it in `showDialog` keep the self-contained
  /// dialog presentation.
  final bool embedded;

  /// Optional busy flag shared with the pinned [FormActions] bar.
  final ValueNotifier<bool>? busy;

  const SongEditDialog({
    super.key,
    this.songId,
    this.initialTitle,
    this.initialArtist,
    this.initialIsCover = true,
    this.initialKey,
    this.initialTempo,
    this.initialTuning,
    this.initialNotes,
    this.embedded = false,
    this.busy,
  });

  /// Opens the song form with the shared responsive presentation: a
  /// full-screen page with pinned actions on phones, a centred dialog on
  /// wider screens.
  static Future<void> show(
    BuildContext context, {
    String? songId,
    String? initialTitle,
    String? initialArtist,
    bool initialIsCover = true,
    String? initialKey,
    int? initialTempo,
    String? initialTuning,
    String? initialNotes,
  }) {
    final formKey = GlobalKey<_SongEditDialogState>();
    final busy = ValueNotifier<bool>(false);
    final isEditing = songId != null;
    final compact = isCompactWidth(context);
    return AppFormRoute.show<void>(
      context: context,
      title: isEditing ? 'Edit Song' : 'Add Song',
      actions: ValueListenableBuilder<bool>(
        valueListenable: busy,
        builder: (context, isBusy, _) => FormActions(
          primaryLabel: isEditing ? (compact ? 'Save' : 'Save Changes') : 'Add to Repertoire',
          busy: isBusy,
          busyLabel: 'Saving…',
          onPrimary: () => formKey.currentState?._save(),
          extra: isEditing
              ? OutlinedButton(
                  style: OutlinedButton.styleFrom(foregroundColor: AppColors.error),
                  onPressed: isBusy ? null : () => formKey.currentState?._delete(),
                  child: const Text('Delete'),
                )
              : null,
        ),
      ),
      child: SongEditDialog(
        key: formKey,
        songId: songId,
        initialTitle: initialTitle,
        initialArtist: initialArtist,
        initialIsCover: initialIsCover,
        initialKey: initialKey,
        initialTempo: initialTempo,
        initialTuning: initialTuning,
        initialNotes: initialNotes,
        embedded: true,
        busy: busy,
      ),
    );
  }

  @override
  ConsumerState<SongEditDialog> createState() => _SongEditDialogState();
}

class _SongEditDialogState extends ConsumerState<SongEditDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _artistController;
  late TextEditingController _keyController;
  late TextEditingController _tempoController;
  late TextEditingController _tuningController;
  late TextEditingController _notesController;
  late bool _isCover;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialTitle ?? '');
    _artistController = TextEditingController(text: widget.initialArtist ?? (widget.initialIsCover ? '' : 'Moondyne'));
    _keyController = TextEditingController(text: widget.initialKey ?? '');
    _tempoController = TextEditingController(text: widget.initialTempo?.toString() ?? '');
    _tuningController = TextEditingController(text: widget.initialTuning ?? 'Standard (E)');
    _notesController = TextEditingController(text: widget.initialNotes ?? '');
    _isCover = widget.initialIsCover;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _artistController.dispose();
    _keyController.dispose();
    _tempoController.dispose();
    _tuningController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Song?'),
        content: Text('Delete "${_titleController.text}" from the repertoire catalog?'),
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
      final repo = ref.read(songRepositoryProvider);
      await repo?.deleteSong(widget.songId!);
      if (mounted) Navigator.pop(context);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final repo = ref.read(songRepositoryProvider);
    if (repo == null) return;

    final isEditing = widget.songId != null;
    widget.busy?.value = true;
    try {
      final tempo = int.tryParse(_tempoController.text.trim());

      if (isEditing) {
        // Update
        final current = await repo.getSongById(widget.songId!);
        if (current != null) {
          await repo.updateSong(
            current.toCompanion(true).copyWith(
              title: Value(_titleController.text.trim()),
              artist: Value(_artistController.text.trim()),
              isCover: Value(_isCover),
              songKey: Value(_keyController.text.trim()),
              tempo: Value(tempo),
              tuning: Value(_tuningController.text.trim()),
              notes: Value(_notesController.text.trim()),
            ),
          );
        }
      } else {
        // Create
        await repo.addSong(
          title: _titleController.text.trim(),
          artist: _artistController.text.trim(),
          isCover: _isCover,
          songKey: _keyController.text.trim(),
          tempo: tempo,
          tuning: _tuningController.text.trim(),
          notes: _notesController.text.trim(),
        );
      }

      if (mounted) {
        Navigator.pop(context);
      }
    } finally {
      widget.busy?.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.songId != null;
    final fields = Form(key: _formKey, child: _buildFields(context));

    // Hosted by AppFormRoute: the route owns the chrome and pinned actions.
    if (widget.embedded) return fields;

    // Legacy presentation for callers that still use showDialog directly.
    final compact = isCompactWidth(context);
    final maxHeight = math.min(760.0, MediaQuery.sizeOf(context).height * 0.86);
    return Dialog(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 480, maxHeight: maxHeight),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      isEditing ? 'Edit Song' : 'Add Song',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    tooltip: 'Close',
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Flexible(child: SingleChildScrollView(child: fields)),
              const SizedBox(height: AppSpacing.xl),
              FormActions(
                primaryLabel: isEditing ? (compact ? 'Save' : 'Save Changes') : 'Add to Repertoire',
                onPrimary: _save,
                extra: isEditing
                    ? OutlinedButton(
                        style: OutlinedButton.styleFrom(foregroundColor: AppColors.error),
                        onPressed: _delete,
                        child: const Text('Delete'),
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFields(BuildContext context) {
    final compact = isCompactWidth(context);

    Widget keyTempoFields() {
      final keyField = TextFormField(
        controller: _keyController,
        decoration: const InputDecoration(labelText: 'Key (e.g. E min, D)'),
      );
      final tempoField = TextFormField(
        controller: _tempoController,
        keyboardType: TextInputType.number,
        decoration: const InputDecoration(labelText: 'BPM (Tempo)'),
      );
      if (compact) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            keyField,
            const SizedBox(height: AppSpacing.md),
            tempoField,
          ],
        );
      }
      return Row(
        children: [
          Expanded(child: keyField),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: tempoField),
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Cover vs Original Toggle
        Row(
          children: [
            Expanded(
              child: ChoiceChip(
                label: const Center(child: Text('Original')),
                selected: !_isCover,
                showCheckmark: false,
                selectedColor: AppColors.originalBadge.withValues(alpha: 0.16),
                labelStyle: TextStyle(
                  fontSize: 14,
                  color: !_isCover ? AppColors.originalBadge : AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
                onSelected: (selected) {
                  if (selected) {
                    setState(() {
                      _isCover = false;
                      if (_artistController.text.trim().isEmpty) {
                        _artistController.text = 'Moondyne';
                      }
                    });
                  }
                },
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: ChoiceChip(
                label: const Center(child: Text('Cover')),
                selected: _isCover,
                showCheckmark: false,
                selectedColor: AppColors.coverBadge.withValues(alpha: 0.16),
                labelStyle: TextStyle(
                  fontSize: 14,
                  color: _isCover ? AppColors.coverBadge : AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
                onSelected: (selected) {
                  if (selected) {
                    setState(() {
                      _isCover = true;
                      if (_artistController.text == 'Moondyne') {
                        _artistController.clear();
                      }
                    });
                  }
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        TextFormField(
          controller: _titleController,
          decoration: const InputDecoration(labelText: 'Song Title *'),
          validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter a title' : null,
        ),
        const SizedBox(height: AppSpacing.md),
        TextFormField(
          controller: _artistController,
          decoration: const InputDecoration(labelText: 'Artist / Original Writer *'),
          validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter artist name' : null,
        ),
        const SizedBox(height: AppSpacing.md),
        keyTempoFields(),
        const SizedBox(height: AppSpacing.md),
        TextFormField(
          controller: _tuningController,
          decoration: const InputDecoration(labelText: 'Guitar / Bass Tuning'),
        ),
        const SizedBox(height: AppSpacing.md),
        TextFormField(
          controller: _notesController,
          maxLines: 2,
          decoration: const InputDecoration(labelText: 'Performance Notes / Cues'),
        ),
      ],
    );
  }
}