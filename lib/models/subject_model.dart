import 'class_model.dart';

class SubjectModel {
  final int id;
  final int classId;
  final String subjectCode;
  final String subjectName;
  final int orderCode;
  final String status;
  final ClassModel? classData;

  SubjectModel({
    required this.id,
    required this.classId,
    required this.subjectCode,
    required this.subjectName,
    required this.orderCode,
    required this.status,
    this.classData,
  });

  factory SubjectModel.fromJson(Map<String, dynamic> json) {
    return SubjectModel(
      id: json['id'] as int,
      classId: json['class_id'] ?? 0,
      subjectCode: json['subject_code'] ?? '',
      subjectName: json['subject_name'] ?? '',
      orderCode: json['order_code'] ?? 0,
      status: json['status'].toString(),
      classData: json['class'] != null
          ? ClassModel.fromJson(Map<String, dynamic>.from(json['class']))
          : null,
    );
  }
}