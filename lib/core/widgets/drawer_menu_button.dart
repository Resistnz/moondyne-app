import 'package:flutter/material.dart';

/// Navigation leading for the main tab screens.
///
/// Tab screens build their own Scaffold/AppBar inside the root MainScaffold,
/// so the automatic hamburger (which only appears on the Scaffold that owns
/// the drawer) never shows. On the root route this button opens the root
/// drawer.
///
/// Some tab screens (e.g. Treasury) are ALSO pushed as standalone routes from
/// other screens. In that case the drawer would open *behind* the pushed
/// route — invisible and useless — so we show a normal Back button instead,
/// guaranteeing the user can always leave.
///
/// `ModalRoute.isFirst` is a stable property of the route itself (pushing
/// more routes on top does not change it), so this never goes stale.
class DrawerMenuButton extends StatelessWidget {
  const DrawerMenuButton({super.key});

  @override
  Widget build(BuildContext context) {
    final route = ModalRoute.of(context);
    final isRootRoute = route == null || route.isFirst;

    if (!isRootRoute) {
      return const BackButton();
    }

    return IconButton(
      icon: const Icon(Icons.menu, size: 24),
      tooltip: 'Menu',
      onPressed: () {
        context.findRootAncestorStateOfType<ScaffoldState>()?.openDrawer();
      },
    );
  }
}
