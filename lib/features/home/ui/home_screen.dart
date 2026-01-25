import 'package:doctor_finder/features/doctor_finder/screens/doctor_finder_screen.dart';
import 'package:doctor_finder/features/feed/screens/feed_screen.dart';
import 'package:doctor_finder/features/my_profile/screens/my_profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/ui_layout_provider.dart';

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
    final navigationRail = NavigationRail(
      selectedIndex: _currentIndex,
      onDestinationSelected: (index) =>
          setState(() => _currentIndex = index),
      labelType: NavigationRailLabelType.all,
      destinations: const [
        NavigationRailDestination(
          icon: Icon(Icons.medical_services),
          label: Text('Search'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.list),
          label: Text('Feed'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.person),
          label: Text('Me'),
        ),
      ],
    );
    return Banner(
      message: 'BETA',
      textDirection: TextDirection.ltr,
      location: BannerLocation.topEnd,
      child: Scaffold(
        body: isDesktopUi
            ? Row(
                children: [
                  SafeArea(
                    child: navigationRail,
                  ),
                  const VerticalDivider(width: 1),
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
