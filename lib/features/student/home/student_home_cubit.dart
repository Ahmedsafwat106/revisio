import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../course/domain/course_repository.dart';
import 'student_home_state.dart';

@injectable
class StudentHomeCubit extends Cubit<StudentHomeState> {
  final CourseRepository _repository;

  StudentHomeCubit(this._repository) : super(StudentHomeInitial());

  Future<void> fetchCourses({int pageNumber = 1, int pageSize = 50}) async {
    emit(StudentHomeLoading());
    final result = await _repository.getAllCourses(
      pageNumber: pageNumber,
      pageSize: pageSize,
    );
    result.fold(
      (failure) => emit(StudentHomeError(failure.message)),
      (courses) => emit(StudentHomeLoaded(courses)),
    );
  }

  Future<void> addCourse({
    required String courseName,
    required String instructorName,
    required int semesters,
  }) async {
    emit(StudentAddCourseLoading());
    final result = await _repository.createCourse(
      courseName: courseName,
      instructorName: instructorName,
      semesters: semesters,
    );
    result.fold(
      (failure) {
        emit(StudentAddCourseError(failure.message));
        fetchCourses(); // Re-fetch to show list again
      },
      (message) {
        emit(StudentAddCourseSuccess(message));
        fetchCourses(); // Re-fetch to show updated list
      },
    );
  }
}
