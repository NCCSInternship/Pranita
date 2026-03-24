import 'program_type_model.dart';

class ClassModel {
  final int id;
  final String name;
  final int orderCode;
  final String longName;
  final String shortName;
  final int programTypeId;
  final String status;
  final ProgramType? programType;

  ClassModel({
    required this.id,
    required this.name,
    required this.orderCode,
    required this.longName,
    required this.shortName,
    required this.programTypeId,
    required this.status,
    this.programType,
  });

  factory ClassModel.fromJson(Map<String, dynamic> json) {
    return ClassModel(
      id: json['id'] as int,
      name: json['class_name'] ?? '',
      orderCode: json['order_code'] ?? 0,
      longName: json['long_name'] ?? '',
      shortName: json['short_name'] ?? '',
      programTypeId: json['program_type_id'] ?? 0,
      status: json['status'].toString(),
      programType: json['program_type'] != null
          ? ProgramType.fromJson(Map<String, dynamic>.from(json['program_type']))
          : null,
    );
  }
}