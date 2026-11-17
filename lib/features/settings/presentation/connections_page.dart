import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/providers/feature_providers.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/widgets/app_widgets.dart';

/// External service connections: Google account (Gmail + Calendar), Gemini AI,
/// the band sync server, and the Immich photo vault.
class ConnectionsPage extends ConsumerStatefulWidget {
  const ConnectionsPage({super.key});

  @override
  ConsumerState<ConnectionsPage> createState() => _ConnectionsPageState();
}

class _ConnectionsPageState extends ConsumerState<ConnectionsPage> {
  late TextEditingController _geminiKeyController;
  late TextEditingController _serverUrlController;
  late TextEditingController _serverPassController;
  late TextEditingController _immichUrlController;
  late TextEditingController _immichApiKeyController;
  late TextEditingController _gdriveFolderController;
  late TextEditingController _dropboxTokenController;
  late TextEditingController _dropboxFoldersController;

  bool _isLoading = true;
  bool _isTestingSync = false;
  String? _syncTestResult;
  bool _isTestingImmich = false;
  String? _immichStatusMessage;
  bool _isTestingDropbox = false;
  String? _dropboxStatusMessage;

  @override
  void initState() {
    super.initState();
    _geminiKeyController = TextEditingController();
    _serverUrlController = TextEditingController();
    _serverPassController = TextEditingController();
    _immichUrlController = TextEditingController();
    _immichApiKeyController = TextEditingController();
    _gdriveFolderController = TextEditingController();
    _dropboxTokenController = TextEditingController();
    _dropboxFoldersController = TextEditingController();
    _load();
  }

  Future<void> _load() async {
    final storage = ref.read(secureStorageProvider);
    final geminiKey = await storage.getGeminiApiKey();
    final serverUrl = await storage.getServerUrl();
    final serverPass = await storage.getServerAuthToken();
    final immichUrl = await storage.getImmichUrl();
    final gdriveFolder = await storage.getGoogleDriveFolderId();
    final dropboxToken = await storage.getDropboxToken();
    final dropboxFolders = await storage.getDropboxFolders();

    if (!mounted) return;
    setState(() {
      _geminiKeyController.text = geminiKey ?? '';
      _serverUrlController.text = serverUrl;
      _serverPassController.text = serverPass;
      _immichUrlController.text = immichUrl;
      _gdriveFolderController.text = gdriveFolder ?? '';
      _dropboxTokenController.text = dropboxToken ?? '';
      _dropboxFoldersController.text = dropboxFolders.join(', ');
      _isLoading = false;
    });

    final photoRepo = ref.read(photoRepositoryProvider);
    if (photoRepo != null) {
      final immichConfig = await photoRepo.getImmichConfig();
      if (immichConfig != null && mounted) {
        setState(() {
          if (immichConfig['immichUrl'] != null) {
            _immichUrlController.text = immichConfig['immichUrl'];
          }
          final status = immichConfig['connectionStatus'];
          final hasKey = immichConfig['hasApiKey'] == true;
          final version = immichConfig['serverVersion'];
          final verStr = version != null ? 'v${version['major']}.${version['minor']}.${version['patch']}' : '';
          _immichStatusMessage = status == 'connected'
              ? 'Connected to Immich $verStr ${hasKey ? "(API key active)" : "(no API key)"}'
              : 'Immich status: $status';
        });
      }
    }
  }

  @override
  void dispose() {
    _geminiKeyController.dispose();
    _serverUrlController.dispose();
    _serverPassController.dispose();
    _immichUrlController.dispose();
    _immichApiKeyController.dispose();
    _gdriveFolderController.dispose();
    _dropboxTokenController.dispose();
    _dropboxFoldersController.dispose();
    super.dispose();
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final gmail = ref.watch(gmailServiceProvider);
    final googleUser = gmail?.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('Connections & Sync')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screen,
                AppSpacing.md,
                AppSpacing.screen,
                AppSpacing.xxxl,
              ),
              children: [
                // --- Google account ---
                AppSection(
                  icon: Icons.account_circle_outlined,
                  iconColor: AppColors.primaryLight,
                  title: 'Google account',
                  subtitle: 'Gmail inbox reading & replies, plus Google Calendar gig sync.',
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: googleUser != null ? AppColors.secondary : AppColors.surfaceLight,
                        child: Icon(
                          googleUser != null ? Icons.check : Icons.person_outline,
                          size: 20,
                          color: googleUser != null ? Colors.white : AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              googleUser?.displayName ?? 'Not connected',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              googleUser?.email ?? 'Sign in to authorise Gmail & Calendar',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      googleUser != null
                          ? OutlinedButton(
                              onPressed: () => gmail?.signOut(),
                              child: const Text('Disconnect'),
                            )
                          : FilledButton(
                              onPressed: () => gmail?.signIn(),
                              child: const Text('Sign In'),
                            ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sectionGap),

                // --- Gemini AI ---
                AppSection(
                  icon: Icons.auto_awesome_outlined,
                  iconColor: AppColors.accent,
                  title: 'Gemini AI',
                  subtitle: 'Powers handwritten setlist OCR, email drafting and invoice generation.',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: _geminiKeyController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Gemini API key',
                          hintText: 'AIzaSy…',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'Stored in the device hardware keystore (AES-256). Model: Gemini 2.0 Flash with 1.5 Flash fallback.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: FilledButton(
                          onPressed: () async {
                            final storage = ref.read(secureStorageProvider);
                            await storage.setGeminiApiKey(_geminiKeyController.text);
                            if (context.mounted) _snack('Gemini API key saved to the encrypted keystore.');
                          },
                          child: const Text('Save Key'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sectionGap),

                // --- Sync server ---
                AppSection(
                  icon: Icons.sync_outlined,
                  iconColor: AppColors.info,
                  title: 'Band sync server',
                  subtitle: 'Two-way sync of tasks, gigs and finances across all members\u2019 phones.',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: _serverUrlController,
                        decoration: const InputDecoration(
                          labelText: 'Server URL',
                          hintText: 'http://152.67.103.169:3001',
                        ),
                        keyboardType: TextInputType.url,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      TextField(
                        controller: _serverPassController,
                        obscureText: true,
                        decoration: const InputDecoration(labelText: 'Band sync password'),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: [
                          FilledButton(
                            onPressed: () async {
                              final storage = ref.read(secureStorageProvider);
                              await storage.setServerUrl(_serverUrlController.text);
                              await storage.setServerAuthToken(_serverPassController.text);
                              if (context.mounted) _snack('Sync server settings updated.');
                            },
                            child: const Text('Save Server Settings'),
                          ),
                          OutlinedButton(
                            onPressed: _isTestingSync
                                ? null
                                : () async {
                                    setState(() {
                                      _isTestingSync = true;
                                      _syncTestResult = null;
                                    });
                                    try {
                                      final sync = ref.read(syncServiceProvider);
                                      final success = await sync?.syncNow() ?? false;
                                      if (!mounted) return;
                                      setState(() {
                                        _syncTestResult = success
                                            ? 'Connected & synced successfully.'
                                            : 'Offline queue active — cannot reach the server.';
                                      });
                                    } catch (e) {
                                      if (!mounted) return;
                                      setState(() => _syncTestResult = 'Connection test failed: $e');
                                    } finally {
                                      if (mounted) setState(() => _isTestingSync = false);
                                    }
                                  },
                            child: _isTestingSync
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : const Text('Test Connection'),
                          ),
                        ],
                      ),
                      if (_syncTestResult != null) ...[
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          _syncTestResult!,
                          style: TextStyle(
                            color: _syncTestResult!.contains('successfully') ? AppColors.success : AppColors.warning,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sectionGap),

                // --- Immich photo vault ---
                AppSection(
                  icon: Icons.photo_library_outlined,
                  iconColor: AppColors.secondary,
                  title: 'Immich photo vault',
                  subtitle: 'High-resolution gig photos with automatic tagging and downloads.',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: _immichUrlController,
                        decoration: const InputDecoration(
                          labelText: 'Immich server URL',
                          hintText: 'http://152.67.103.169:2283',
                        ),
                        keyboardType: TextInputType.url,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      TextField(
                        controller: _immichApiKeyController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Immich API key',
                          hintText: 'Paste your Immich API key',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      TextField(
                        controller: _gdriveFolderController,
                        decoration: const InputDecoration(
                          labelText: 'Google Drive folder ID (optional)',
                          hintText: 'Fallback photo backup folder',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: [
                          FilledButton(
                            onPressed: () async {
                              final photoRepo = ref.read(photoRepositoryProvider);
                              final storage = ref.read(secureStorageProvider);
                              await storage.setGoogleDriveFolderId(_gdriveFolderController.text);
                              if (photoRepo != null) {
                                final ok = await photoRepo.saveImmichConfig(
                                  immichUrl: _immichUrlController.text,
                                  apiKey: _immichApiKeyController.text,
                                );
                                if (context.mounted) {
                                  _snack(ok ? 'Photo vault configuration saved.' : 'Failed to save photo vault config.');
                                }
                              }
                            },
                            child: const Text('Save Photo Vault Config'),
                          ),
                          OutlinedButton(
                            onPressed: _isTestingImmich
                                ? null
                                : () async {
                                    setState(() => _isTestingImmich = true);
                                    try {
                                      final photoRepo = ref.read(photoRepositoryProvider);
                                      final cfg = await photoRepo?.getImmichConfig();
                                      if (!mounted) return;
                                      setState(() {
                                        if (cfg != null) {
                                          final status = cfg['connectionStatus'];
                                          final ver = cfg['serverVersion'];
                                          final verStr = ver != null ? 'v${ver['major']}.${ver['minor']}.${ver['patch']}' : '';
                                          final total = cfg['totalPhotos'] ?? 0;
                                          _immichStatusMessage = status == 'connected'
                                              ? 'Connected — Immich $verStr ($total band photos in vault)'
                                              : 'Status: $status';
                                        } else {
                                          _immichStatusMessage = 'Cannot reach the Immich proxy.';
                                        }
                                      });
                                    } catch (e) {
                                      if (!mounted) return;
                                      setState(() => _immichStatusMessage = 'Connection test failed: $e');
                                    } finally {
                                      if (mounted) setState(() => _isTestingImmich = false);
                                    }
                                  },
                            child: _isTestingImmich
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : const Text('Test Connection'),
                          ),
                        ],
                      ),
                      if (_immichStatusMessage != null) ...[
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          _immichStatusMessage!,
                          style: TextStyle(
                            color: _immichStatusMessage!.contains('Connected') ? AppColors.success : AppColors.warning,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sectionGap),

                // --- Dropbox demos ---
                AppSection(
                  icon: Icons.cloud_outlined,
                  iconColor: AppColors.info,
                  title: 'Dropbox demos',
                  subtitle: 'Auto-detect song demos and chord charts from your Dropbox folders.',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: _dropboxTokenController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Access token',
                          hintText: 'Dropbox App Console → generate access token',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      TextField(
                        controller: _dropboxFoldersController,
                        decoration: const InputDecoration(
                          labelText: 'Watched folders',
                          hintText: '/Demos, /Recordings',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: [
                          FilledButton(
                            onPressed: () async {
                              final storage = ref.read(secureStorageProvider);
                              await storage.setDropboxToken(_dropboxTokenController.text);
                              await storage.setDropboxFolders(_dropboxFoldersController.text);
                              if (!context.mounted) return;
                              _snack('Dropbox settings saved.');
                              // Kick off a detection scan right away.
                              final repo = ref.read(demoRepositoryProvider);
                              final dropbox = ref.read(dropboxServiceProvider);
                              if (repo != null) {
                                try {
                                  final added = await repo.importFromDropbox(dropbox);
                                  if (context.mounted && added > 0) {
                                    _snack('$added new demos detected.');
                                  }
                                } catch (_) {}
                              }
                            },
                            child: const Text('Save & Scan'),
                          ),
                          OutlinedButton(
                            onPressed: _isTestingDropbox
                                ? null
                                : () async {
                                    setState(() {
                                      _isTestingDropbox = true;
                                      _dropboxStatusMessage = null;
                                    });
                                    try {
                                      final storage = ref.read(secureStorageProvider);
                                      await storage.setDropboxToken(_dropboxTokenController.text);
                                      final dropbox = ref.read(dropboxServiceProvider);
                                      final name = await dropbox.currentAccountName();
                                      if (!mounted) return;
                                      setState(() => _dropboxStatusMessage = 'Connected as $name');
                                    } catch (e) {
                                      if (!mounted) return;
                                      setState(() => _dropboxStatusMessage = 'Connection failed: $e');
                                    } finally {
                                      if (mounted) setState(() => _isTestingDropbox = false);
                                    }
                                  },
                            child: _isTestingDropbox
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : const Text('Test Connection'),
                          ),
                        ],
                      ),
                      if (_dropboxStatusMessage != null) ...[
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          _dropboxStatusMessage!,
                          style: TextStyle(
                            color: _dropboxStatusMessage!.contains('Connected') ? AppColors.success : AppColors.warning,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
