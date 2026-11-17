import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/providers/feature_providers.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/widgets/app_widgets.dart';
import '../services/setlist_ocr_service.dart';

class SetlistScannerScreen extends ConsumerStatefulWidget {
  final String? targetGigId;

  const SetlistScannerScreen({super.key, this.targetGigId});

  @override
  ConsumerState<SetlistScannerScreen> createState() => _SetlistScannerScreenState();
}

class _SetlistScannerScreenState extends ConsumerState<SetlistScannerScreen> {
  final ImagePicker _picker = ImagePicker();
  Uint8List? _selectedImageBytes;
  bool _isProcessing = false;
  List<ScannedSongItem> _scannedSongs = [];
  String? _selectedGigId;
  String? _statusMessage;

  @override
  void initState() {
    super.initState();
    _selectedGigId = widget.targetGigId;
  }

  Future<void> _captureImage(ImageSource source) async {
    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );

      if (file == null) return;

      final bytes = await file.readAsBytes();
      setState(() {
        _selectedImageBytes = bytes;
        _isProcessing = true;
        _statusMessage = 'Analyzing handwritten setlist with Gemini Multimodal Flash...';
      });

      final ocrService = ref.read(setlistOcrServiceProvider);
      if (ocrService != null) {
        final parsed = await ocrService.processSetlistImage(bytes);
        setState(() {
          _scannedSongs = parsed;
          _isProcessing = false;
          _statusMessage = 'Found ${parsed.length} songs. Matched against Moondyne catalog.';
        });
      } else {
        setState(() {
          _isProcessing = false;
          _statusMessage = 'OCR service initialization error.';
        });
      }
    } catch (e) {
      setState(() {
        _isProcessing = false;
        _statusMessage = 'Error taking photo: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final gigsAsync = ref.watch(allGigsStreamProvider);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan Setlist'),
        actions: [
          if (_selectedImageBytes != null)
            IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: 'Retake',
              onPressed: () {
                setState(() {
                  _selectedImageBytes = null;
                  _scannedSongs = [];
                  _statusMessage = null;
                });
              },
            ),
        ],
      ),
      bottomNavigationBar: _scannedSongs.isNotEmpty
          ? Container(
              padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.md, AppSpacing.screen, AppSpacing.md),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: SafeArea(
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.save_alt, size: 18),
                    label: const Text('Save Setlist'),
                    onPressed: () async {
                      if (_selectedGigId == null || _selectedGigId!.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Please select a gig to attach this setlist to.')),
                        );
                        return;
                      }

                      final gigRepo = ref.read(gigRepositoryProvider);
                      if (gigRepo == null) return;

                      final items = _scannedSongs.map((s) => {
                            'songId': s.songId,
                            'songTitle': s.title,
                            'notes': s.notes,
                            'rawOcrText': s.rawText,
                          }).toList();

                      await gigRepo.saveSetlistForGig(
                        gigId: _selectedGigId!,
                        items: items,
                      );

                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Saved ${_scannedSongs.length} songs to setlist')),
                        );
                        Navigator.pop(context);
                      }
                    },
                  ),
                ),
              ),
            )
          : null,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.screen),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Target Gig Selection
            gigsAsync.when(
              data: (gigs) {
                if (_selectedGigId == null && gigs.isNotEmpty) {
                  _selectedGigId = gigs.first.id;
                }
                return AppSection(
                  title: 'Attach to Gig',
                  icon: Icons.event,
                  child: DropdownButtonFormField<String>(
                    initialValue: _selectedGigId,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Gig'),
                    items: gigs.map((g) {
                      return DropdownMenuItem(
                        value: g.id,
                        child: Text(
                          '${g.venueName} - ${g.title}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (val) => setState(() => _selectedGigId = val),
                  ),
                );
              },
              loading: () => const SizedBox.shrink(),
              error: (_, _) => const SizedBox.shrink(),
            ),
            const SizedBox(height: AppSpacing.cardGap),

            // If no image is captured yet, show camera capture options
            if (_selectedImageBytes == null) ...[
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xxl),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.xl),
                        decoration: BoxDecoration(
                          color: AppColors.accent.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.document_scanner, size: 52, color: AppColors.accent),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        'Scan Handwritten Setlist',
                        style: textTheme.titleLarge,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'Snap the handwritten setlist and Gemini reads the songs, matching them against the Moondyne catalog. You can reorder and add missing songs before saving.',
                        style: textTheme.bodySmall,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.camera_alt, size: 18),
                              label: const Text('Camera'),
                              onPressed: () => _captureImage(ImageSource.camera),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: OutlinedButton.icon(
                              icon: const Icon(Icons.photo_library, size: 18),
                              label: const Text('Gallery'),
                              onPressed: () => _captureImage(ImageSource.gallery),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ] else ...[
              // Image preview + OCR processing status
              ClipRRect(
                borderRadius: AppRadius.field,
                child: Container(
                  height: 200,
                  width: double.infinity,
                  color: Colors.black,
                  child: Image.memory(_selectedImageBytes!, fit: BoxFit.cover),
                ),
              ),
              const SizedBox(height: AppSpacing.cardGap),

              if (_isProcessing)
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Column(
                      children: [
                        const CircularProgressIndicator(),
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          _statusMessage ?? 'Reading setlist handwriting...',
                          style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),

              if (!_isProcessing && _scannedSongs.isEmpty)
                EmptyState(
                  icon: Icons.music_off_outlined,
                  title: 'No songs recognized',
                  message: _statusMessage ?? 'Try retaking the photo with better lighting and the full setlist in frame.',
                ),

              if (!_isProcessing && _scannedSongs.isNotEmpty) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Recognized Songs (${_scannedSongs.length})',
                        style: textTheme.titleLarge,
                      ),
                    ),
                    TextButton.icon(
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Add Missing'),
                      onPressed: () {
                        setState(() {
                          _scannedSongs.add(
                            ScannedSongItem(
                              order: _scannedSongs.length + 1,
                              title: 'New Song',
                              rawText: 'New Song',
                              matchedInRepertoire: false,
                            ),
                          );
                        });
                      },
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),

                ReorderableListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _scannedSongs.length,
                  onReorderItem: (oldIdx, newIdx) {
                    setState(() {
                      final item = _scannedSongs.removeAt(oldIdx);
                      _scannedSongs.insert(newIdx, item);
                      for (int i = 0; i < _scannedSongs.length; i++) {
                        _scannedSongs[i] = _scannedSongs[i].copyWith(order: i + 1);
                      }
                    });
                  },
                  itemBuilder: (context, idx) {
                    final song = _scannedSongs[idx];
                    return Card(
                      key: ValueKey('scanned_${song.order}_${song.title}'),
                      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.xs),
                        leading: CircleAvatar(
                          backgroundColor: AppColors.primary.withValues(alpha: 0.16),
                          child: Text(
                            '${song.order}',
                            style: const TextStyle(color: AppColors.primaryLight, fontWeight: FontWeight.bold),
                          ),
                        ),
                        title: Text(song.title),
                        subtitle: song.notes != null && song.notes!.isNotEmpty
                            ? Text(song.notes!, style: textTheme.bodySmall)
                            : Text(
                                'Transcribed: "${song.rawText}"',
                                style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
                              ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (song.matchedInRepertoire)
                              const Tooltip(
                                message: 'Catalog Match',
                                child: Icon(Icons.verified, color: AppColors.success, size: 20),
                              )
                            else
                              const Tooltip(
                                message: 'One-off / New Song',
                                child: Icon(Icons.help_outline, color: AppColors.warning, size: 20),
                              ),
                            const SizedBox(width: AppSpacing.sm),
                            const Icon(Icons.drag_handle, color: AppColors.textMuted),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
