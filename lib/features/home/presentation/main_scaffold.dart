import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/providers/feature_providers.dart';
import '../../dashboard/presentation/dashboard_screen.dart';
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
    FinanceScreen(),
    TaskBoardScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final emailsAsync = ref.watch(emailsStreamProvider);
    final pendingDraftsCount = emailsAsync.value?.where((e) => e.draftStatus == 'pending_review').length ?? 0;

    return Scaffold(
      drawer: Drawer(
        backgroundColor: AppColors.surface,
        child: SafeArea(
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: AppColors.border)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.3),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Image.asset(
                        'assets/images/moondyne_logo.png',
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'MOONDYNE',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 2.0,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          SizedBox(height: 3),
                          Text(
                            'Stage & Rehearsal Companion',
                            style: TextStyle(color: AppColors.textMuted, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              ListTile(
                dense: true,
                leading: const Icon(Icons.home_outlined, size: 20),
                title: const Text('Home', style: TextStyle(fontSize: 14)),
                selected: _currentIndex == 0,
                selectedColor: AppColors.primary,
                onTap: () {
                  setState(() => _currentIndex = 0);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                dense: true,
                leading: const Icon(Icons.calendar_month_outlined, size: 20),
                title: const Text('Gigs', style: TextStyle(fontSize: 14)),
                selected: _currentIndex == 1,
                selectedColor: AppColors.primary,
                onTap: () {
                  setState(() => _currentIndex = 1);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                dense: true,
                leading: const Icon(Icons.music_note_outlined, size: 20),
                title: const Text('Songs', style: TextStyle(fontSize: 14)),
                selected: _currentIndex == 2,
                selectedColor: AppColors.primary,
                onTap: () {
                  setState(() => _currentIndex = 2);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                dense: true,
                leading: const Icon(Icons.account_balance_wallet_outlined, size: 20),
                title: const Text('Finances', style: TextStyle(fontSize: 14)),
                selected: _currentIndex == 3,
                selectedColor: AppColors.primary,
                onTap: () {
                  setState(() => _currentIndex = 3);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                dense: true,
                leading: const Icon(Icons.groups_outlined, size: 20),
                title: const Text('Band', style: TextStyle(fontSize: 14)),
                selected: _currentIndex == 4,
                selectedColor: AppColors.primary,
                onTap: () {
                  setState(() => _currentIndex = 4);
                  Navigator.pop(context);
                },
              ),
              const Divider(color: AppColors.border, height: 24),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'TOOLS',
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
              ),
              ListTile(
                dense: true,
                leading: const Icon(Icons.camera_alt_outlined, color: AppColors.accent, size: 20),
                title: const Text('Scan Setlist', style: TextStyle(fontSize: 14)),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SetlistScannerScreen()),
                  );
                },
              ),
              ListTile(
                dense: true,
                leading: const Icon(Icons.mail_outline, color: AppColors.secondary, size: 20),
                title: const Text('Inbox', style: TextStyle(fontSize: 14)),
                trailing: pendingDraftsCount > 0
                    ? Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.accent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '$pendingDraftsCount',
                          style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      )
                    : null,
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const EmailInboxScreen()),
                  );
                },
              ),
              ListTile(
                dense: true,
                leading: const Icon(Icons.photo_library_outlined, color: AppColors.primary, size: 20),
                title: const Text('Photo Vault', style: TextStyle(fontSize: 14)),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const PhotoGalleryScreen()),
                  );
                },
              ),
              const Spacer(),
              const Divider(color: AppColors.border, height: 1),
              ListTile(
                dense: true,
                leading: const Icon(Icons.settings_outlined, color: AppColors.textMuted, size: 20),
                title: const Text('Settings', style: TextStyle(fontSize: 14)),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SettingsScreen()),
                  );
                },
              ),
              const SizedBox(height: 8),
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
