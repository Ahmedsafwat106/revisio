import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/dependency_injection/injection.dart';
import '../../../core/services/secure_storage_service.dart';
import '../../authentication/presentation/auth_cubit.dart';
import 'package:go_router/go_router.dart';
import '../../../core/widgets/initials_avatar.dart';

class InstructorProfileScreen extends StatefulWidget {
  const InstructorProfileScreen({super.key});

  @override
  State<InstructorProfileScreen> createState() => _InstructorProfileScreenState();
}

class _InstructorProfileScreenState extends State<InstructorProfileScreen> {
  String _name = '';
  String _email = '';

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final token = await getIt<SecureStorageService>().getAccessToken();
    if (token != null) {
      try {
        final decodedToken = JwtDecoder.decode(token);

        final email = decodedToken['http://schemas.xmlsoap.org/ws/2005/05/identity/claims/emailaddress'] ?? decodedToken['email'] ?? 'instructor@university.edu';
        final name = decodedToken['http://schemas.xmlsoap.org/ws/2005/05/identity/claims/name'] ?? decodedToken['name'] ?? 'Prof. Instructor';
        
        String initials = 'PI';
        if (name.isNotEmpty) {
          final parts = name.split(' ');
          if (parts.length > 1) {
            initials = '${parts[0][0]}${parts[1][0]}'.toUpperCase();
          } else {
            initials = name[0].toUpperCase();
          }
        }

        setState(() {
          _email = email;
          _name = name;
        });
      } catch (_) {}
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Profile',
                style: AppTextStyles.heading1.copyWith(color: AppColors.textPrimary),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.withOpacity(0.2)),
                ),
                child: Row(
                  children: [
                    InitialsAvatar(name: _name, radius: 32),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_name, style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                          const SizedBox(height: 4),
                          Text(_email, style: AppTextStyles.bodyMedium.copyWith(color: const Color(0xFF6B65A3))),
                          const SizedBox(height: 4),
                          Text('Department of Chemistry', style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard('248', 'Questions'),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatCard('6', 'Approved'),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatCard('2', 'Active Exams'),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.withOpacity(0.2)),
                ),
                child: Column(
                  children: [
                    _buildMenuItem(Icons.description_outlined, 'My Question Bank', onTap: () {}),
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    _buildMenuItem(Icons.file_download_outlined, 'Export Questions', onTap: () {}),
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    _buildMenuItem(Icons.settings_outlined, 'Settings', onTap: () {
                      context.push('/settings');
                    }),
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    _buildMenuItem(Icons.logout, 'Sign Out', isDestructive: true, onTap: () {
                      context.read<AuthCubit>().logout();
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 100), // padding for nav bar
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Text(value, style: AppTextStyles.heading3.copyWith(color: AppColors.textPrimary)),
          const SizedBox(height: 4),
          Text(label, textAlign: TextAlign.center, style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildMenuItem(IconData icon, String title, {bool isDestructive = false, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, color: isDestructive ? Colors.red : const Color(0xFF6B65A3), size: 20),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: AppTextStyles.bodyMedium.copyWith(color: isDestructive ? Colors.red : AppColors.textPrimary, fontWeight: FontWeight.w600),
              ),
            ),
            Icon(Icons.chevron_right, color: Colors.grey.shade400, size: 20),
          ],
        ),
      ),
    );
  }
}
