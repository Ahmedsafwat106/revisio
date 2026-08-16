import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/dependency_injection/injection.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../authentication/presentation/auth_cubit.dart';
import 'course_cubit.dart';
import 'course_state.dart';
import 'package:shimmer/shimmer.dart';

class CourseDetailScreen extends StatefulWidget {
  final String courseId;
  const CourseDetailScreen({super.key, required this.courseId});

  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  Future<void> _saveLastOpened() async {
    final cubit = getIt<CourseCubit>();
    final course = cubit.state.courses?.items.where((c) => c.courseId == widget.courseId).firstOrNull;
    if (course != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('last_opened_course_id', course.courseId);
      await prefs.setString('last_opened_course_name', course.courseName);
      await prefs.setInt('last_opened_at', DateTime.now().millisecondsSinceEpoch);
    }
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    
    // Fetch if not already present
    final cubit = getIt<CourseCubit>();
    if (!cubit.state.lecturesByCourse.containsKey(widget.courseId)) {
      cubit.getAllLectures(widget.courseId);
    }
    if (!cubit.state.examsByCourse.containsKey(widget.courseId)) {
      cubit.getAllPastExams(widget.courseId);
    }
    _saveLastOpened();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isInstructor = getIt<AuthCubit>().state is AuthAuthenticatedInstructor;
    final cubit = getIt<CourseCubit>();
    final course = cubit.state.courses?.items.where((c) => c.courseId == widget.courseId).firstOrNull;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(course?.courseName ?? 'Course Details'),
        actions: [
          if (isInstructor)
            IconButton(
              icon: const Icon(Icons.copy),
              tooltip: 'Copy Course ID',
              onPressed: () {
                Clipboard.setData(ClipboardData(text: widget.courseId));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Course ID copied to clipboard')),
                );
              },
            ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Lectures'),
            Tab(text: 'Past Exams'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildLecturesTab(),
          _buildExamsTab(),
        ],
      ),
    );
  }

  Widget _buildLecturesTab() {
    return BlocBuilder<CourseCubit, CourseState>(
      bloc: getIt<CourseCubit>(),
      buildWhen: (previous, current) => 
        previous.isLoading != current.isLoading || 
        previous.error != current.error || 
        previous.lecturesByCourse[widget.courseId] != current.lecturesByCourse[widget.courseId],
      builder: (context, state) {
        final lecturesResult = state.lecturesByCourse[widget.courseId];
        
        if (state.isLoading && lecturesResult == null) {
          return ListView.builder(
            itemCount: 4,
            itemBuilder: (context, index) => Shimmer.fromColors(
              baseColor: const Color(0xFFE0E0E0),
              highlightColor: const Color(0xFFF5F5F5),
              child: ListTile(
                leading: Container(width: 24, height: 24, color: Colors.white),
                title: Container(height: 16, width: double.infinity, color: Colors.white),
                subtitle: Container(height: 12, width: 100, color: Colors.white),
              ),
            ),
          );
        } else if (state.error != null && lecturesResult == null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(state.error!),
                ElevatedButton(
                  onPressed: () => getIt<CourseCubit>().getAllLectures(widget.courseId),
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        } else if (lecturesResult != null) {
          final lectures = lecturesResult.items;
          if (lectures.isEmpty) {
            final isInstructor = getIt<AuthCubit>().state is AuthAuthenticatedInstructor;
            return RefreshIndicator(
              color: const Color(0xFF6A60A9),
              backgroundColor: Colors.white,
              onRefresh: () => getIt<CourseCubit>().getAllLectures(widget.courseId),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Center(
                  child: EmptyStateView(
                    icon: Icons.menu_book_rounded,
                    title: 'No lectures uploaded yet',
                    description: 'There are no lecture materials available for this course.',
                    ctaText: isInstructor ? 'Upload Lecture' : null,
                    onCtaPressed: isInstructor ? () => context.push('/instructor-upload') : null,
                  ),
                ),
              ),
            );
          }
          return RefreshIndicator(
            color: const Color(0xFF6A60A9),
            backgroundColor: Colors.white,
            onRefresh: () => getIt<CourseCubit>().getAllLectures(widget.courseId),
            child: ListView.builder(
              itemCount: lectures.length,
              itemBuilder: (context, index) {
                final lecture = lectures[index];
                return ListTile(
                  leading: const Icon(Icons.picture_as_pdf, color: Color(0xFF6A60A9)),
                  title: Text(lecture.lecName),
                  subtitle: Text('Uploaded on ${lecture.uploadDate}'),
                  onTap: () {
                    context.push(
                      Uri(
                        path: '/pdf-viewer',
                        queryParameters: {
                          'fileUrl': lecture.uploadUrl,
                          'fileName': lecture.lecName,
                          'courseId': widget.courseId,
                          'isLecture': 'true',
                        },
                      ).toString(),
                    );
                  },
                );
              },
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildExamsTab() {
    return BlocBuilder<CourseCubit, CourseState>(
      bloc: getIt<CourseCubit>(),
      buildWhen: (previous, current) => 
        previous.isLoading != current.isLoading || 
        previous.error != current.error || 
        previous.examsByCourse[widget.courseId] != current.examsByCourse[widget.courseId],
      builder: (context, state) {
        final examsResult = state.examsByCourse[widget.courseId];
        
        if (state.isLoading && examsResult == null) {
          return ListView.builder(
            itemCount: 4,
            itemBuilder: (context, index) => Shimmer.fromColors(
              baseColor: const Color(0xFFE0E0E0),
              highlightColor: const Color(0xFFF5F5F5),
              child: ListTile(
                leading: Container(width: 24, height: 24, color: Colors.white),
                title: Container(height: 16, width: double.infinity, color: Colors.white),
                subtitle: Container(height: 12, width: 100, color: Colors.white),
              ),
            ),
          );
        } else if (state.error != null && examsResult == null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(state.error!),
                ElevatedButton(
                  onPressed: () => getIt<CourseCubit>().getAllPastExams(widget.courseId),
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        } else if (examsResult != null) {
          final exams = examsResult.items;
          if (exams.isEmpty) {
            final isInstructor = getIt<AuthCubit>().state is AuthAuthenticatedInstructor;
            return RefreshIndicator(
              color: const Color(0xFF6A60A9),
              backgroundColor: Colors.white,
              onRefresh: () => getIt<CourseCubit>().getAllPastExams(widget.courseId),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Center(
                  child: EmptyStateView(
                    icon: Icons.assignment_rounded,
                    title: 'No past exams uploaded yet',
                    description: 'There are no past exams available for this course.',
                    ctaText: isInstructor ? 'Upload Exam' : null,
                    onCtaPressed: isInstructor ? () => context.push('/instructor-upload') : null,
                  ),
                ),
              ),
            );
          }
          return RefreshIndicator(
            color: const Color(0xFF6A60A9),
            backgroundColor: Colors.white,
            onRefresh: () => getIt<CourseCubit>().getAllPastExams(widget.courseId),
            child: ListView.builder(
              itemCount: exams.length,
              itemBuilder: (context, index) {
                final exam = exams[index];
                return ListTile(
                  leading: const Icon(Icons.description, color: Color(0xFF8B80D8)),
                  title: Text(exam.examType),
                  subtitle: Text('Prof: ${exam.profName} | Date: ${exam.uploadDate}'),
                  onTap: () {
                    context.push(
                      Uri(
                        path: '/pdf-viewer',
                        queryParameters: {
                          'fileUrl': exam.uploadUrl,
                          'fileName': exam.examType,
                          'courseId': widget.courseId,
                          'isLecture': 'false',
                        },
                      ).toString(),
                    );
                  },
                );
              },
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}
