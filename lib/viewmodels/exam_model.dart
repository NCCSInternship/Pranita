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
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      subject: json['subject'] ?? '',
      durationMinutes: json['duration'] ?? 0,
      displayQuestionCount: json['questionCount'] ?? 0,
      questions: (json['questions'] as List?)
              ?.map((q) => QuestionModel.fromJson(q))
              .toList() ??
          [],
    );
  }
}

class QuestionModel {
  final String id;
  final String type; // 'MCQ', 'Subjective', 'FIB', 'TF'
  final String text;
  final List<String> options;
  final int? correctOptionIndex; // For MCQ and TF
  final String? correctAnswer; // For FIB
  final double marks;

  QuestionModel({
    required this.id,
    required this.type,
    required this.text,
    required this.options,
    this.correctOptionIndex,
    this.correctAnswer,
    required this.marks,
  });

  factory QuestionModel.fromJson(Map<String, dynamic> json) {
    return QuestionModel(
      id: json['id'] ?? '',
      type: json['type'] ?? 'MCQ',
      text: json['question'] ?? '',
      options: List<String>.from(json['options'] ?? []),
      correctOptionIndex: json['correctIndex'],
      correctAnswer: json['correctAnswer'],
      marks: (json['marks'] as num?)?.toDouble() ?? 1.0,
    );
  }
}
