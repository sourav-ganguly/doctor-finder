import 'package:doctor_finder/features/doctor_finder/screens/doctor_finder_screen.dart';
import 'package:doctor_finder/features/feed/screens/feed_screen.dart';
import 'package:doctor_finder/features/my_profile/screens/my_profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/ui_layout_provider.dart';
import '../../../core/theme/app_theme.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  static void open(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => const HomeScreen(),
      ),
      (route) => false,
    );
  }

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const DoctorFinderScreen(),
    const FeedScreen(),
    const MyProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final isDesktopUi = ref.watch(isDesktopUiProvider(context));
    final bottomNavigationBar = BottomNavigationBar(
      currentIndex: _currentIndex,
      onTap: (index) => setState(() => _currentIndex = index),
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.medical_services),
          label: 'Search',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.list),
          label: 'Feed',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person),
          label: 'Me',
        ),
      ],
    );
    const sideNavWidth = 170.0;
    Widget navButton({
      required bool selected,
      required IconData icon,
      required String label,
      required VoidCallback onTap,
    }) {
      final color =
          selected ? AppTheme.primaryColor : OrionColors.neutral600;
      final backgroundColor =
          selected ? OrionColors.litmus100 : Colors.transparent;
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            child: Row(
              children: [
                Icon(icon, size: 22, color: color),
                const SizedBox(width: 12),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return Banner(
      message: 'BETA',
      textDirection: TextDirection.ltr,
      location: BannerLocation.topEnd,
      child: Scaffold(
        body: isDesktopUi
            ? Row(
                children: [
                  SafeArea(
                    child: Container(
                      width: sideNavWidth,
                      decoration: const BoxDecoration(
                        color: OrionColors.neutral25,
                        border: Border(
                          right: BorderSide(
                            color: OrionColors.neutral100,
                            width: 1,
                          ),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const SizedBox(height: 12),
                            navButton(
                              selected: _currentIndex == 0,
                              icon: Icons.medical_services,
                              label: 'Search',
                              onTap: () => setState(() => _currentIndex = 0),
                            ),
                            const SizedBox(height: 6),
                            navButton(
                              selected: _currentIndex == 1,
                              icon: Icons.list,
                              label: 'Feed',
                              onTap: () => setState(() => _currentIndex = 1),
                            ),
                            const Spacer(),
                            navButton(
                              selected: _currentIndex == 2,
                              icon: Icons.person,
                              label: 'Me',
                              onTap: () => setState(() => _currentIndex = 2),
                            ),
                            const SizedBox(height: 12),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: _screens[_currentIndex],
                  ),
                ],
              )
            : _screens[_currentIndex],
        bottomNavigationBar: isDesktopUi ? null : bottomNavigationBar,
      ),
    );
  }
}
