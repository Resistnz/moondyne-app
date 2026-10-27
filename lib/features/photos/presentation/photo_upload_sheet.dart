import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/database/app_database.dart';
import '../../../core/providers/feature_providers.dart';

class PhotoUploadSheet extends ConsumerStatefulWidget {
  final String? preselectedGigId;

  const PhotoUploadSheet({super.key, this.preselectedGigId});

  static Future<void> show(BuildContext context, {String? preselectedGigId}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => PhotoUploadSheet(preselectedGigId: preselectedGigId),
    );
  }

  @override
  ConsumerState<PhotoUploadSheet> createState() => _PhotoUploadSheetState();
}

class _PhotoUploadSheetState extends ConsumerState<PhotoUploadSheet> {
  final _picker = ImagePicker();
  List<XFile> _selectedFiles = [];
  String? _selectedGigId;
  String _uploadedBy = 'Toby';
  final Set<String> _selectedTags = {'#stage'};
  bool _isUploading = false;
  String? _errorMessage;

  final List<String> _availableTags = [
    '#stage',
    '#crowd',
    '#backstage',
    '#gear',
    '#original',
    '#promo',
  ];

  @override
  void initState() {
    super.initState();
    _selectedGigId = widget.preselectedGigId;
    _uploadedBy = ref.read(activeMemberProvider);
  }

  Future<void> _pickFromGallery() async {
    try {
      final picked = await _picker.pickMultiImage(
        imageQuality: 95, // High fidelity for social posting
      );
      if (picked.isNotEmpty) {
        setState(() {
          _selectedFiles = [..._selectedFiles, ...picked];
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Could not access photos: $e';
      });
    }
  }

  Future<void> _pickFromCamera() async {
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 95,
      );
      if (picked != null) {
        setState(() {
          _selectedFiles = [..._selectedFiles, picked];
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Camera error: $e';
      });
    }
  }

  Future<void> _startUpload() async {
    if (_selectedFiles.isEmpty) return;

    setState(() {
      _isUploading = true;
      _errorMessage = null;
    });

    try {
      final repo = ref.read(photoRepositoryProvider);
      if (repo == null) {
        throw Exception('Photo repository unavailable');
      }

      // Look up gig details for metadata
      String? venue;
      DateTime? gigDate;
      if (_selectedGigId != null) {
        final gigs = ref.read(allGigsStreamProvider).value ?? [];
        final gig = gigs.where((g) => g.id == _selectedGigId).firstOrNull;
        if (gig != null) {
          venue = gig.venueName;
          gigDate = gig.gigDate;
        }
      }

      await repo.uploadPhotos(
        files: _selectedFiles,
        gigId: _selectedGigId,
        venue: venue,
        gigDate: gigDate,
        uploadedBy: _uploadedBy,
        tags: _selectedTags.toList(),
      );

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${_selectedFiles.length} photos uploaded to BandHQ!'),
            backgroundColor: AppColors.primary,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isUploading = false;
          _errorMessage = 'Upload error: $e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final gigsAsync = ref.watch(allGigsStreamProvider);
    final members = ['Toby', 'Zeke', 'Taya', 'Ewen', 'Rhys'];

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Upload Stage Photos',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: AppColors.textSecondary),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Pick Buttons (Gallery / Camera)
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.accent,
                    side: const BorderSide(color: AppColors.border),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: _isUploading ? null : _pickFromGallery,
                  icon: const Icon(Icons.photo_library_outlined, size: 20),
                  label: const Text('Gallery'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.secondary,
                    side: const BorderSide(color: AppColors.border),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: _isUploading ? null : _pickFromCamera,
                  icon: const Icon(Icons.camera_alt_outlined, size: 20),
                  label: const Text('Camera'),
                ),
              ),
            ],
          ),

          // Selected Thumbnails Preview
          if (_selectedFiles.isNotEmpty) ...[
            const SizedBox(height: 14),
            SizedBox(
              height: 72,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _selectedFiles.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final file = _selectedFiles[index];
                  return Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          width: 72,
                          height: 72,
                          color: AppColors.surfaceLight,
                          child: const Icon(Icons.image, color: AppColors.textSecondary),
                        ),
                      ),
                      Positioned(
                        top: 2,
                        right: 2,
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedFiles.removeAt(index);
                            });
                          },
                          child: Container(
                            decoration: const BoxDecoration(
                              color: Colors.black54,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.close, size: 16, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],

          const SizedBox(height: 14),

          // Gig selector
          gigsAsync.when(
            data: (gigs) {
              return DropdownButtonFormField<String?>(
                value: _selectedGigId,
                dropdownColor: AppColors.surface,
                decoration: InputDecoration(
                  labelText: 'Link to Gig',
                  prefixIcon: const Icon(Icons.event, color: AppColors.primary, size: 20),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('General Band Photo (No Gig)'),
                  ),
                  ...gigs.map((g) => DropdownMenuItem<String?>(
                        value: g.id,
                        child: Text(
                          '${g.venueName} (${g.gigDate.day}/${g.gigDate.month})',
                          overflow: TextOverflow.ellipsis,
                        ),
                      )),
                ],
                onChanged: (val) {
                  setState(() {
                    _selectedGigId = val;
                  });
                },
              );
            },
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),

          const SizedBox(height: 12),

          // Uploader Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: members.map((m) {
                final isSelected = _uploadedBy == m;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(m),
                    selected: isSelected,
                    selectedColor: AppColors.primary.withValues(alpha: 0.3),
                    backgroundColor: AppColors.surfaceLight,
                    side: BorderSide(
                      color: isSelected ? AppColors.primary : AppColors.border,
                    ),
                    onSelected: (val) {
                      if (val) setState(() => _uploadedBy = m);
                    },
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 10),

          // Tag Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _availableTags.map((tag) {
                final isSelected = _selectedTags.contains(tag);
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: FilterChip(
                    label: Text(tag, style: const TextStyle(fontSize: 12)),
                    selected: isSelected,
                    selectedColor: AppColors.secondary.withValues(alpha: 0.25),
                    backgroundColor: AppColors.surfaceLight,
                    side: BorderSide(
                      color: isSelected ? AppColors.secondary : AppColors.border,
                    ),
                    onSelected: (val) {
                      setState(() {
                        if (val) {
                          _selectedTags.add(tag);
                        } else {
                          _selectedTags.remove(tag);
                        }
                      });
                    },
                  ),
                );
              }).toList(),
            ),
          ),

          if (_errorMessage != null) ...[
            const SizedBox(height: 10),
            Text(
              _errorMessage!,
              style: const TextStyle(color: AppColors.error, fontSize: 13),
            ),
          ],

          const SizedBox(height: 18),

          // Upload Action Button
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: (_selectedFiles.isEmpty || _isUploading) ? null : _startUpload,
            icon: _isUploading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Icon(Icons.cloud_upload_outlined),
            label: Text(
              _isUploading
                  ? 'Syncing to Immich & BandHQ...'
                  : _selectedFiles.isEmpty
                      ? 'Select Photos First'
                      : 'Upload ${_selectedFiles.length} Photos',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }
}
