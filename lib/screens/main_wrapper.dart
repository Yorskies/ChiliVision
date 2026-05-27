import 'package:flutter/material.dart';

import 'home/home_screen.dart';
import 'info/info_screen.dart';
import 'about/about_screen.dart';

/// The main wrapper screen that holds the [BottomNavigationBar]
/// and manages navigation state between the three primary pages.
///
/// Uses [IndexedStack] to keep all child pages alive in memory,
/// ensuring instant tab switching without rebuilding widgets
/// or losing scroll position / local state.
class MainWrapper extends StatefulWidget {
  const MainWrapper({super.key});

  @override
  State<MainWrapper> createState() => _MainWrapperState();
}

class _MainWrapperState extends State<MainWrapper> {
  /// Index of the currently active tab (0 = Beranda, 1 = Informasi, 2 = Tentang).
  int _currentIndex = 0;

  /// Notifies [HomeScreen] whether it is the currently visible tab.
  ///
  /// Because [IndexedStack] keeps all pages mounted, lifecycle methods
  /// like [deactivate] won't fire on tab switches. This notifier lets
  /// HomeScreen dispose its camera when the user navigates away.
  final ValueNotifier<bool> _isHomeActive = ValueNotifier<bool>(true);

  /// The three primary pages, built lazily in [build] so we can
  /// pass [_isHomeActive] to [HomeScreen].
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      HomeScreen(isTabActive: _isHomeActive),
      const InfoScreen(),
      const AboutScreen(),
    ];
  }

  @override
  void dispose() {
    _isHomeActive.dispose();
    super.dispose();
  }

  /// Handles taps on the bottom navigation items.
  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
    _isHomeActive.value = (index == 0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ── Body ──────────────────────────────────────────
      // IndexedStack shows only the widget at [_currentIndex],
      // but keeps all others mounted in the tree for instant switching.
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),

      // ── Bottom Navigation Bar ─────────────────────────
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          // Subtle top shadow for visual depth separation
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(13), // ~5% opacity
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: _onTabTapped,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home_rounded),
              label: 'Beranda',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.eco_outlined),
              activeIcon: Icon(Icons.eco_rounded),
              label: 'Informasi',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.info_outline_rounded),
              activeIcon: Icon(Icons.info_rounded),
              label: 'Tentang',
            ),
          ],
        ),
      ),
    );
  }
}
