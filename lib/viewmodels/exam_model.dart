class ExamModel {
  final String id;
  final String title;
  final String subject;
  final int durationMinutes;
  final int displayQuestionCount;
  final List<QuestionModel> questions;

  ExamModel({
    required this.id,
    required this.title,
    required this.subject,
    required this.durationMinutes,
    required this.displayQuestionCount,
    required this.questions,
  });

  factory ExamModel.fromJson(Map<String, dynamic> json) {
    return ExamModel(
      id: json['id'],
      title: json['title'],
      subject: json['subject'],
      durationMinutes: json['duration'],
      displayQuestionCount: json['questionCount'],
      questions: (json['questions'] as List).map((q) => QuestionModel.fromJson(q)).toList(),
    );
  }
}

class QuestionModel {
  final String id;
  final String type; // 'MCQ' or 'Subjective'
  final String text;
  final List<String> options;
  final int? correctOptionIndex;
  final double marks;

  QuestionModel({
    required this.id,
    required this.type,
    required this.text,
    required this.options,
    this.correctOptionIndex,
    required this.marks,
  });

  factory QuestionModel.fromJson(Map<String, dynamic> json) {
    return QuestionModel(
      id: json['id'],
      type: json['type'],
      text: json['question'],
      options: List<String>.from(json['options'] ?? []),
      correctOptionIndex: json['correctIndex'],
      marks: (json['marks'] as num).toDouble(),
    );
  }
}
