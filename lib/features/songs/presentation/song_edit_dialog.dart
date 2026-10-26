import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/providers/feature_providers.dart';

class SongEditDialog extends ConsumerStatefulWidget {
  final String? songId;
  final String? initialTitle;
  final String? initialArtist;
  final bool initialIsCover;
  final String? initialKey;
  final int? initialTempo;
  final String? initialTuning;
  final String? initialNotes;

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
  });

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

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.songId != null;

    return Dialog(
      child: Container(
        padding: const EdgeInsets.all(20),
        constraints: const BoxConstraints(maxWidth: 480),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      isEditing ? 'Edit Repertoire Song' : 'Add Song to Repertoire',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: AppColors.textMuted),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Cover vs Original Toggle
                Row(
                  children: [
                    Expanded(
                      child: ChoiceChip(
                        label: const Center(child: Text('Original (Moondyne)')),
                        selected: !_isCover,
                        selectedColor: AppColors.originalBadge.withValues(alpha: 0.25),
                        labelStyle: TextStyle(
                          color: !_isCover ? AppColors.originalBadge : AppColors.textMuted,
                          fontWeight: FontWeight.bold,
                        ),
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
                    const SizedBox(width: 8),
                    Expanded(
                      child: ChoiceChip(
                        label: const Center(child: Text('Cover Song')),
                        selected: _isCover,
                        selectedColor: AppColors.coverBadge.withValues(alpha: 0.25),
                        labelStyle: TextStyle(
                          color: _isCover ? AppColors.coverBadge : AppColors.textMuted,
                          fontWeight: FontWeight.bold,
                        ),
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
                const SizedBox(height: 16),
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(labelText: 'Song Title *'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter a title' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _artistController,
                  decoration: const InputDecoration(labelText: 'Artist / Original Writer *'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter artist name' : null,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _keyController,
                        decoration: const InputDecoration(labelText: 'Key (e.g. E min, D)'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _tempoController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'BPM (Tempo)'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _tuningController,
                  decoration: const InputDecoration(labelText: 'Guitar / Bass Tuning'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _notesController,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Performance Notes / Cues'),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    if (isEditing) ...[
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(foregroundColor: AppColors.error),
                        onPressed: () async {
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
                            if (context.mounted) Navigator.pop(context);
                          }
                        },
                        child: const Text('Delete'),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          if (!_formKey.currentState!.validate()) return;
                          final repo = ref.read(songRepositoryProvider);
                          if (repo == null) return;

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

                          if (context.mounted) {
                            Navigator.pop(context);
                          }
                        },
                        child: Text(isEditing ? 'Save Changes' : 'Add to Repertoire'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
