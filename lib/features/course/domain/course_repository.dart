import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import '../../../core/errors/failures.dart';
import '../../../core/network/paginated_result.dart';
import 'entities/course_entity.dart';
import 'entities/lecture_entity.dart';
import 'entities/past_exam_entity.dart';
import '../data/course_data_source.dart';

@lazySingleton
class CourseRepository {
  final CourseDataSource _dataSource;

  CourseRepository(this._dataSource);

  Future<Either<Failure, String>> createCourse({
    required String courseName,
    required String instructorName,
    required int semesters,
  }) async {
    try {
      final response = await _dataSource.createCourse(
        courseName: courseName,
        instructorName: instructorName,
        semesters: semesters,
      );
      if (response.success && response.data != null) {
        return Right(response.data!);
      }
      return Left(ServerFailure(response.message ?? 'Failed to create course'));
    } on DioException catch (e) {
      return Left(ServerFailure((e.response?.data is Map ? e.response?.data['message'] : null) ?? e.message ?? 'Server Error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<Either<Failure, PaginatedResult<CourseEntity>>> getAllCourses({int pageNumber = 1, int pageSize = 10}) async {
    try {
      final response = await _dataSource.getAllCourses(pageNumber, pageSize);
      if (response.success && response.data != null) {
        return Right(response.data!);
      }
      return Left(ServerFailure(response.message ?? 'Failed to fetch courses'));
    } on DioException catch (e) {
      return Left(ServerFailure((e.response?.data is Map ? e.response?.data['message'] : null) ?? e.message ?? 'Server Error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<Either<Failure, String>> uploadLecture(String courseId, File lectureFile) async {
    try {
      final response = await _dataSource.uploadLecture(courseId, lectureFile);
      if (response.success && response.data != null) {
        return Right(response.data!);
      }
      return Left(ServerFailure(response.message ?? 'Failed to upload lecture'));
    } on DioException catch (e) {
      return Left(ServerFailure((e.response?.data is Map ? e.response?.data['message'] : null) ?? e.message ?? 'Server Error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<Either<Failure, PaginatedResult<LectureEntity>>> getAllLectures(String courseId, {int pageNumber = 1, int pageSize = 10}) async {
    try {
      final response = await _dataSource.getAllLectures(courseId, pageNumber, pageSize);
      if (response.success && response.data != null) {
        return Right(response.data!);
      }
      return Left(ServerFailure(response.message ?? 'Failed to fetch lectures'));
    } on DioException catch (e) {
      return Left(ServerFailure((e.response?.data is Map ? e.response?.data['message'] : null) ?? e.message ?? 'Server Error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<Either<Failure, String>> uploadPastExam(String courseId, File file, {bool useFallbackField = false, String? instName}) async {
    try {
      final response = await _dataSource.uploadPastExam(courseId, file, useFallbackField: useFallbackField, instName: instName);
      if (response.success && response.data != null) {
        return Right(response.data!);
      }
      return Left(ServerFailure(response.message ?? 'Failed to upload past exam'));
    } on DioException catch (e) {
      return Left(ServerFailure((e.response?.data is Map ? e.response?.data['message'] : null) ?? e.message ?? 'Server Error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<Either<Failure, PaginatedResult<PastExamEntity>>> getAllPastExams(String courseId, {int pageNumber = 1, int pageSize = 10}) async {
    try {
      final response = await _dataSource.getAllPastExams(courseId, pageNumber, pageSize);
      if (response.success && response.data != null) {
        return Right(response.data!);
      }
      return Left(ServerFailure(response.message ?? 'Failed to fetch past exams'));
    } on DioException catch (e) {
      return Left(ServerFailure((e.response?.data is Map ? e.response?.data['message'] : null) ?? e.message ?? 'Server Error'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
