import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/database/app_database.dart';
import '../../../core/providers/feature_providers.dart';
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

  int _selectedTabIndex = 0; // 0 = By Gig, 1 = All Photos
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
        limit: 100,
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
            backgroundColor: AppColors.surface,
            title: Row(
              children: const [
                Icon(Icons.photo_library_outlined, color: AppColors.primary),
                SizedBox(width: 8),
                Text('Connect Immich Library', style: TextStyle(fontSize: 16)),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Log in with your Immich account to immediately index all existing band photos & videos with zero phone storage bloat.',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: urlController,
                    decoration: const InputDecoration(
                      labelText: 'Immich Server URL',
                      prefixIcon: Icon(Icons.dns_outlined, size: 18),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Immich Email',
                      prefixIcon: Icon(Icons.email_outlined, size: 18),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Password',
                      prefixIcon: Icon(Icons.lock_outline, size: 18),
                    ),
                  ),
                  if (errorText != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      errorText!,
                      style: const TextStyle(color: AppColors.error, fontSize: 12),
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
                style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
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
    final gigsAsync = ref.watch(allGigsStreamProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Text(_totalCount > 0 ? 'Photo Vault ($_totalCount)' : 'Photo Vault'),
        actions: [
          // Google Drive Sync / Connect Button
          if (ref.watch(googleDrivePhotoServiceProvider)?.isSignedIn ?? false)
            IconButton(
              icon: const Icon(Icons.add_to_drive, size: 20, color: AppColors.success),
              tooltip: 'Google Drive connected: ${ref.watch(googleDrivePhotoServiceProvider)?.currentUserEmail} (Tap to refresh)',
              onPressed: () => _loadFeed(refresh: true),
            )
          else
            TextButton.icon(
              icon: const Icon(Icons.add_to_drive, size: 16, color: AppColors.primary),
              label: const Text('Google Drive', style: TextStyle(color: AppColors.primary, fontSize: 12)),
              onPressed: () async {
                final gmail = ref.read(gmailServiceProvider);
                final user = await gmail?.signIn();
                if (user != null) {
                  _loadFeed(refresh: true);
                }
              },
            ),
          IconButton(
            icon: const Icon(Icons.sync, size: 20),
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
            TextButton.icon(
              icon: const Icon(Icons.login, size: 16, color: AppColors.accent),
              label: const Text('Immich', style: TextStyle(color: AppColors.accent, fontSize: 13)),
              onPressed: _showImmichLoginDialog,
            )
          else if (_userEmail != null && _userEmail!.isNotEmpty)
            Tooltip(
              message: 'Connected: $_userEmail',
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Icon(Icons.cloud_done, size: 18, color: AppColors.success),
              ),
            ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Container(
            color: AppColors.surface,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: [
                Expanded(
                  child: _buildTabButton(
                    index: 0,
                    icon: Icons.event_note,
                    label: 'By Gig',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildTabButton(
                    index: 1,
                    icon: Icons.grid_view,
                    label: 'All Media',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_a_photo),
        label: const Text('Upload'),
        onPressed: () async {
          await PhotoUploadSheet.show(context);
          _loadFeed(refresh: true);
        },
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async => _loadFeed(refresh: true),
        child: Column(
          children: [
            // Immich Connection Prompt Banner (if not connected yet)
            if (!_hasImmichConnected)
              Container(
                margin: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.cloud_outlined, color: AppColors.accent, size: 20),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Connect Immich account to view all existing stage photos & videos.',
                        style: TextStyle(fontSize: 12, color: AppColors.textPrimary),
                      ),
                    ),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      ),
                      onPressed: _showImmichLoginDialog,
                      child: const Text('Sign In', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),

            // Search Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search venues, gigs, tags...',
                  prefixIcon: const Icon(Icons.search, color: AppColors.textSecondary),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            _onSearchChanged('');
                          },
                        )
                      : null,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  fillColor: AppColors.surface,
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                ),
                onChanged: _onSearchChanged,
              ),
            ),

            // Tag & Type Filter Chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: [
                  _buildTypeChip(null, 'All'),
                  _buildTypeChip('IMAGE', 'Photos'),
                  _buildTypeChip('VIDEO', 'Videos'),
                  const SizedBox(width: 8),
                  Container(width: 1, height: 20, color: AppColors.border),
                  const SizedBox(width: 8),
                  _buildTagChip('#stage', 'Stage'),
                  _buildTagChip('#crowd', 'Crowd'),
                  _buildTagChip('#backstage', 'BTS'),
                  _buildTagChip('#gear', 'Gear'),
                ],
              ),
            ),

            // Main Feed View
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                  : _photos.isEmpty
                      ? _buildEmptyState()
                      : _selectedTabIndex == 0
                          ? gigsAsync.when(
                              data: (gigs) => _buildByGigView(_photos, gigs),
                              loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
                              error: (_, _) => _buildAllPhotosGrid(_photos),
                            )
                          : _buildAllPhotosGrid(_photos),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabButton({
    required int index,
    required IconData icon,
    required String label,
  }) {
    final isSelected = _selectedTabIndex == index;
    return InkWell(
      onTap: () => setState(() => _selectedTabIndex = index),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.surfaceLight : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected ? AppColors.primary : AppColors.textSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? AppColors.textPrimary : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeChip(String? type, String label) {
    final isSelected = _typeFilter == type;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: FilterChip(
        label: Text(label, style: const TextStyle(fontSize: 12)),
        selected: isSelected,
        selectedColor: AppColors.primary.withValues(alpha: 0.25),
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

  Widget _buildTagChip(String tag, String label) {
    final isSelected = _selectedTagFilter == tag;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: FilterChip(
        label: Text(label, style: const TextStyle(fontSize: 12)),
        selected: isSelected,
        selectedColor: AppColors.secondary.withValues(alpha: 0.25),
        backgroundColor: AppColors.surface,
        side: BorderSide(
          color: isSelected ? AppColors.secondary : AppColors.border,
        ),
        onSelected: (_) {
          setState(() {
            _selectedTagFilter = isSelected ? null : tag;
          });
          _loadFeed(refresh: true);
        },
      ),
    );
  }

  Widget _buildByGigView(List<PhotoFeedItem> photos, List<Gig> gigs) {
    final Map<String?, List<PhotoFeedItem>> grouped = {};
    for (final p in photos) {
      final key = p.gigId;
      grouped.putIfAbsent(key, () => []).add(p);
    }

    final gigMap = {for (final g in gigs) g.id: g};
    final sortedKeys = grouped.keys.toList()
      ..sort((a, b) {
        if (a == null) return 1;
        if (b == null) return -1;
        final gigA = gigMap[a];
        final gigB = gigMap[b];
        if (gigA == null) return 1;
        if (gigB == null) return -1;
        return gigB.gigDate.compareTo(gigA.gigDate);
      });

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
      itemCount: sortedKeys.length,
      itemBuilder: (context, index) {
        final gigId = sortedKeys[index];
        final gigPhotos = grouped[gigId] ?? [];
        final gig = gigId != null ? gigMap[gigId] : null;

        final title = gig?.venueName ?? gigPhotos.firstOrNull?.venue ?? 'Stage Photos';
        final dateStr = gig != null
            ? '${gig.gigDate.day}/${gig.gigDate.month}/${gig.gigDate.year}'
            : (gigPhotos.firstOrNull?.gigDate != null
                ? '${gigPhotos.first.gigDate!.day}/${gigPhotos.first.gigDate!.month}/${gigPhotos.first.gigDate!.year}'
                : '');

        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          color: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: AppColors.border),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          if (dateStr.isNotEmpty)
                            Text(
                              dateStr,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.accent,
                              ),
                            ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceLight,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Text(
                        '${gigPhotos.length} media',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 110,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: gigPhotos.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, pIndex) {
                      final p = gigPhotos[pIndex];
                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PhotoViewerScreen(
                                photo: p,
                                onDeleted: () => _loadFeed(refresh: true),
                              ),
                            ),
                          );
                        },
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: SizedBox(
                            width: 110,
                            height: 110,
                            child: _buildThumbnailImage(p),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAllPhotosGrid(List<PhotoFeedItem> photos) {
    return GridView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 1,
      ),
      itemCount: photos.length + (_isLoadingMore ? 3 : 0),
      itemBuilder: (context, index) {
        if (index >= photos.length) {
          return Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(10),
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
            borderRadius: BorderRadius.circular(10),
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
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.black54,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.play_arrow, size: 14, color: Colors.white),
                    ),
                  ),
                // Venue label bottom overlay
                if (photo.venue != null)
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.transparent, Colors.black87],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                      child: Text(
                        photo.venue!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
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
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.photo_library_outlined, size: 64, color: AppColors.textSecondary.withValues(alpha: 0.5)),
            const SizedBox(height: 12),
            const Text(
              'No Media Found',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              !_hasImmichConnected
                  ? 'Connect your Immich account to view all band photos & videos'
                  : 'Upload stage shots after your next gig',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            if (!_hasImmichConnected)
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: Colors.white,
                ),
                onPressed: _showImmichLoginDialog,
                icon: const Icon(Icons.cloud_outlined, size: 18),
                label: const Text('Connect Immich Library'),
              )
            else
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
                onPressed: () async {
                  await PhotoUploadSheet.show(context);
                  _loadFeed(refresh: true);
                },
                icon: const Icon(Icons.add_a_photo, size: 18),
                label: const Text('Upload Photos'),
              ),
          ],
        ),
      ),
    );
  }
}
