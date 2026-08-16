import 'package:equatable/equatable.dart';
import '../domain/entities/course_entity.dart';
import '../domain/entities/lecture_entity.dart';
import '../domain/entities/past_exam_entity.dart';
import '../../../core/network/paginated_result.dart';

class CourseState extends Equatable {
  final bool isLoading;
  final String? error;
  final PaginatedResult<CourseEntity>? courses;

  final Map<String, PaginatedResult<LectureEntity>> lecturesByCourse;
  final Map<String, PaginatedResult<PastExamEntity>> examsByCourse;

  final bool isActionLoading;
  final String? actionSuccess;
  final String? actionError;

  const CourseState({
    this.isLoading = false,
    this.error,
    this.courses,
    this.lecturesByCourse = const {},
    this.examsByCourse = const {},
    this.isActionLoading = false,
    this.actionSuccess,
    this.actionError,
  });

  CourseState copyWith({
    bool? isLoading,
    String? error,
    PaginatedResult<CourseEntity>? courses,
    Map<String, PaginatedResult<LectureEntity>>? lecturesByCourse,
    Map<String, PaginatedResult<PastExamEntity>>? examsByCourse,
    bool? isActionLoading,
    String? actionSuccess,
    String? actionError,
    bool clearActionMessages = false,
  }) {
    return CourseState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      courses: courses ?? this.courses,
      lecturesByCourse: lecturesByCourse ?? this.lecturesByCourse,
      examsByCourse: examsByCourse ?? this.examsByCourse,
      isActionLoading: isActionLoading ?? this.isActionLoading,
      actionSuccess: clearActionMessages ? null : (actionSuccess ?? this.actionSuccess),
      actionError: clearActionMessages ? null : (actionError ?? this.actionError),
    );
  }

  CourseState copyWithLoading() {
    return CourseState(
      isLoading: true,
      error: null,
      courses: courses,
      lecturesByCourse: lecturesByCourse,
      examsByCourse: examsByCourse,
      isActionLoading: isActionLoading,
      actionSuccess: actionSuccess,
      actionError: actionError,
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        error,
        courses,
        lecturesByCourse,
        examsByCourse,
        isActionLoading,
        actionSuccess,
        actionError,
      ];
}
