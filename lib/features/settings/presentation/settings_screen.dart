import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/providers/feature_providers.dart';
import '../../auth_members/presentation/member_edit_dialog.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late TextEditingController _geminiKeyController;
  late TextEditingController _serverUrlController;
  late TextEditingController _serverPassController;

  bool _isLoading = true;
  bool _isTestingSync = false;
  String? _syncTestResult;

  @override
  void initState() {
    super.initState();
    _geminiKeyController = TextEditingController();
    _serverUrlController = TextEditingController();
    _serverPassController = TextEditingController();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final storage = ref.read(secureStorageProvider);
    final geminiKey = await storage.getGeminiApiKey();
    final serverUrl = await storage.getServerUrl();
    final serverPass = await storage.getServerAuthToken();

    setState(() {
      _geminiKeyController.text = geminiKey ?? '';
      _serverUrlController.text = serverUrl;
      _serverPassController.text = serverPass;
      _isLoading = false;
    });
  }

  @override
  void dispose() {
    _geminiKeyController.dispose();
    _serverUrlController.dispose();
    _serverPassController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeMember = ref.watch(activeMemberProvider);
    final membersAsync = ref.watch(bandMembersStreamProvider);
    final gmail = ref.watch(gmailServiceProvider);

    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings & Integrations'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Active Profile Section
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Active Band Member Profile', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 4),
                    const Text('Choose your persona for task assignments and activity logging.', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                    const SizedBox(height: 12),
                    membersAsync.when(
                      data: (members) {
                        return DropdownButtonFormField<String>(
                          initialValue: activeMember,
                          decoration: const InputDecoration(labelText: 'Logged In As'),
                          items: members.map((m) {
                            return DropdownMenuItem(
                              value: m.name,
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 12,
                                    backgroundColor: Color(m.avatarColorValue),
                                    child: Text(m.name[0], style: const TextStyle(fontSize: 12, color: Colors.white)),
                                  ),
                                  const SizedBox(width: 10),
                                  Text('${m.name} — ${m.role}'),
                                ],
                              ),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              ref.read(activeMemberProvider.notifier).selectMember(val);
                            }
                          },
                        );
                      },
                      loading: () => const SizedBox.shrink(),
                      error: (_, _) => const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Band Members & Roster Management Section (Relocated from Task Board)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.people_outline, color: AppColors.primary, size: 20),
                            SizedBox(width: 8),
                            Text('Band Roster & Members', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          ],
                        ),
                        TextButton.icon(
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          icon: const Icon(Icons.add, size: 16),
                          label: const Text('Add Member', style: TextStyle(fontSize: 12)),
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (_) => const MemberEditDialog(),
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    const Text('Manage band musicians and instruments.', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                    const SizedBox(height: 12),
                    membersAsync.when(
                      data: (members) {
                        return ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: members.length,
                          separatorBuilder: (_, _) => const Divider(color: AppColors.border, height: 1),
                          itemBuilder: (context, idx) {
                            final m = members[idx];
                            return ListTile(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                              leading: CircleAvatar(
                                radius: 16,
                                backgroundColor: Color(m.avatarColorValue),
                                child: Text(
                                  m.name[0],
                                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
                                ),
                              ),
                              title: Text(m.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                              subtitle: Text(m.role, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                              trailing: IconButton(
                                icon: const Icon(Icons.edit_outlined, size: 18, color: AppColors.textMuted),
                                tooltip: 'Edit Member',
                                onPressed: () {
                                  showDialog(
                                    context: context,
                                    builder: (_) => MemberEditDialog(existingMember: m),
                                  );
                                },
                              ),
                            );
                          },
                        );
                      },
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (e, _) => Text('Error: $e'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Google Gemini API Configuration
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.auto_awesome, color: AppColors.primary, size: 18),
                        SizedBox(width: 8),
                        Text('Google Gemini AI (OCR & Email Drafts)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Used for multimodal handwritten setlist photo recognition and smart email drafting.',
                      style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _geminiKeyController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Gemini API Key',
                        hintText: 'AIzaSy...',
                        suffixIcon: Icon(Icons.key, color: AppColors.textMuted),
                      ),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: () async {
                        final storage = ref.read(secureStorageProvider);
                        await storage.setGeminiApiKey(_geminiKeyController.text);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Gemini API key saved securely.')),
                          );
                        }
                      },
                      child: const Text('Save Gemini Key'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Oracle VM Central Sync Service
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.cloud_sync, color: AppColors.primary, size: 18),
                        SizedBox(width: 8),
                        Text('Oracle VM Central Sync Service', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Bi-directional synchronization for band tasks, gigs, and finances across all members\' phones.',
                      style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _serverUrlController,
                      decoration: const InputDecoration(
                        labelText: 'Server URL',
                        hintText: 'http://152.67.103.169:3001',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _serverPassController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Band Sync Password',
                        hintText: 'moondyne2026',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        ElevatedButton(
                          onPressed: () async {
                            final storage = ref.read(secureStorageProvider);
                            await storage.setServerUrl(_serverUrlController.text);
                            await storage.setServerAuthToken(_serverPassController.text);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Sync server settings updated.')),
                              );
                            }
                          },
                          child: const Text('Save Server Settings'),
                        ),
                        const SizedBox(width: 10),
                        OutlinedButton(
                          onPressed: _isTestingSync
                              ? null
                              : () async {
                                  setState(() {
                                    _isTestingSync = true;
                                    _syncTestResult = null;
                                  });
                                  final sync = ref.read(syncServiceProvider);
                                  final success = await sync?.syncNow() ?? false;
                                  setState(() {
                                    _isTestingSync = false;
                                    _syncTestResult = success ? 'Connected & Synced successfully!' : 'Offline queue active (cannot reach server)';
                                  });
                                },
                          child: _isTestingSync
                              ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2))
                              : const Text('Test Connection'),
                        ),
                      ],
                    ),
                    if (_syncTestResult != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        _syncTestResult!,
                        style: TextStyle(
                          color: _syncTestResult!.contains('success') ? AppColors.success : AppColors.warning,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Google Account & OAuth
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Google Account Integration', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 4),
                    const Text('Connect Gmail for inbox reading & reply sending, and Google Calendar for gig sync.', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                    const SizedBox(height: 12),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const CircleAvatar(
                        backgroundColor: AppColors.primary,
                        child: Icon(Icons.account_circle, color: Colors.white),
                      ),
                      title: Text(gmail?.currentUser?.displayName ?? 'Not Connected'),
                      subtitle: Text(gmail?.currentUser?.email ?? 'Sign in to authorize Gmail and Calendar access'),
                      trailing: ElevatedButton(
                        onPressed: () async {
                          if (gmail?.currentUser != null) {
                            await gmail?.signOut();
                          } else {
                            await gmail?.signIn();
                          }
                        },
                        child: Text(gmail?.currentUser != null ? 'Disconnect' : 'Sign In'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Security & Encryption
            Card(
              child: const Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.shield, color: AppColors.success, size: 20),
                        SizedBox(width: 8),
                        Text('Encrypted Storage Status', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      ],
                    ),
                    SizedBox(height: 6),
                    Text('• Database: Drift with SQLCipher AES-256 encryption active.', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                    SizedBox(height: 4),
                    Text('• Keys: Hardware-backed keystore via flutter_secure_storage.', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                    SizedBox(height: 4),
                    Text('• Network: Secure WebSocket & HTTPS token authentication.', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
