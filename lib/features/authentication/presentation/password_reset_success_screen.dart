import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';

class PasswordResetSuccessScreen extends StatelessWidget {
  const PasswordResetSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 48),
              Center(
                child: Text(
                  'R E V I S I O',
                  style: AppTextStyles.heading1,
                ),
              ),
              const Center(
                child: Text(
                  'STUDY SMARTER',
                  style: TextStyle(letterSpacing: 2, color: AppColors.textSecondary),
                ),
              ),
              const SizedBox(height: 64),
              
              const Center(
                child: CircleAvatar(
                  radius: 40,
                  backgroundColor: AppColors.primaryLight,
                  child: Icon(Icons.check, size: 40, color: AppColors.success),
                ),
              ),
              const SizedBox(height: 32),
              
              Center(
                child: Text(
                  'Password reset\nsuccessful!',
                  style: AppTextStyles.heading2,
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 16),
              
              Center(
                child: Text(
                  'Your password has been updated.\nYou can now sign in with your\nnew password.',
                  style: AppTextStyles.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ),
              
              const Spacer(),
              
              ElevatedButton(
                onPressed: () => context.go('/'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text('Go to login', style: AppTextStyles.button.copyWith(color: Colors.white)),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
