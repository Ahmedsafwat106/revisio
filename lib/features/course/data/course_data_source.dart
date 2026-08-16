import 'dart:io';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import '../../../core/network/api_response.dart';
import '../../../core/network/paginated_result.dart';
import '../domain/entities/course_entity.dart';
import '../domain/entities/lecture_entity.dart';
import '../domain/entities/past_exam_entity.dart';

@lazySingleton
class CourseDataSource {
  final Dio _dio;

  CourseDataSource(this._dio);

  Future<ApiResponse<String>> createCourse({
    required String courseName,
    required String instructorName,
    required int semesters,
  }) async {
    final response = await _dio.post('/api/course/', data: {
      "CourseName": courseName,
      "InstructorName": instructorName,
      "Semesters": semesters,
    });
    return ApiResponse.fromJson(response.data, (json) => json as String);
  }

  Future<ApiResponse<PaginatedResult<CourseEntity>>> getAllCourses(int pageNumber, int pageSize) async {
    final response = await _dio.get('/api/course', queryParameters: {
      'pageNum': pageNumber,
      'pageSize': pageSize,
    });
    return ApiResponse.fromJson(
      response.data,
      (json) => PaginatedResult.fromJson(json as Map<String, dynamic>, CourseEntity.fromJson),
    );
  }

  Future<ApiResponse<String>> uploadLecture(String courseId, File lectureFile) async {
    final formData = FormData.fromMap({
      'CourseId': courseId,
      'LectureFile': await MultipartFile.fromFile(lectureFile.path, filename: lectureFile.path.split('/').last),
    });
    final response = await _dio.post('/api/lecture', data: formData);
    return ApiResponse.fromJson(response.data, (json) => json as String);
  }

  Future<ApiResponse<PaginatedResult<LectureEntity>>> getAllLectures(String courseId, int pageNumber, int pageSize) async {
    final response = await _dio.get('/api/Lecture', queryParameters: {
      'CourseId': courseId,
      'pageNum': pageNumber,
      'pageSize': pageSize,
    });
    return ApiResponse.fromJson(
      response.data,
      (json) => PaginatedResult.fromJson(json as Map<String, dynamic>, LectureEntity.fromJson),
    );
  }

  Future<ApiResponse<String>> uploadPastExam(String courseId, File file, {bool useFallbackField = false, String? instName}) async {
    final formData = FormData.fromMap({
      'CourseId': courseId,
      if (!useFallbackField)
        'File': await MultipartFile.fromFile(file.path, filename: file.path.split('/').last)
      else ...{
        'pastFile': await MultipartFile.fromFile(file.path, filename: file.path.split('/').last),
        if (instName != null) 'instName': instName,
      }
    });
    final response = await _dio.post('/api/pastexam', data: formData);
    return ApiResponse.fromJson(response.data, (json) => json as String);
  }

  Future<ApiResponse<PaginatedResult<PastExamEntity>>> getAllPastExams(String courseId, int pageNumber, int pageSize) async {
    final response = await _dio.get('/api/pastexam', queryParameters: {
      'CourseId': courseId,
      'pageNum': pageNumber,
      'pageSize': pageSize,
    });
    return ApiResponse.fromJson(
      response.data,
      (json) => PaginatedResult.fromJson(json as Map<String, dynamic>, PastExamEntity.fromJson),
    );
  }
}
