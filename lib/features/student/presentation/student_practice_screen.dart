import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../course/presentation/course_cubit.dart';
import '../../course/presentation/course_state.dart';
import '../../../core/dependency_injection/injection.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../../core/utils/course_color.dart';

class StudentPracticeScreen extends StatefulWidget {
  const StudentPracticeScreen({super.key});

  @override
  State<StudentPracticeScreen> createState() => _StudentPracticeScreenState();
}

class _StudentPracticeScreenState extends State<StudentPracticeScreen> {
  @override
  void initState() {
    super.initState();
    final cubit = getIt<CourseCubit>();
    if (cubit.state.courses == null && !cubit.state.isLoading) {
      cubit.getAllCourses(pageSize: 50);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Practice', style: TextStyle(color: Color(0xFF2D2A4A), fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              const Text('Keep your momentum going', style: TextStyle(color: Colors.grey, fontSize: 14)),
              const SizedBox(height: 24),

              // Streak Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF8B80D8),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Current streak', style: TextStyle(color: Colors.white70, fontSize: 14)),
                        SizedBox(height: 8),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text('7', style: TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold)),
                            SizedBox(width: 4),
                            Text('days', style: TextStyle(color: Colors.white, fontSize: 16)),
                          ],
                        ),
                        SizedBox(height: 8),
                        Text('Best: 14 days', style: TextStyle(color: Colors.white70, fontSize: 12)),
                      ],
                    ),
                    Text('🔥', style: TextStyle(fontSize: 48)),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Actions
              Row(
                children: [
                  Expanded(
                    child: _buildActionCard(
                      icon: Icons.flash_on,
                      title: 'Quick Quiz',
                      subtitle: '5 questions',
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildActionCard(
                      icon: Icons.key_outlined,
                      title: 'Join Exam',
                      subtitle: 'Enter code',
                      onTap: () {
                        // TODO: Implement Join Exam
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              const Text('YOUR COURSES (RECENT SESSIONS)', style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
              const SizedBox(height: 16),
              BlocBuilder<CourseCubit, CourseState>(
                bloc: getIt<CourseCubit>(),
                buildWhen: (previous, current) => previous.isLoading != current.isLoading || previous.error != current.error || previous.courses != current.courses,
                builder: (context, state) {
                  if (state.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (state.error != null && state.courses == null) {
                    return const Center(child: Text('Failed to load courses'));
                  } else if (state.courses != null) {
                    final courses = state.courses!.items;
                    if (courses.isEmpty) {
                      return const EmptyStateView(
                        icon: Icons.history_rounded,
                        title: 'No Recent Sessions',
                        description: 'Join a course and start practicing to see your sessions here.',
                      );
                    }
                    return Column(
                      children: courses.map((course) {
                        final courseColor = CourseColorPalette.forCourseId(course.courseId);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12.0),
                          child: GestureDetector(
                            onTap: () => context.push('/course-detail/${course.courseId}'),
                            child: _buildRecentSessionItem(
                              title: course.courseName,
                              subtitle: 'Prof. ${course.profName} · ${course.semesters} Semesters',
                              score: '${course.lecNum} Lecs',
                              scoreColor: courseColor,
                              iconColor: courseColor,
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionCard({required IconData icon, required String title, required String subtitle, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Colors.grey[600]),
            const SizedBox(height: 16),
            Text(title, style: const TextStyle(color: Color(0xFF2D2A4A), fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentSessionItem({
    required String title,
    required String subtitle,
    required String score,
    required Color scoreColor,
    required Color iconColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.book_outlined, color: iconColor, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Color(0xFF2D2A4A), fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ),
          Text(score, style: TextStyle(color: scoreColor, fontSize: 14, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
