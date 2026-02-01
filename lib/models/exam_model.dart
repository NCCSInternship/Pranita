import 'question_model.dart';

class ExamModel {
  final String id;
  final String title;
  final String subject;
  final int duration;
  final List<QuestionModel> questions;

  ExamModel({
    required this.id,
    required this.title,
    required this.subject,
    required this.duration,
    required this.questions,
  });

  factory ExamModel.fromMap(Map<String, dynamic> map) {
    return ExamModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      subject: map['subject'] ?? '',
      duration: map['duration'] ?? 0,
      questions: map['questions'] != null
          ? List<QuestionModel>.from(
              map['questions'].map((q) => QuestionModel.fromMap(q)),
            )
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'subject': subject,
      'duration': duration,
      'questions': questions.map((q) => q.toJson()).toList(),
    };
  }
}
