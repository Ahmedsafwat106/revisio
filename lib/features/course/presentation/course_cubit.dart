import 'dart:io';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../domain/course_repository.dart';
import '../domain/entities/lecture_entity.dart';
import '../domain/entities/past_exam_entity.dart';
import '../domain/entities/course_entity.dart';
import '../../../core/network/paginated_result.dart';
import 'course_state.dart';

@lazySingleton
class CourseCubit extends Cubit<CourseState> {
  final CourseRepository _repository;

  CourseCubit(this._repository) : super(const CourseState());

  Future<void> getAllCourses({int pageNumber = 1, int pageSize = 50}) async {
    if (pageNumber == 1) {
      try {
        final prefs = await SharedPreferences.getInstance();
        final cachedStr = prefs.getString('cached_courses');
        if (cachedStr != null) {
          final List<dynamic> jsonList = jsonDecode(cachedStr);
          final courses = jsonList.map((e) => CourseEntity.fromJson(e)).toList();
          final cachedResult = PaginatedResult<CourseEntity>(
            items: courses,
            pageNumber: 1,
            totalPage: 1,
            totalCount: courses.length,
          );
          emit(state.copyWith(isLoading: true, courses: cachedResult));
        } else {
          emit(state.copyWithLoading());
        }
      } catch (e) {
        emit(state.copyWithLoading());
      }
    } else {
      emit(state.copyWithLoading());
    }

    final result = await _repository.getAllCourses(pageNumber: pageNumber, pageSize: pageSize);
    result.fold(
      (failure) {
        if (state.courses == null) {
          emit(state.copyWith(isLoading: false, error: failure.message));
        } else {
          emit(state.copyWith(isLoading: false));
        }
      },
      (courses) {
        if (pageNumber == 1) {
          SharedPreferences.getInstance().then((prefs) {
            final jsonList = courses.items.map((e) => e.toJson()).toList();
            prefs.setString('cached_courses', jsonEncode(jsonList));
          });
        }
        emit(state.copyWith(isLoading: false, courses: courses));
      },
    );
  }

  Future<void> getAllLectures(String courseId, {int pageNumber = 1, int pageSize = 50}) async {
    emit(state.copyWithLoading());
    final result = await _repository.getAllLectures(courseId, pageNumber: pageNumber, pageSize: pageSize);
    result.fold(
      (failure) => emit(state.copyWith(isLoading: false, error: failure.message)),
      (lectures) {
        final Map<String, PaginatedResult<LectureEntity>> updatedLectures = Map.from(state.lecturesByCourse);
        updatedLectures[courseId] = lectures;
        emit(state.copyWith(isLoading: false, lecturesByCourse: updatedLectures));
      },
    );
  }

  Future<void> getAllPastExams(String courseId, {int pageNumber = 1, int pageSize = 50}) async {
    emit(state.copyWithLoading());
    final result = await _repository.getAllPastExams(courseId, pageNumber: pageNumber, pageSize: pageSize);
    result.fold(
      (failure) => emit(state.copyWith(isLoading: false, error: failure.message)),
      (exams) {
        final Map<String, PaginatedResult<PastExamEntity>> updatedExams = Map.from(state.examsByCourse);
        updatedExams[courseId] = exams;
        emit(state.copyWith(isLoading: false, examsByCourse: updatedExams));
      },
    );
  }

  Future<void> createCourse({
    required String courseName,
    required String instructorName,
    required int semesters,
  }) async {
    emit(state.copyWith(isActionLoading: true, clearActionMessages: true));
    final result = await _repository.createCourse(
      courseName: courseName,
      instructorName: instructorName,
      semesters: semesters,
    );
    result.fold(
      (failure) => emit(state.copyWith(isActionLoading: false, actionError: failure.message)),
      (courseId) {
        emit(state.copyWith(isActionLoading: false, actionSuccess: 'Course created successfully'));
        getAllCourses(); // Refresh list automatically
      },
    );
  }

  Future<void> uploadLecture(String courseId, File lectureFile) async {
    emit(state.copyWith(isActionLoading: true, clearActionMessages: true));
    final result = await _repository.uploadLecture(courseId, lectureFile);
    result.fold(
      (failure) => emit(state.copyWith(isActionLoading: false, actionError: failure.message)),
      (id) {
        emit(state.copyWith(isActionLoading: false, actionSuccess: 'Lecture uploaded successfully'));
        getAllLectures(courseId); // Refresh lectures automatically
      },
    );
  }

  Future<void> uploadPastExam(String courseId, File file, {bool useFallbackField = false, String? instName}) async {
    emit(state.copyWith(isActionLoading: true, clearActionMessages: true));
    final result = await _repository.uploadPastExam(courseId, file, useFallbackField: useFallbackField, instName: instName);
    result.fold(
      (failure) => emit(state.copyWith(isActionLoading: false, actionError: failure.message)),
      (id) {
        emit(state.copyWith(isActionLoading: false, actionSuccess: 'Past exam uploaded successfully'));
        getAllPastExams(courseId); // Refresh exams automatically
      },
    );
  }

  void clearActionMessages() {
    emit(state.copyWith(clearActionMessages: true));
  }
}
