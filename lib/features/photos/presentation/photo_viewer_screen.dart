import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/providers/feature_providers.dart';
import '../data/photo_repository.dart';

class PhotoViewerScreen extends ConsumerStatefulWidget {
  final PhotoFeedItem photo;
  final VoidCallback? onDeleted;

  const PhotoViewerScreen({
    super.key,
    required this.photo,
    this.onDeleted,
  });

  @override
  ConsumerState<PhotoViewerScreen> createState() => _PhotoViewerScreenState();
}

class _PhotoViewerScreenState extends ConsumerState<PhotoViewerScreen> {
  bool _isDownloading = false;
  bool _isSharing = false;
  File? _cachedFile;
  String? _statusMessage;

  Future<void> _handleShare() async {
    final repo = ref.read(photoRepositoryProvider);
    if (repo == null) return;

    setState(() {
      _isSharing = true;
      _statusMessage = 'Preparing original...';
    });

    final success = await repo.shareToSocials(widget.photo);

    if (mounted) {
      setState(() {
        _isSharing = false;
        _statusMessage = success ? null : 'Failed to prepare original';
      });
    }
  }

  Future<void> _handleDownload() async {
    final repo = ref.read(photoRepositoryProvider);
    if (repo == null) return;

    setState(() {
      _isDownloading = true;
      _statusMessage = 'Downloading original...';
    });

    final file = await repo.downloadToTempCache(
      widget.photo.id,
      widget.photo.fileName,
      mimeType: widget.photo.mimeType,
    );

    if (mounted) {
      setState(() {
        _isDownloading = false;
        _cachedFile = file;
        _statusMessage = file != null ? 'Downloaded to cache' : 'Download failed';
      });

      if (file != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Original downloaded'),
            backgroundColor: AppColors.primary,
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }

  Future<void> _confirmDelete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Delete Photo?'),
        content: const Text('This will delete the photo from Moondyne storage and Immich.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      final repo = ref.read(photoRepositoryProvider);
      await repo?.deletePhoto(widget.photo.id);
      widget.onDeleted?.call();
      if (mounted) {
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final photo = widget.photo;
    final formattedSize = photo.fileSize > 0
        ? '${(photo.fileSize / (1024 * 1024)).toStringAsFixed(1)} MB'
        : '';

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Pinch-to-zoom interactive viewer
          Center(
            child: InteractiveViewer(
              minScale: 0.8,
              maxScale: 4.0,
              child: _cachedFile != null
                  ? Image.file(
                      _cachedFile!,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => _buildFallbackViewer(photo),
                    )
                  : _buildFallbackViewer(photo),
            ),
          ),

          // Video indicator badge in center if video
          if (photo.isVideo)
            Center(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.black45,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white70, width: 2),
                ),
                child: const Icon(Icons.play_arrow, size: 48, color: Colors.white),
              ),
            ),

          // Top Header Bar
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top + 8,
                left: 12,
                right: 12,
                bottom: 12,
              ),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.black87, Colors.transparent],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          photo.venue ?? photo.originalName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          '${photo.uploadedAt.day}/${photo.uploadedAt.month}/${photo.uploadedAt.year} • ${photo.uploadedBy}${photo.isVideo ? " • Video" : ""}',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: AppColors.error),
                    onPressed: _confirmDelete,
                  ),
                ],
              ),
            ),
          ),

          // Bottom Action Bar
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.only(
                top: 16,
                left: 16,
                right: 16,
                bottom: MediaQuery.of(context).padding.bottom + 16,
              ),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.transparent, Colors.black87, Colors.black],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_statusMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Text(
                        _statusMessage!,
                        style: const TextStyle(
                          color: AppColors.accent,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  Row(
                    children: [
                      // Share Full-Res to Socials Button
                      Expanded(
                        flex: 3,
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: _isSharing ? null : _handleShare,
                          icon: _isSharing
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.share, size: 20),
                          label: const Text(
                            'Share to Socials',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      // Download High-Res Button
                      Expanded(
                        flex: 2,
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: AppColors.border),
                            backgroundColor: AppColors.surface.withValues(alpha: 0.8),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: _isDownloading ? null : _handleDownload,
                          icon: _isDownloading
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.file_download_outlined, size: 20),
                          label: Text(
                            formattedSize.isNotEmpty ? formattedSize : 'Original',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFallbackViewer(PhotoFeedItem photo) {
    return FutureBuilder<String>(
      future: ref.read(photoRepositoryProvider)?.getThumbnailUrl(photo.id),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }
        final url = snapshot.data!;
        return FutureBuilder<Map<String, String>>(
          future: ref.read(photoRepositoryProvider)?.getAuthHeaders() ?? Future.value({}),
          builder: (context, headersSnap) {
            final headers = headersSnap.data;
            return Image.network(
              url,
              headers: headers != null && headers.isNotEmpty ? headers : null,
              fit: BoxFit.contain,
              loadingBuilder: (ctx, child, progress) {
                if (progress == null) return child;
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                );
              },
              errorBuilder: (_, _, _) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.broken_image, size: 48, color: AppColors.textSecondary),
                    const SizedBox(height: 8),
                    Text(
                      photo.fileName,
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
