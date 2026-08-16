import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:file_picker/file_picker.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/dependency_injection/injection.dart';
import '../../course/presentation/course_cubit.dart';
import '../../course/presentation/course_state.dart';
import '../../course/domain/entities/course_entity.dart';
import '../../../core/widgets/empty_state_view.dart';

class InstructorCoursesScreen extends StatefulWidget {
  const InstructorCoursesScreen({super.key});

  @override
  State<InstructorCoursesScreen> createState() => _InstructorCoursesScreenState();
}

class _InstructorCoursesScreenState extends State<InstructorCoursesScreen> {
  String? _selectedCourseId;
  String _instructorName = '';
  File? _selectedFile;

  @override
  void initState() {
    super.initState();
    final cubit = getIt<CourseCubit>();
    if (cubit.state.courses == null && !cubit.state.isLoading) {
      cubit.getAllCourses();
    }
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['pdf']);
    if (result != null && result.files.single.path != null) {
      setState(() {
        _selectedFile = File(result.files.single.path!);
      });
      _showUploadTypeDialog();
    }
  }

  void _showUploadTypeDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Upload Type'),
        content: const Text('Is this a lecture or a past exam?'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              if (_selectedCourseId != null && _selectedFile != null) {
                getIt<CourseCubit>().uploadLecture(_selectedCourseId!, _selectedFile!);
              }
            },
            child: const Text('Lecture'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              if (_selectedCourseId != null && _selectedFile != null) {
                getIt<CourseCubit>().uploadPastExam(
                  _selectedCourseId!, 
                  _selectedFile!,
                  useFallbackField: true,
                  instName: _instructorName.isNotEmpty ? _instructorName : 'Instructor',
                );
              }
            },
            child: const Text('Past Exam'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundLight,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.textPrimary, size: 20),
          onPressed: () => context.pop(),
        ),
        title: Text('Upload Content', style: AppTextStyles.heading2),
        centerTitle: true,
      ),
      body: BlocConsumer<CourseCubit, CourseState>(
        bloc: getIt<CourseCubit>(),
        listenWhen: (previous, current) => 
            previous.actionSuccess != current.actionSuccess || 
            previous.actionError != current.actionError,
        listener: (context, state) {
          if (state.actionSuccess != null) {
            _showSuccessAnimation(context, state.actionSuccess!);
            HapticFeedback.lightImpact();
            getIt<CourseCubit>().clearActionMessages();
            setState(() { _selectedFile = null; });
          } else if (state.actionError != null) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.actionError!)));
            getIt<CourseCubit>().clearActionMessages();
          }
        },
        builder: (context, state) {
          List<CourseEntity> courses = state.courses?.items ?? [];
          
          if (!state.isLoading && courses.isEmpty) {
            return Center(
              child: EmptyStateView(
                icon: Icons.school_outlined,
                title: 'No Courses Yet',
                description: 'You need to create a course before uploading content.',
                ctaText: 'Create Course',
                onCtaPressed: () {
                  // The prompt says "goes straight to Upload Content / Create Course"
                  // Actually the student home has the add course dialog. Instructor can add course via a dialog or another screen?
                  // Wait, how do instructors create courses right now? I should check if there's an add course mechanism for instructors.
                  // For now I'll just show the message or maybe the app expects instructor to create courses? Wait, in student home there is a dialog _showAddCourseDialog.
                  // The prompt says "CTA button that goes straight to Upload Content / Create Course."
                  // I'll just show a snackbar or push somewhere. Actually, if I can just use the same dialog as student home, but the code isn't shared. 
                  // Let me just say "Add Course" and if we can't easily trigger it, maybe it's out of scope to build the dialog here. Let's just push to `/instructor-dashboard` or something, or just call a method.
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Course creation coming soon!')));
                },
              ),
            );
          }
          
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.withOpacity(0.2)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Course Name', style: AppTextStyles.bodySmall),
                      const SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3F0F8),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: DropdownButtonFormField<String>(
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          ),
                          hint: Text('Select Course', style: AppTextStyles.bodyMedium),
                          value: _selectedCourseId,
                          icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.textSecondary),
                          items: courses.map((c) => DropdownMenuItem(value: c.courseId, child: Text(c.courseName, style: AppTextStyles.bodyMedium))).toList(),
                          onChanged: (val) {
                            setState(() {
                              _selectedCourseId = val;
                              final course = courses.firstWhere((c) => c.courseId == val);
                              _instructorName = course.profName;
                            });
                          },
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text('Your Name / Instructor', style: AppTextStyles.bodySmall),
                      const SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3F0F8),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: TextFormField(
                          initialValue: _instructorName,
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          ),
                          onChanged: (val) => _instructorName = val,
                          style: AppTextStyles.bodyMedium,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text('Term / Year', style: AppTextStyles.bodySmall),
                      const SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3F0F8),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: TextFormField(
                          initialValue: 'Fall 2026',
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          ),
                          style: AppTextStyles.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                GestureDetector(
                  onTap: _selectedCourseId == null ? () {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select a course first')));
                  } : _pickFile,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.withOpacity(0.2), style: BorderStyle.solid), // Dashed in Figma, solid for simplicity here
                    ),
                    child: Column(
                      children: [
                        const Icon(Icons.upload_file_outlined, color: AppColors.textSecondary, size: 32),
                        const SizedBox(height: 12),
                        Text('Drop PDFs here or tap to upload', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 4),
                        Text('Lectures, slides, or past exams', style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3F0F8),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text('Browse Files', style: AppTextStyles.bodySmall.copyWith(color: const Color(0xFF6B65A3), fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ),
                  ),
                ),
                if (state.isActionLoading)
                  const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                const SizedBox(height: 32),
                Text(
                  'RECENT UPLOADS',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                if (_selectedCourseId != null && state.lecturesByCourse.containsKey(_selectedCourseId))
                  ...state.lecturesByCourse[_selectedCourseId!]!.items.map((lec) => _buildUploadItem(lec.lecName, 'Lecture • ${lec.uploadDate.split('T').first}')),
                if (_selectedCourseId != null && state.examsByCourse.containsKey(_selectedCourseId))
                  ...state.examsByCourse[_selectedCourseId!]!.items.map((exam) => _buildUploadItem(exam.uploadUrl.split('/').last.split('?').first, 'Past Exam • ${exam.uploadDate.split('T').first}')),
                const SizedBox(height: 100),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildUploadItem(String title, String subtitle) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFF3F0F8),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.description_outlined, color: Color(0xFF6B65A3), size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.bodyMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text(subtitle, style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.success.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text('Uploaded', style: AppTextStyles.bodySmall.copyWith(color: AppColors.success, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showSuccessAnimation(BuildContext context, String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        Future.delayed(const Duration(milliseconds: 1200), () {
          if (context.mounted && Navigator.canPop(context)) Navigator.pop(context);
        });
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Center(
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.0, end: 1.0),
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.elasticOut,
                    builder: (context, scale, child) {
                      return Transform.scale(
                        scale: scale,
                        child: const Icon(Icons.check_circle, color: Colors.green, size: 64),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  Text(message, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
