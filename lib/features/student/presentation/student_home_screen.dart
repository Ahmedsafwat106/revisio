import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../course/presentation/course_cubit.dart';
import '../../course/presentation/course_state.dart';
import '../../../core/dependency_injection/injection.dart';
import '../../../core/widgets/pressable_scale.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../../core/utils/course_color.dart';
import '../../course/domain/entities/course_entity.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';

class StudentHomeScreen extends StatefulWidget {
  const StudentHomeScreen({super.key});

  @override
  State<StudentHomeScreen> createState() => _StudentHomeScreenState();
}

class _StudentHomeScreenState extends State<StudentHomeScreen> {
  final TextEditingController _courseNameController = TextEditingController();
  final TextEditingController _instructorNameController = TextEditingController();
  final TextEditingController _semestersController = TextEditingController();
  
  String _searchQuery = '';
  int? _selectedSemester;
  String? _lastOpenedCourseId;
  String? _lastOpenedCourseName;
  Set<String> _favoriteCourseIds = {};
  bool _showFavoritesOnly = false;
  String _sortOption = 'Name (A-Z)';

  Future<void> _loadLocalPrefs() async {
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
    
    final favList = prefs.getStringList('favorite_course_ids');
    if (favList != null && mounted) {
      setState(() {
        _favoriteCourseIds = favList.toSet();
      });
    }
  }

  Future<void> _toggleFavorite(String courseId) async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      if (_favoriteCourseIds.contains(courseId)) {
        _favoriteCourseIds.remove(courseId);
      } else {
        _favoriteCourseIds.add(courseId);
      }
    });
    await prefs.setStringList('favorite_course_ids', _favoriteCourseIds.toList());
  }

  @override
  void initState() {
    super.initState();
    _loadLocalPrefs();
    // Fetch courses if not already loaded
    final cubit = getIt<CourseCubit>();
    if (cubit.state.courses == null && !cubit.state.isLoading) {
      cubit.getAllCourses(pageSize: 50);
    }
  }

  @override
  void dispose() {
    _courseNameController.dispose();
    _instructorNameController.dispose();
    _semestersController.dispose();
    super.dispose();
  }

  void _showAddCourseDialog(BuildContext context, CourseCubit cubit) {
    _courseNameController.clear();
    _instructorNameController.clear();
    _semestersController.clear();

    showDialog(
      context: context,
      builder: (dialogContext) => BlocProvider.value(
        value: cubit,
        child: BlocConsumer<CourseCubit, CourseState>(
          listenWhen: (previous, current) => 
              previous.actionSuccess != current.actionSuccess || 
              previous.actionError != current.actionError,
          listener: (context, state) {
            if (state.actionSuccess != null) {
              Navigator.pop(context);
              _showSuccessAnimation(context, 'Course added successfully');
              HapticFeedback.lightImpact();
              cubit.clearActionMessages();
            } else if (state.actionError != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.actionError!)),
              );
              cubit.clearActionMessages();
            }
          },
          builder: (context, state) {
            return AlertDialog(
              title: const Text('Add Course'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: _courseNameController,
                    decoration: const InputDecoration(hintText: 'Course Name'),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _instructorNameController,
                    decoration: const InputDecoration(hintText: 'Instructor Name'),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _semestersController,
                    decoration: const InputDecoration(hintText: 'Semesters'),
                    keyboardType: TextInputType.number,
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                PressableScale(
                  child: ElevatedButton(
                    onPressed: state.isActionLoading
                        ? null
                        : () {
                            final name = _courseNameController.text.trim();
                            final instructor = _instructorNameController.text.trim();
                            final semesters = int.tryParse(_semestersController.text.trim()) ?? 1;

                            if (name.isNotEmpty && instructor.isNotEmpty) {
                              cubit.createCourse(
                                courseName: name,
                                instructorName: instructor,
                                semesters: semesters,
                              );
                            }
                          },
                    child: state.isActionLoading
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Text('Add'),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('GOOD MORNING', style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                      SizedBox(height: 4),
                      Text('My Materials', style: TextStyle(color: Color(0xFF2D2A4A), fontSize: 28, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.notifications_none, color: Color(0xFF2D2A4A)),
                    onPressed: () {},
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4)),
                  ],
                ),
                child: TextField(
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value.toLowerCase();
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Search courses or professors...',
                    hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
                    prefixIcon: const Icon(Icons.search, color: Colors.grey),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: BlocBuilder<CourseCubit, CourseState>(
                  bloc: getIt<CourseCubit>(),
                  buildWhen: (previous, current) => previous.isLoading != current.isLoading || previous.error != current.error || previous.courses != current.courses,
                  builder: (context, state) {
                    if (state.isLoading) {
                      return ListView.builder(
                        itemCount: 3,
                        itemBuilder: (context, index) => Shimmer.fromColors(
                          baseColor: const Color(0xFFE0E0E0),
                          highlightColor: const Color(0xFFF5F5F5),
                          child: Container(
                            height: 140,
                            margin: const EdgeInsets.only(bottom: 16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                      );
                    } else if (state.error != null && state.courses == null) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(state.error!),
                            ElevatedButton(
                              onPressed: () => getIt<CourseCubit>().getAllCourses(pageSize: 50),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      );
                    } else if (state.courses != null) {
                      final courses = state.courses!.items;
                      
                      final distinctSemesters = courses.map((c) => c.semesters).toSet().toList()..sort();
                      
                      final sortedCourses = List<CourseEntity>.from(courses);
                      if (_sortOption == 'Name (A-Z)') {
                        sortedCourses.sort((a, b) => a.courseName.compareTo(b.courseName));
                      } else {
                        sortedCourses.sort((a, b) => a.semesters.compareTo(b.semesters));
                      }

                      final filteredCourses = sortedCourses.where((c) {
                        final matchesSearch = _searchQuery.isEmpty ||
                            c.courseName.toLowerCase().contains(_searchQuery) ||
                            c.profName.toLowerCase().contains(_searchQuery);
                        final matchesSemester = _selectedSemester == null || c.semesters == _selectedSemester;
                        final matchesFavorite = !_showFavoritesOnly || _favoriteCourseIds.contains(c.courseId);
                        return matchesSearch && matchesSemester && matchesFavorite;
                      }).toList();

                      if (courses.isEmpty) {
                        return Center(
                          child: EmptyStateView(
                            icon: Icons.school_outlined,
                            title: 'No Courses Yet',
                            description: 'Ask your instructor for a course code to get started.',
                            ctaText: 'Add Course',
                            onCtaPressed: () => _showAddCourseDialog(context, getIt<CourseCubit>()),
                          ),
                        );
                      }

                      Widget? shortcutCard;
                      if (_lastOpenedCourseId != null) {
                        final exists = courses.any((c) => c.courseId == _lastOpenedCourseId);
                        if (exists) {
                          shortcutCard = GestureDetector(
                            onTap: () => context.push('/course-detail/$_lastOpenedCourseId'),
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 16),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE8E5F6),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: const Color(0xFF6A60A9).withOpacity(0.2)),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.play_circle_fill, color: Color(0xFF6A60A9)),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text('Continue where you left off', style: TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold)),
                                        Text(_lastOpenedCourseName!, style: const TextStyle(color: Color(0xFF2D2A4A), fontSize: 14, fontWeight: FontWeight.bold)),
                                      ],
                                    ),
                                  ),
                                  const Icon(Icons.arrow_forward_ios, size: 14, color: Color(0xFF6A60A9)),
                                ],
                              ),
                            ),
                          );
                        }
                      }

                      return Column(
                        children: [
                          if (shortcutCard != null) shortcutCard,
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('SORT BY', style: TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                              DropdownButton<String>(
                                value: _sortOption,
                                underline: const SizedBox.shrink(),
                                icon: const Icon(Icons.keyboard_arrow_down, color: Color(0xFF6A60A9)),
                                style: const TextStyle(color: Color(0xFF6A60A9), fontWeight: FontWeight.bold, fontSize: 12),
                                onChanged: (val) {
                                  if (val != null) setState(() => _sortOption = val);
                                },
                                items: const [
                                  DropdownMenuItem(value: 'Name (A-Z)', child: Text('Name (A-Z)')),
                                  DropdownMenuItem(value: 'Semester', child: Text('Semester')),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          if (distinctSemesters.isNotEmpty)
                            SizedBox(
                              height: 40,
                              child: ListView(
                                scrollDirection: Axis.horizontal,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(right: 8.0),
                                    child: ChoiceChip(
                                      label: const Text('Favorites (Local)'),
                                      selected: _showFavoritesOnly,
                                      onSelected: (selected) {
                                        setState(() => _showFavoritesOnly = selected);
                                      },
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(right: 8.0),
                                    child: ChoiceChip(
                                      label: const Text('All'),
                                      selected: _selectedSemester == null,
                                      onSelected: (selected) {
                                        setState(() => _selectedSemester = null);
                                      },
                                    ),
                                  ),
                                  ...distinctSemesters.map((sem) => Padding(
                                        padding: const EdgeInsets.only(right: 8.0),
                                        child: ChoiceChip(
                                          label: Text('$sem Semesters'),
                                          selected: _selectedSemester == sem,
                                          onSelected: (selected) {
                                            setState(() => _selectedSemester = selected ? sem : null);
                                          },
                                        ),
                                      )),
                                ],
                              ),
                            ),
                          if (distinctSemesters.isNotEmpty) const SizedBox(height: 16),
                          Expanded(
                            child: filteredCourses.isEmpty
                                ? const Center(
                                    child: EmptyStateView(
                                      icon: Icons.search_off_rounded,
                                      title: 'No results found',
                                      description: 'Try adjusting your search or filters.',
                                    ),
                                  )
                                : RefreshIndicator(
                                    color: const Color(0xFF6A60A9),
                                    backgroundColor: Colors.white,
                                    onRefresh: () => getIt<CourseCubit>().getAllCourses(pageSize: 50),
                                    child: ListView.builder(
                                      itemCount: filteredCourses.length + 1,
                                      itemBuilder: (context, index) {
                                        if (index == filteredCourses.length) {
                                          return Padding(
                                            padding: const EdgeInsets.symmetric(vertical: 24.0),
                                            child: InkWell(
                                              onTap: () {
                                                _showAddCourseDialog(context, getIt<CourseCubit>());
                                              },
                                              child: Container(
                                                padding: const EdgeInsets.symmetric(vertical: 16),
                                                decoration: BoxDecoration(
                                                  borderRadius: BorderRadius.circular(16),
                                                  border: Border.all(color: const Color(0xFF6A60A9), width: 1.5, style: BorderStyle.solid),
                                                ),
                                                child: const Center(
                                                  child: Text('+ Add Course', style: TextStyle(color: Color(0xFF6A60A9), fontWeight: FontWeight.bold, fontSize: 16)),
                                                ),
                                              ),
                                            ),
                                          );
                                        }
                                        final course = filteredCourses[index];
                                        final courseColor = CourseColorPalette.forCourseId(course.courseId);
                                        return GestureDetector(
                                          onTap: () => context.push('/course-detail/${course.courseId}'),
                                          child: Container(
                                            margin: const EdgeInsets.only(bottom: 16),
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius: BorderRadius.circular(16),
                                              boxShadow: [
                                                BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4)),
                                              ],
                                            ),
                                            child: ClipRRect(
                                              borderRadius: BorderRadius.circular(16),
                                              child: Container(
                                                padding: const EdgeInsets.all(20),
                                                decoration: BoxDecoration(
                                                  border: Border(left: BorderSide(color: courseColor, width: 6)),
                                                ),
                                                child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Row(
                                                      children: [
                                                        Container(
                                                          padding: const EdgeInsets.all(6),
                                                          decoration: BoxDecoration(
                                                            color: courseColor.withOpacity(0.1),
                                                            borderRadius: BorderRadius.circular(8),
                                                          ),
                                                          child: Icon(Icons.school, color: courseColor, size: 14),
                                                        ),
                                                        const SizedBox(width: 8),
                                                        Text('PROF. ${course.profName.toUpperCase()}', style: const TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                                                        const Spacer(),
                                                        GestureDetector(
                                                          onTap: () => _toggleFavorite(course.courseId),
                                                          child: Icon(
                                                            _favoriteCourseIds.contains(course.courseId) ? Icons.star : Icons.star_border,
                                                            color: _favoriteCourseIds.contains(course.courseId) ? Colors.amber : Colors.grey.shade400,
                                                            size: 20,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    const SizedBox(height: 12),
                                                    Text(course.courseName, style: const TextStyle(color: Color(0xFF2D2A4A), fontSize: 18, fontWeight: FontWeight.bold)),
                                                    const SizedBox(height: 16),
                                                    LinearProgressIndicator(
                                                      value: 0.78, // Mocked progress
                                                      backgroundColor: Colors.grey[200],
                                                      valueColor: AlwaysStoppedAnimation<Color>(courseColor),
                                                    ),
                                                    const SizedBox(height: 8),
                                                    Text('${course.lecNum} lectures · ${course.examNum} exams', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                          ),
                        ],
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ),
            ],
          ),
        ),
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
