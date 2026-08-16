import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';

class InstructorShellScreen extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const InstructorShellScreen({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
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
          _buildDest(0, Icons.home_outlined, Icons.home, 'Dashboard'),
          _buildDest(1, Icons.upload_file_outlined, Icons.upload_file, 'Courses'),
          _buildDest(2, Icons.checklist_outlined, Icons.checklist, 'Review'),
          _buildDest(3, Icons.description_outlined, Icons.description, 'Exams'),
          _buildDest(4, Icons.person_outline, Icons.person, 'Profile'),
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
