class QuestionModel {
  final String id;
  final String question;
  final List<String> options;
  final int correctAnswerIndex;

  QuestionModel({
    required this.id,
    required this.question,
    required this.options,
    required this.correctAnswerIndex,
  });

  factory QuestionModel.fromMap(Map<String, dynamic> map) {
    return QuestionModel(
      id: map['id'],
      question: map['question'],
      options: List<String>.from(map['options']),
      correctAnswerIndex:
      map['correctIndex'] ?? map['correctAnswerIndex'] ?? 0,
    );
  }
}
