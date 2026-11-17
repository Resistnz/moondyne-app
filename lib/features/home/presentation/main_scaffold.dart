import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/providers/feature_providers.dart';
import '../../../core/theme/design_tokens.dart';
import '../../dashboard/presentation/dashboard_screen.dart';
import '../../demos/presentation/demos_screen.dart';
import '../../emails/presentation/email_inbox_screen.dart';
import '../../finances/presentation/finance_screen.dart';
import '../../gigs/presentation/gig_list_screen.dart';
import '../../photos/presentation/photo_gallery_screen.dart';
import '../../setlist_ocr/presentation/setlist_scanner_screen.dart';
import '../../settings/presentation/settings_screen.dart';
import '../../songs/presentation/song_list_screen.dart';
import '../../tasks/presentation/task_board_screen.dart';

class MainScaffold extends ConsumerStatefulWidget {
  const MainScaffold({super.key});

  @override
  ConsumerState<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends ConsumerState<MainScaffold> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    DashboardScreen(),
    GigListScreen(),
    SongListScreen(),
    DemosScreen(),
    FinanceScreen(),
    TaskBoardScreen(),
  ];

  void _goToTab(int index) {
    setState(() => _currentIndex = index);
    Navigator.pop(context);
  }

  void _push(Widget screen) {
    Navigator.pop(context);
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final emailsAsync = ref.watch(emailsStreamProvider);
    final pendingDraftsCount = emailsAsync.value?.where((e) => e.draftStatus == 'pending_review').length ?? 0;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      drawer: Drawer(
        backgroundColor: AppColors.surface,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Brand header
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.xl, AppSpacing.xl, AppSpacing.lg),
                child: Text(
                  'MOONDYNE',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2.0,
                  ),
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  children: [
                    _DrawerItem(
                      icon: Icons.home_outlined,
                      label: 'Home',
                      selected: _currentIndex == 0,
                      onTap: () => _goToTab(0),
                    ),
                    _DrawerItem(
                      icon: Icons.calendar_month_outlined,
                      label: 'Gigs',
                      selected: _currentIndex == 1,
                      onTap: () => _goToTab(1),
                    ),
                    _DrawerItem(
                      icon: Icons.music_note_outlined,
                      label: 'Songs',
                      selected: _currentIndex == 2,
                      onTap: () => _goToTab(2),
                    ),
                    _DrawerItem(
                      icon: Icons.album_outlined,
                      label: 'Demos',
                      selected: _currentIndex == 3,
                      onTap: () => _goToTab(3),
                    ),
                    _DrawerItem(
                      icon: Icons.account_balance_wallet_outlined,
                      label: 'Finances',
                      selected: _currentIndex == 4,
                      onTap: () => _goToTab(4),
                    ),
                    _DrawerItem(
                      icon: Icons.groups_outlined,
                      label: 'Band',
                      selected: _currentIndex == 5,
                      onTap: () => _goToTab(5),
                    ),
                    const Padding(
                      padding: EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.lg, AppSpacing.xl, AppSpacing.sm),
                      child: Text('TOOLS', style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.0,
                      )),
                    ),
                    _DrawerItem(
                      icon: Icons.camera_alt_outlined,
                      label: 'Scan Setlist',
                      iconColor: AppColors.accent,
                      onTap: () => _push(const SetlistScannerScreen()),
                    ),
                    _DrawerItem(
                      icon: Icons.mail_outline,
                      label: 'Inbox',
                      iconColor: AppColors.secondary,
                      badgeCount: pendingDraftsCount,
                      onTap: () => _push(const EmailInboxScreen()),
                    ),
                    _DrawerItem(
                      icon: Icons.photo_library_outlined,
                      label: 'Photo Vault',
                      iconColor: AppColors.primaryLight,
                      onTap: () => _push(const PhotoGalleryScreen()),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              _DrawerItem(
                icon: Icons.settings_outlined,
                label: 'Settings',
                onTap: () => _push(const SettingsScreen()),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ),
        ),
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (idx) => setState(() => _currentIndex = idx),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: 'Gigs',
          ),
          NavigationDestination(
            icon: Icon(Icons.music_note_outlined),
            selectedIcon: Icon(Icons.music_note),
            label: 'Songs',
          ),
          NavigationDestination(
            icon: Icon(Icons.album_outlined),
            selectedIcon: Icon(Icons.album),
            label: 'Demos',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet),
            label: 'Finances',
          ),
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups),
            label: 'Band',
          ),
        ],
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final Color? iconColor;
  final int badgeCount;
  final VoidCallback onTap;

  const _DrawerItem({
    required this.icon,
    required this.label,
    this.selected = false,
    this.iconColor,
    this.badgeCount = 0,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, size: 22, color: selected ? AppColors.primaryLight : (iconColor ?? AppColors.textSecondary)),
      title: Text(
        label,
        style: TextStyle(
          fontSize: 15,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color: selected ? AppColors.primaryLight : AppColors.textPrimary,
        ),
      ),
      selected: selected,
      selectedTileColor: AppColors.primary.withValues(alpha: 0.10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      trailing: badgeCount > 0
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$badgeCount',
                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
              ),
            )
          : null,
      onTap: onTap,
    );
  }
}
