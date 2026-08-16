import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/dependency_injection/injection.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../course/presentation/course_cubit.dart';
import '../../course/presentation/course_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

class InstructorDashboardScreen extends StatefulWidget {
  const InstructorDashboardScreen({super.key});

  @override
  State<InstructorDashboardScreen> createState() => _InstructorDashboardScreenState();
}

class _InstructorDashboardScreenState extends State<InstructorDashboardScreen> {
  String? _lastOpenedCourseId;
  String? _lastOpenedCourseName;

  Future<void> _loadLastOpened() async {
    final prefs = await SharedPreferences.getInstance();
    final courseId = prefs.getString('last_opened_course_id');
    final courseName = prefs.getString('last_opened_course_name');
    final lastOpenedAt = prefs.getInt('last_opened_at');
    
    if (courseId != null && courseName != null && lastOpenedAt != null) {
      final now = DateTime.now().millisecondsSinceEpoch;
      final diff = now - lastOpenedAt;
      if (diff < 7 * 24 * 60 * 60 * 1000) {
        if (mounted) {
          setState(() {
            _lastOpenedCourseId = courseId;
            _lastOpenedCourseName = courseName;
          });
        }
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _loadLastOpened();
    final cubit = getIt<CourseCubit>();
    if (cubit.state.courses == null && !cubit.state.isLoading) {
      cubit.getAllCourses(pageSize: 50);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: BlocBuilder<CourseCubit, CourseState>(
        bloc: getIt<CourseCubit>(),
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          final courses = state.courses?.items ?? [];
          if (courses.isEmpty) {
            return Center(
              child: EmptyStateView(
                icon: Icons.dashboard_outlined,
                title: 'Welcome to your Dashboard',
                description: 'You haven\'t created any courses yet. Get started by creating your first course.',
                ctaText: 'Create Course',
                onCtaPressed: () => context.go('/instructor-courses'), // Directing to courses screen where they can manage uploads/courses
              ),
            );
          }
          
          return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'INSTRUCTOR',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Dashboard',
                style: AppTextStyles.heading1.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 24),
              if (_lastOpenedCourseId != null && state.courses != null)
                Builder(
                  builder: (context) {
                    final exists = state.courses!.items.any((c) => c.courseId == _lastOpenedCourseId);
                    if (exists) {
                      return GestureDetector(
                        onTap: () => context.push('/course-detail/$_lastOpenedCourseId'),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 24),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8E5F6),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFF6B65A3).withOpacity(0.2)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.play_circle_fill, color: Color(0xFF6B65A3)),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Continue where you left off', style: TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold)),
                                    Text(_lastOpenedCourseName!, style: const TextStyle(color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.bold)),
                                  ],
                                ),
                              ),
                              const Icon(Icons.arrow_forward_ios, size: 14, color: Color(0xFF6B65A3)),
                            ],
                          ),
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      icon: Icons.description_outlined,
                      iconColor: AppColors.textSecondary,
                      value: '248',
                      label: 'Questions\nGenerated',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatCard(
                      icon: Icons.assignment_outlined,
                      iconColor: const Color(0xFFD4B483),
                      value: '12',
                      label: 'Pending\nReview',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatCard(
                      icon: Icons.tag,
                      iconColor: AppColors.success,
                      value: '2',
                      label: 'Active\nExams',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              Text(
                'QUICK ACTIONS',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              _buildActionButton(
                label: 'Generate Draft Questions',
                isPrimary: true,
                onTap: () {},
              ),
              const SizedBox(height: 12),
              _buildActionButton(
                label: 'Review Pending Questions',
                isPrimary: false,
                onTap: () {},
              ),
              const SizedBox(height: 12),
              _buildActionButton(
                label: 'Create New Exam',
                isPrimary: false,
                onTap: () {},
              ),
              const SizedBox(height: 32),
              Text(
                'RECENT ACTIVITY',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.withOpacity(0.2)),
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildActivityItem('Generated 15 draft questions', 'Organic Chem I • L03 • 2h ago'),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8.0),
                      child: Divider(),
                    ),
                    _buildActivityItem('Approved 8 questions', 'Organic Chem I • Question Bank • Yesterday'),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8.0),
                      child: Divider(),
                    ),
                    _buildActivityItem('Exam CHEM-2847 closed', '5 students • Avg 74.6% • 3 days ago'),
                  ],
                ),
              ),
              const SizedBox(height: 100), // padding for bottom nav
            ],
          ),
        ),
          );
        },
      ),
    );
  }

  Widget _buildStatCard({required IconData icon, required Color iconColor, required String value, required String label}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Icon(icon, color: iconColor, size: 20),
          const SizedBox(height: 8),
          Text(
            value,
            style: AppTextStyles.heading2.copyWith(fontSize: 20),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondary,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({required String label, required bool isPrimary, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isPrimary ? const Color(0xFF6B65A3) : const Color(0xFFEFEDF5),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: AppTextStyles.button.copyWith(
            color: isPrimary ? Colors.white : const Color(0xFF6B65A3),
          ),
        ),
      ),
    );
  }

  Widget _buildActivityItem(String title, String subtitle) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 6, right: 12),
          width: 6,
          height: 6,
          decoration: const BoxDecoration(
            color: Color(0xFF6B65A3),
            shape: BoxShape.circle,
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textPrimary)),
              const SizedBox(height: 4),
              Text(subtitle, style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
            ],
          ),
        ),
      ],
    );
  }
}
