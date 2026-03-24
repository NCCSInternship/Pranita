class ProgramType {
  final int id;
  final String name;
  final String code;
  final String status;
  final int? createdBy;
  final int? updatedBy;
  final String? createdAt;
  final String? updatedAt;

  ProgramType({
    required this.id,
    required this.name,
    required this.code,
    required this.status,
    this.createdBy,
    this.updatedBy,
    this.createdAt,
    this.updatedAt,
  });

  factory ProgramType.fromJson(Map<String, dynamic> json) {
    return ProgramType(
      id: json['id'] as int,
      name: json['program_type'] ?? '',
      code: json['program_type_code'] ?? '',
      status: json['status'].toString(),
      createdBy: json['created_by'],
      updatedBy: json['updated_by'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }
}