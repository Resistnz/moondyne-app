import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/providers/feature_providers.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/widgets/app_widgets.dart';
import 'about_settings_page.dart';
import 'band_profile_page.dart';
import 'connections_page.dart';
import 'invoice_settings_page.dart';
import 'roster_page.dart';

/// The single home for everything configurable in the app: band identity,
/// roster, invoicing & banking, and service connections. Feature screens link
/// here instead of duplicating settings fields.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  String _bandName = '';
  String _abn = '';
  String _invoicePreview = '';
  String _bankSummary = '';
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _loadSummaries();
  }

  Future<void> _loadSummaries() async {
    final storage = ref.read(secureStorageProvider);
    final bandName = await storage.getInvoiceBandName();
    final abn = await storage.getInvoiceBandAbn();
    final prefix = await storage.getInvoicePrefix();
    final nextNum = await storage.getInvoiceNextNumber();
    final terms = await storage.getInvoicePaymentTerms();
    final bankName = await storage.getInvoiceBankName();
    if (!mounted) return;
    setState(() {
      _bandName = bandName;
      _abn = abn;
      _invoicePreview = 'Next: $prefix$nextNum • $terms';
      _bankSummary = bankName;
      _loaded = true;
    });
  }

  Future<void> _open(Widget page) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    // Refresh hub summaries when returning from a sub-page.
    await _loadSummaries();
  }

  @override
  Widget build(BuildContext context) {
    final membersAsync = ref.watch(bandMembersStreamProvider);
    final activeMember = ref.watch(activeMemberProvider);
    final gmail = ref.watch(gmailServiceProvider);
    final googleEmail = gmail?.currentUser?.email;

    final memberCount = membersAsync.value?.length ?? 0;
    final rosterSubtitle = _loaded
        ? '$memberCount ${memberCount == 1 ? 'member' : 'members'} • Active: $activeMember'
        : 'Manage musicians & instruments';

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          AppSpacing.md,
          AppSpacing.screen,
          AppSpacing.xxxl,
        ),
        children: [
          SettingsGroup(
            label: 'Band',
            tiles: [
              SettingsTile(
                icon: Icons.badge_outlined,
                iconColor: AppColors.primaryLight,
                title: 'Band Profile',
                subtitle: _loaded ? '$_bandName • ABN $_abn' : 'Name, ABN & contact email',
                onTap: () => _open(const BandProfilePage()),
              ),
              SettingsTile(
                icon: Icons.people_outline,
                iconColor: AppColors.secondary,
                title: 'Members & Roster',
                subtitle: rosterSubtitle,
                onTap: () => _open(const RosterPage()),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sectionGap),
          SettingsGroup(
            label: 'Money',
            tiles: [
              SettingsTile(
                icon: Icons.receipt_long_outlined,
                iconColor: AppColors.accent,
                title: 'Invoicing & Banking',
                subtitle: _loaded ? '$_invoicePreview • $_bankSummary' : 'Invoice numbers, EFT details & terms',
                onTap: () => _open(const InvoiceSettingsPage()),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sectionGap),
          SettingsGroup(
            label: 'Connections',
            tiles: [
              SettingsTile(
                icon: Icons.cloud_outlined,
                iconColor: AppColors.info,
                title: 'Connections & Sync',
                subtitle: googleEmail != null
                    ? 'Google: $googleEmail • Gemini, sync & photo vault'
                    : 'Google account, Gemini AI, sync server & photo vault',
                onTap: () => _open(const ConnectionsPage()),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sectionGap),
          SettingsGroup(
            label: 'About',
            tiles: [
              SettingsTile(
                icon: Icons.shield_outlined,
                iconColor: AppColors.success,
                title: 'Security & Storage',
                subtitle: 'Encryption status & app info',
                onTap: () => _open(const AboutSettingsPage()),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sectionGap),
          Center(
            child: Text(
              'Moondyne',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
            ),
          ),
        ],
      ),
    );
  }
}
