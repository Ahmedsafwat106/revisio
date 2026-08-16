import 'package:equatable/equatable.dart';
import '../../course/domain/entities/course_entity.dart';
import '../../../core/network/paginated_result.dart';

abstract class StudentHomeState extends Equatable {
  const StudentHomeState();

  @override
  List<Object?> get props => [];
}

class StudentHomeInitial extends StudentHomeState {}

class StudentHomeLoading extends StudentHomeState {}

class StudentHomeLoaded extends StudentHomeState {
  final PaginatedResult<CourseEntity> courses;

  const StudentHomeLoaded(this.courses);

  @override
  List<Object?> get props => [courses];
}

class StudentHomeError extends StudentHomeState {
  final String message;

  const StudentHomeError(this.message);

  @override
  List<Object?> get props => [message];
}

class StudentAddCourseLoading extends StudentHomeState {}

class StudentAddCourseSuccess extends StudentHomeState {
  final String message;

  const StudentAddCourseSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class StudentAddCourseError extends StudentHomeState {
  final String message;

  const StudentAddCourseError(this.message);

  @override
  List<Object?> get props => [message];
}
