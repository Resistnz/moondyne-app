import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/providers/feature_providers.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/widgets/app_widgets.dart';

class PhotoUploadSheet extends ConsumerStatefulWidget {
  final String? preselectedGigId;

  const PhotoUploadSheet({super.key, this.preselectedGigId});

  static Future<void> show(BuildContext context, {String? preselectedGigId}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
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
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.screen,
        right: AppSpacing.screen,
        top: AppSpacing.md,
        bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.xxl,
      ),
      child: SingleChildScrollView(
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
            const SizedBox(height: AppSpacing.lg),

            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Upload Stage Photos',
                    style: textTheme.titleLarge,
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

            // Pick Buttons (Gallery / Camera)
            const SectionHeader('Add Photos'),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.accent,
                      side: const BorderSide(color: AppColors.border),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
                    ),
                    onPressed: _isUploading ? null : _pickFromGallery,
                    icon: const Icon(Icons.photo_library_outlined, size: 20),
                    label: const Text('Gallery'),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.secondary,
                      side: const BorderSide(color: AppColors.border),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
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
              const SizedBox(height: AppSpacing.lg),
              SizedBox(
                height: 80,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _selectedFiles.length,
                  separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    return Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                          child: Container(
                            width: 80,
                            height: 80,
                            color: AppColors.surfaceLight,
                            child: const Icon(Icons.image, color: AppColors.textSecondary),
                          ),
                        ),
                        Positioned(
                          top: 0,
                          right: 0,
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedFiles.removeAt(index);
                              });
                            },
                            child: Container(
                              width: 32,
                              height: 32,
                              decoration: const BoxDecoration(
                                color: Colors.black54,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.close, size: 18, color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],

            const SizedBox(height: AppSpacing.xl),

            // Gig selector
            gigsAsync.when(
              data: (gigs) {
                return DropdownButtonFormField<String?>(
                  initialValue: _selectedGigId,
                  dropdownColor: AppColors.surface,
                  decoration: const InputDecoration(
                    labelText: 'Link to Gig',
                    prefixIcon: Icon(Icons.event, color: AppColors.primary, size: 20),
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
              error: (_, _) => const SizedBox.shrink(),
            ),

            const SizedBox(height: AppSpacing.lg),

            // Uploader Chips
            const SectionHeader('Uploaded By'),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: members.map((m) {
                  final isSelected = _uploadedBy == m;
                  return Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.sm),
                    child: ChoiceChip(
                      label: Text(m),
                      selected: isSelected,
                      selectedColor: AppColors.primary.withValues(alpha: 0.16),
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

            const SizedBox(height: AppSpacing.lg),

            // Tag Chips
            const SectionHeader('Tags'),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _availableTags.map((tag) {
                  final isSelected = _selectedTags.contains(tag);
                  return Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.sm),
                    child: FilterChip(
                      label: Text(tag, style: const TextStyle(fontSize: 13)),
                      selected: isSelected,
                      selectedColor: AppColors.secondary.withValues(alpha: 0.16),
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
              const SizedBox(height: AppSpacing.md),
              Text(
                _errorMessage!,
                style: textTheme.bodySmall?.copyWith(color: AppColors.error),
              ),
            ],

            const SizedBox(height: AppSpacing.xl),

            // Upload Action Button
            FilledButton.icon(
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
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
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
