class QuestionBankModel {
  final int id;
  final String title;
  final int year;
  final int programTypeId;
  final int classId;
  final int subjectId;
  final String institution;
  final String board;
  final String? description;
  final String status;
  final int? createdBy;
  final int? updatedBy;
  final String? createdAt;
  final String? updatedAt;

  QuestionBankModel({
    required this.id,
    required this.title,
    required this.year,
    required this.programTypeId,
    required this.classId,
    required this.subjectId,
    required this.institution,
    required this.board,
    this.description,
    required this.status,
    this.createdBy,
    this.updatedBy,
    this.createdAt,
    this.updatedAt,
  });

  factory QuestionBankModel.fromJson(Map<String, dynamic> json) {
    return QuestionBankModel(
      id: json['id'] as int,
      title: json['title'] ?? '',
      year: json['year'] ?? 0,
      programTypeId: json['program_type_id'] ?? 0,
      classId: json['class_id'] ?? 0,
      subjectId: json['subject_id'] ?? 0,
      institution: json['institution'] ?? '',
      board: json['board'] ?? '',
      description: json['description'],
      status: json['status'].toString(),
      createdBy: json['created_by'],
      updatedBy: json['updated_by'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }
}