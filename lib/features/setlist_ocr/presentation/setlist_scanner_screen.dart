import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/providers/feature_providers.dart';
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

    return Scaffold(
      appBar: AppBar(
        title: const Text('Setlist Photo OCR Scanner'),
        actions: [
          if (_selectedImageBytes != null)
            IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: 'Scan Another Photo',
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
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: SafeArea(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.save_alt),
                  label: const Text('Save Setlist to Gig'),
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
                        SnackBar(content: Text('Saved ${_scannedSongs.length} songs to gig setlist!')),
                      );
                      Navigator.pop(context);
                    }
                  },
                ),
              ),
            )
          : null,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Target Gig Selection
            gigsAsync.when(
              data: (gigs) {
                if (_selectedGigId == null && gigs.isNotEmpty) {
                  _selectedGigId = gigs.first.id;
                }
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: DropdownButtonFormField<String>(
                      initialValue: _selectedGigId,
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        labelText: 'Attach Setlist To Gig',
                      ),
                      items: gigs.map((g) {
                        return DropdownMenuItem(
                          value: g.id,
                          child: Text('${g.venueName} - ${g.title}'),
                        );
                      }).toList(),
                      onChanged: (val) => setState(() => _selectedGigId = val),
                    ),
                  ),
                );
              },
              loading: () => const SizedBox.shrink(),
              error: (_, _) => const SizedBox.shrink(),
            ),
            const SizedBox(height: 12),

            // If no image is captured yet, show camera capture options
            if (_selectedImageBytes == null) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.document_scanner, size: 56, color: AppColors.primary),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Snap Written Setlist',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Take a photo of the gig\'s handwritten paper setlist. Moondyne AI OCR will instantly transcribe the titles, match them with your catalog, and link them to this show.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.camera_alt),
                              label: const Text('Open Camera'),
                              onPressed: () => _captureImage(ImageSource.camera),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton.icon(
                              icon: const Icon(Icons.photo_library),
                              label: const Text('Choose Photo'),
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
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  height: 180,
                  width: double.infinity,
                  color: Colors.black,
                  child: Image.memory(_selectedImageBytes!, fit: BoxFit.cover),
                ),
              ),
              const SizedBox(height: 12),

              if (_isProcessing)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        const CircularProgressIndicator(),
                        const SizedBox(height: 14),
                        Text(
                          _statusMessage ?? 'Reading setlist handwriting...',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),

              if (!_isProcessing && _scannedSongs.isNotEmpty) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Recognized Songs (${_scannedSongs.length})',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
                const SizedBox(height: 8),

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
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppColors.primary.withValues(alpha: 0.2),
                          child: Text(
                            '${song.order}',
                            style: const TextStyle(color: AppColors.primaryLight, fontWeight: FontWeight.bold),
                          ),
                        ),
                        title: Text(
                          song.title,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: song.notes != null && song.notes!.isNotEmpty
                            ? Text(song.notes!, style: const TextStyle(color: AppColors.textMuted, fontSize: 12))
                            : Text('Transcribed: "${song.rawText}"', style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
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
                            const SizedBox(width: 8),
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
