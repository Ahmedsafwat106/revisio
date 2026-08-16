import 'package:equatable/equatable.dart';

class LectureEntity extends Equatable {
  final String uploadUrl;
  final String lecName;
  final String uploadDate;

  const LectureEntity({
    required this.uploadUrl,
    required this.lecName,
    required this.uploadDate,
  });

  factory LectureEntity.fromJson(Map<String, dynamic> json) {
    return LectureEntity(
      uploadUrl: json['uploadUrl'] ?? '',
      lecName: json['lecName'] ?? '',
      uploadDate: json['uploadDate'] ?? '',
    );
  }

  @override
  List<Object?> get props => [uploadUrl, lecName, uploadDate];
}
