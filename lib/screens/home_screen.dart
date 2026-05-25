import 'package:flutter/material.dart';

import '../utils/app_localizations.dart';
import '../utils/app_theme.dart';
import 'scan/camera_scan_screen.dart';
import 'tabs/dashboard_tab.dart';
import 'tabs/favorites_tab.dart';
import 'tabs/profile_tab.dart';
import 'tabs/shopping_tab.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  final _tabs = const [
    DashboardTab(),
    FavoritesTab(),
    ShoppingTab(),
    ProfileTab(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: SafeArea(
        bottom: false,
        child: IndexedStack(index: _index, children: _tabs),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CameraScanScreen()),
          );
        },
        backgroundColor: AppTheme.goldAccent,
        foregroundColor: Colors.black,
        icon: const Icon(Icons.camera_alt_rounded),
        label: Text(context.t('scan')),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: SafeArea(
        top: false,
        child: BottomAppBar(
          color: AppTheme.themedSurfacePanel(context),
          shape: const CircularNotchedRectangle(),
          notchMargin: 10,
          child: SizedBox(
            height: 74,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavButton(
                  icon: Icons.home_rounded,
                  label: context.t('home'),
                  selected: _index == 0,
                  onTap: () => setState(() => _index = 0),
                ),
                _NavButton(
                  icon: Icons.favorite_rounded,
                  label: context.t('favorites'),
                  selected: _index == 1,
                  onTap: () => setState(() => _index = 1),
                ),
                const SizedBox(width: 28),
                _NavButton(
                  icon: Icons.shopping_bag_rounded,
                  label: context.t('shop'),
                  selected: _index == 2,
                  onTap: () => setState(() => _index = 2),
                ),
                _NavButton(
                  icon: Icons.person_rounded,
                  label: context.t('profile'),
                  selected: _index == 3,
                  onTap: () => setState(() => _index = 3),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        width: 72,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: selected
                  ? AppTheme.goldAccent
                  : AppTheme.themedMutedText(context),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                color: selected
                    ? AppTheme.goldAccent
                    : AppTheme.themedMutedText(context),
                fontSize: 12,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
