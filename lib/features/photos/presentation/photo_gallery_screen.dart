import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/providers/feature_providers.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/widgets/app_widgets.dart';
import '../data/photo_repository.dart';
import 'photo_upload_sheet.dart';
import 'photo_viewer_screen.dart';

class PhotoGalleryScreen extends ConsumerStatefulWidget {
  const PhotoGalleryScreen({super.key});

  @override
  ConsumerState<PhotoGalleryScreen> createState() => _PhotoGalleryScreenState();
}

class _PhotoGalleryScreenState extends ConsumerState<PhotoGalleryScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();

  String? _selectedTagFilter;
  String _searchQuery = '';
  String? _typeFilter; // null, 'IMAGE', 'VIDEO'

  bool _isLoading = false;
  bool _isLoadingMore = false;
  int _currentPage = 1;
  int _totalPages = 1;
  int _totalCount = 0;
  bool _hasImmichConnected = false;
  String? _userEmail;
  List<PhotoFeedItem> _photos = [];

  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadFeed(refresh: true);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      if (!_isLoadingMore && _currentPage < _totalPages) {
        _loadFeed(page: _currentPage + 1);
      }
    }
  }

  Future<void> _loadFeed({int page = 1, bool refresh = false}) async {
    final repo = ref.read(photoRepositoryProvider);
    if (repo == null) return;

    if (page == 1) {
      setState(() => _isLoading = true);
    } else {
      setState(() => _isLoadingMore = true);
    }

    try {
      final res = await repo.fetchFeed(
        page: page,
        limit: 500,
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
        tag: _selectedTagFilter,
        type: _typeFilter,
      );

      if (mounted) {
        setState(() {
          _currentPage = res.page;
          _totalPages = res.totalPages;
          _totalCount = res.total;
          _hasImmichConnected = res.hasImmichConnected;
          _userEmail = res.userEmail;
          if (refresh || page == 1) {
            _photos = res.photos;
          } else {
            _photos.addAll(res.photos);
          }
          _isLoading = false;
          _isLoadingMore = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isLoadingMore = false;
        });
      }
    }
  }

  void _onSearchChanged(String val) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      setState(() => _searchQuery = val.trim());
      _loadFeed(refresh: true);
    });
  }

  Future<void> _showImmichLoginDialog() async {
    final storage = ref.read(secureStorageProvider);
    final currentImmichUrl = await storage.getImmichUrl();
    final urlController = TextEditingController(text: currentImmichUrl);
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    bool isLoggingIn = false;
    String? errorText;
    if (!mounted) return;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (dialogCtx, setDialogState) {
          return AlertDialog(
            title: Row(
              children: [
                const Icon(Icons.photo_library_outlined, color: AppColors.primary, size: 22),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text('Connect Immich Library', style: Theme.of(dialogCtx).textTheme.titleMedium),
                ),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Log in with your Immich account to immediately index all existing band photos & videos with zero phone storage bloat.',
                    style: Theme.of(dialogCtx).textTheme.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  TextField(
                    controller: urlController,
                    decoration: const InputDecoration(
                      labelText: 'Immich Server URL',
                      prefixIcon: Icon(Icons.dns_outlined, size: 20),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Immich Email',
                      prefixIcon: Icon(Icons.email_outlined, size: 20),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Password',
                      prefixIcon: Icon(Icons.lock_outline, size: 20),
                    ),
                  ),
                  if (errorText != null) ...[
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      errorText!,
                      style: Theme.of(dialogCtx).textTheme.bodySmall?.copyWith(color: AppColors.error),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: isLoggingIn
                    ? null
                    : () async {
                        setDialogState(() {
                          isLoggingIn = true;
                          errorText = null;
                        });

                        final repo = ref.read(photoRepositoryProvider);
                        final result = await repo?.loginToImmich(
                          email: emailController.text,
                          password: passwordController.text,
                          immichUrl: urlController.text.trim(),
                        );

                        if (result != null && result['success'] == true) {
                          if (ctx.mounted) Navigator.pop(ctx);
                          _loadFeed(refresh: true);
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Connected to Immich! Found ${result['total'] ?? 0} assets'),
                                backgroundColor: AppColors.success,
                              ),
                            );
                          }
                        } else {
                          setDialogState(() {
                            isLoggingIn = false;
                            errorText = result?['error'] ?? 'Login failed. Check email & password.';
                          });
                        }
                      },
                child: isLoggingIn
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('Connect'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_totalCount > 0 ? 'Photo Vault ($_totalCount)' : 'Photo Vault'),
        actions: [
          // Google Drive Sync / Connect Button
          if (ref.watch(googleDrivePhotoServiceProvider)?.isSignedIn ?? false)
            IconButton(
              icon: const Icon(Icons.add_to_drive, size: 22, color: AppColors.success),
              tooltip: 'Google Drive connected: ${ref.watch(googleDrivePhotoServiceProvider)?.currentUserEmail} (Tap to refresh)',
              onPressed: () => _loadFeed(refresh: true),
            )
          else
            IconButton(
              icon: const Icon(Icons.add_to_drive, size: 22, color: AppColors.primary),
              tooltip: 'Connect Google Drive backup',
              onPressed: () async {
                final gmail = ref.read(gmailServiceProvider);
                final user = await gmail?.signIn();
                if (user != null) {
                  _loadFeed(refresh: true);
                }
              },
            ),
          IconButton(
            icon: const Icon(Icons.sync, size: 22),
            tooltip: 'Sync Immich Library',
            onPressed: () async {
              final scaffoldMessenger = ScaffoldMessenger.of(context);
              final repo = ref.read(photoRepositoryProvider);
              final count = await repo?.triggerImmichSync() ?? 0;
              _loadFeed(refresh: true);
              if (mounted) {
                scaffoldMessenger.showSnackBar(
                  SnackBar(
                    content: Text('Sync complete: $count assets'),
                    backgroundColor: AppColors.primary,
                    duration: const Duration(seconds: 2),
                  ),
                );
              }
            },
          ),
          if (!_hasImmichConnected)
            IconButton(
              icon: const Icon(Icons.login, size: 22, color: AppColors.accent),
              tooltip: 'Connect Immich library',
              onPressed: _showImmichLoginDialog,
            )
          else if (_userEmail != null && _userEmail!.isNotEmpty)
            Tooltip(
              message: 'Connected: $_userEmail',
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                child: Icon(Icons.cloud_done, size: 20, color: AppColors.success),
              ),
            ),
        ],
      ),
      floatingActionButton: SafeArea(
        top: false,
        bottom: true,
        child: FloatingActionButton.extended(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.add_a_photo),
          label: const Text('Upload'),
          onPressed: () async {
            await PhotoUploadSheet.show(context);
            _loadFeed(refresh: true);
          },
        ),
      ),
      body: SafeArea(
        top: false,
        bottom: true,
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async => _loadFeed(refresh: true),
          child: Column(
            children: [
              // Immich Connection Prompt Banner (if not connected yet)
              if (!_hasImmichConnected)
                Container(
                  margin: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.md, AppSpacing.screen, AppSpacing.xs),
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.12),
                    borderRadius: AppRadius.field,
                    border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.cloud_outlined, color: AppColors.accent, size: 22),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Text(
                          'Connect Immich account to view all existing stage photos & videos.',
                          style: textTheme.bodyMedium,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      FilledButton(
                        style: FilledButton.styleFrom(backgroundColor: AppColors.accent),
                        onPressed: _showImmichLoginDialog,
                        child: const Text('Sign In'),
                      ),
                    ],
                  ),
                ),

              // Search Bar with People, Venues, and Item keywords
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.md, AppSpacing.screen, AppSpacing.sm),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search people, venues, gear (e.g. Toby, The Bird, drums)...',
                    prefixIcon: const Icon(Icons.search, color: AppColors.textSecondary),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 20),
                            onPressed: () {
                              _searchController.clear();
                              _onSearchChanged('');
                            },
                          )
                        : null,
                  ),
                  onChanged: _onSearchChanged,
                ),
              ),

              // Quick Filters (Type: All, Photos, Videos)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen, vertical: AppSpacing.xs),
                child: Row(
                  children: [
                    _buildTypeChip(null, 'All'),
                    _buildTypeChip('IMAGE', 'Photos'),
                    _buildTypeChip('VIDEO', 'Videos'),
                  ],
                ),
              ),

              // Main Feed View
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                    : _photos.isEmpty
                        ? _buildEmptyState()
                        : _buildAllPhotosGrid(_photos),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTypeChip(String? type, String label) {
    final isSelected = _typeFilter == type;
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.sm),
      child: FilterChip(
        label: Text(label, style: const TextStyle(fontSize: 13)),
        selected: isSelected,
        selectedColor: AppColors.primary.withValues(alpha: 0.16),
        backgroundColor: AppColors.surface,
        side: BorderSide(
          color: isSelected ? AppColors.primary : AppColors.border,
        ),
        onSelected: (_) {
          setState(() => _typeFilter = type);
          _loadFeed(refresh: true);
        },
      ),
    );
  }

  Widget _buildAllPhotosGrid(List<PhotoFeedItem> photos) {
    return GridView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.sm, AppSpacing.screen, 96),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 1,
      ),
      itemCount: photos.length + (_isLoadingMore ? 3 : 0),
      itemBuilder: (context, index) {
        if (index >= photos.length) {
          return Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceLight,
              borderRadius: AppRadius.field,
            ),
            child: const Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
              ),
            ),
          );
        }

        final photo = photos[index];
        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => PhotoViewerScreen(
                  photo: photo,
                  onDeleted: () => _loadFeed(refresh: true),
                ),
              ),
            );
          },
          child: ClipRRect(
            borderRadius: AppRadius.field,
            child: Stack(
              fit: StackFit.expand,
              children: [
                _buildThumbnailImage(photo),
                // Video indicator icon
                if (photo.isVideo)
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Container(
                      padding: const EdgeInsets.all(5),
                      decoration: const BoxDecoration(
                        color: Colors.black54,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.play_arrow, size: 16, color: Colors.white),
                    ),
                  ),
                // Venue label bottom overlay (Immich location tag only - blank if none)
                if (photo.venue != null && photo.venue!.trim().isNotEmpty)
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 5),
                      color: Colors.black.withValues(alpha: 0.65),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.location_on, size: 12, color: AppColors.primaryLight),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              photo.venue!,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildThumbnailImage(PhotoFeedItem photo) {
    return FutureBuilder<String>(
      future: ref.read(photoRepositoryProvider)?.getThumbnailUrl(photo),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Container(
            color: AppColors.surfaceLight,
            child: const Center(
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
              ),
            ),
          );
        }
        final url = snapshot.data!;
        return FutureBuilder<Map<String, String>>(
          future: ref.read(photoRepositoryProvider)?.getAuthHeaders(photo) ?? Future.value({}),
          builder: (context, headersSnap) {
            final headers = headersSnap.data;
            return Image.network(
              url,
              headers: headers != null && headers.isNotEmpty ? headers : null,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                color: AppColors.surfaceLight,
                child: Icon(
                  photo.isVideo ? Icons.videocam_outlined : Icons.image_outlined,
                  color: AppColors.textSecondary,
                  size: 24,
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: EmptyState(
        icon: Icons.photo_library_outlined,
        title: 'No Media Found',
        message: !_hasImmichConnected
            ? 'Connect your Immich account to view all band photos & videos'
            : 'Upload stage shots after your next gig',
        action: !_hasImmichConnected
            ? FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: Colors.white,
                ),
                onPressed: _showImmichLoginDialog,
                icon: const Icon(Icons.cloud_outlined, size: 18),
                label: const Text('Connect Immich Library'),
              )
            : FilledButton.icon(
                onPressed: () async {
                  await PhotoUploadSheet.show(context);
                  _loadFeed(refresh: true);
                },
                icon: const Icon(Icons.add_a_photo, size: 18),
                label: const Text('Upload Photos'),
              ),
      ),
    );
  }
}
