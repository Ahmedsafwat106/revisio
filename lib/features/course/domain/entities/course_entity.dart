import 'package:equatable/equatable.dart';

class CourseEntity extends Equatable {
  final String courseId;
  final String courseName;
  final String profName;
  final int semesters;
  final int lecNum;
  final int examNum;

  const CourseEntity({
    required this.courseId,
    required this.courseName,
    required this.profName,
    required this.semesters,
    this.lecNum = 0,
    this.examNum = 0,
  });

  factory CourseEntity.fromJson(Map<String, dynamic> json) {
    return CourseEntity(
      courseId: json['courseId'] ?? '',
      courseName: json['courseName'] ?? '',
      profName: json['profName'] ?? '',
      semesters: json['semesters'] ?? 0,
      lecNum: json['lecNum'] ?? 0,
      examNum: json['examNum'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'courseId': courseId,
      'courseName': courseName,
      'profName': profName,
      'semesters': semesters,
      'lecNum': lecNum,
      'examNum': examNum,
    };
  }

  @override
  List<Object> get props => [courseId, courseName, profName, semesters, lecNum, examNum];
}
