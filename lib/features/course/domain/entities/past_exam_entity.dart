import 'package:equatable/equatable.dart';

class PastExamEntity extends Equatable {
  final String uploadUrl;
  final String examType;
  final String uploadDate;
  final String profName;

  const PastExamEntity({
    required this.uploadUrl,
    required this.examType,
    required this.uploadDate,
    required this.profName,
  });

  factory PastExamEntity.fromJson(Map<String, dynamic> json) {
    return PastExamEntity(
      uploadUrl: json['uploadUrl'] ?? '',
      examType: json['examType'] ?? '',
      uploadDate: json['uploadDate'] ?? '',
      profName: json['profName'] ?? '',
    );
  }

  @override
  List<Object?> get props => [uploadUrl, examType, uploadDate, profName];
}
