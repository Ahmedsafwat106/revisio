import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class StudentShellScreen extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const StudentShellScreen({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
        destinations: [
          _buildDest(0, Icons.home_outlined, Icons.home, 'Home'),
          _buildDest(1, Icons.auto_awesome_outlined, Icons.auto_awesome, 'Practice'),
          _buildDest(2, Icons.bar_chart_outlined, Icons.bar_chart, 'Stats'),
          _buildDest(3, Icons.person_outline, Icons.person, 'Profile'),
        ],
      ),
    );
  }

  NavigationDestination _buildDest(int index, IconData outline, IconData filled, String label) {
    final isSelected = index == navigationShell.currentIndex;
    return NavigationDestination(
      icon: AnimatedScale(
        scale: isSelected ? 1.15 : 1.0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        child: Icon(outline),
      ),
      selectedIcon: AnimatedScale(
        scale: isSelected ? 1.15 : 1.0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        child: Icon(filled),
      ),
      label: label,
    );
  }
}
