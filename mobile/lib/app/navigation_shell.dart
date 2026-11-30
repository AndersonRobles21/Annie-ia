import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/state/navigation_provider.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/app_navigation.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/outfits/presentation/outfits_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/wardrobe/presentation/wardrobe_screen.dart';
import 'router.dart';

class NavigationShell extends ConsumerWidget {
  const NavigationShell({super.key});

  static const _pages = [
    HomeScreen(),
    WardrobeScreen(),
    OutfitsScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedIndex = ref.watch(selectedTabProvider);
    final wide = MediaQuery.sizeOf(context).width >= 1024;
    void select(int index) =>
        ref.read(selectedTabProvider.notifier).select(index);
    void openAddGarment() =>
        Navigator.of(context).pushNamed(AppRoutes.addGarment);

    return Scaffold(
      body: Row(
        children: [
          if (wide)
            AnnieNavigationRail(
              selectedIndex: selectedIndex,
              onSelected: select,
              onAdd: openAddGarment,
            ),
          Expanded(
            child: SafeArea(
              child: IndexedStack(index: selectedIndex, children: _pages),
            ),
          ),
        ],
      ),
      bottomNavigationBar: wide
          ? null
          : AnnieBottomNavigation(
              selectedIndex: selectedIndex,
              onSelected: select,
              onAdd: openAddGarment,
            ),
    );
  }
}
