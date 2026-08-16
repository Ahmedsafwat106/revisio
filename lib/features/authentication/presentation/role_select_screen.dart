import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';

class RoleSelectScreen extends StatelessWidget {
  const RoleSelectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 40),
                Center(
                  child: Text(
                    'R E V I S I O',
                    style: AppTextStyles.heading1,
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    'STUDY SMARTER',
                    style: AppTextStyles.bodySmall,
                  ),
                ),
                const SizedBox(height: 48),
                Text(
                  'I am a...',
                  style: AppTextStyles.heading2,
                ),
                const SizedBox(height: 8),
                Text(
                  'Choose your role to continue',
                  style: AppTextStyles.bodyMedium,
                ),
                const SizedBox(height: 32),

                // Student Card
                _RoleCard(
                  title: 'Student',
                  subtitle: 'Generate practice questions, track weak points, and prepare for exams with AI.',
                  icon: Icons.menu_book_rounded,
                  onTap: () => context.push('/login?role=Student'),
                ),
                const SizedBox(height: 16),

                // Instructor Card
                _RoleCard(
                  title: 'Instructor',
                  subtitle: 'Create and review questions, build exams, and share access codes with students.',
                  icon: Icons.person_outline_rounded,
                  onTap: () => context.push('/login?role=Instructor'),
                ),
                const SizedBox(height: 40),

                Center(
                  child: Text(
                    'Your materials and data are always private to you',
                    style: AppTextStyles.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _RoleCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: AppColors.primary),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.heading3),
                  const SizedBox(height: 4),
                  Text(subtitle, style: AppTextStyles.bodySmall),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}