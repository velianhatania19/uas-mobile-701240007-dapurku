import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/recipe_provider.dart';
import 'about_screen.dart';
import 'favorite_screen.dart';
import 'home_screen.dart';
import 'stats_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;

  void _goToTab(int index) {
    setState(() => _selectedIndex = index);
  }

  void _openCategoryOnHome(String category) {
    context.read<RecipeProvider>().setCategory(category);
    setState(() => _selectedIndex = 0);
  }

  @override
  Widget build(BuildContext context) {
    final favCount = context.select<RecipeProvider, int>(
      (provider) => provider.favoriteRecipes.length,
    );

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          HomeScreen(isTab: true),
          const FavoriteScreen(isTab: true),
          StatsScreen(
            isTab: true,
            onSelectCategory: _openCategoryOnHome,
            onOpenFavorites: () => _goToTab(1),
          ),
          const AboutScreen(isTab: true),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _goToTab,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        indicatorColor: const Color(0xFFFFE6D4),
        elevation: 6,
        shadowColor: Colors.black.withValues(alpha: 0.12),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded, color: Color(0xFFD96B27)),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: favCount > 0,
              backgroundColor: const Color(0xFFE53935),
              label: Text('$favCount', style: const TextStyle(fontSize: 10)),
              child: const Icon(Icons.favorite_outline_rounded),
            ),
            selectedIcon: Badge(
              isLabelVisible: favCount > 0,
              backgroundColor: const Color(0xFFE53935),
              label: Text('$favCount', style: const TextStyle(fontSize: 10)),
              child: const Icon(
                Icons.favorite_rounded,
                color: Color(0xFFD96B27),
              ),
            ),
            label: 'Favorit',
          ),
          const NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(
              Icons.bar_chart_rounded,
              color: Color(0xFFD96B27),
            ),
            label: 'Grafik',
          ),
          const NavigationDestination(
            icon: Icon(Icons.info_outline_rounded),
            selectedIcon: Icon(Icons.info_rounded, color: Color(0xFFD96B27)),
            label: 'Tentang',
          ),
        ],
      ),
    );
  }
}
