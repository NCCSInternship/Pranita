class QuestionModel {
  final String id;
  final String question;
  final List<String> options;
  final int correctAnswerIndex;
  final String type; // MCQ, Subjective, etc.
  final String? filePath;
  final String? correctAnswer; // For Fill in the Blanks

  QuestionModel({
    required this.id,
    required this.question,
    required this.options,
    required this.correctAnswerIndex,
    required this.type,
    this.filePath,
    this.correctAnswer,
  });

  factory QuestionModel.fromMap(Map<String, dynamic> map) {
    return QuestionModel(
      id: map['id'] ?? '',
      question: map['question'] ?? '',
      options: map['options'] != null ? List<String>.from(map['options']) : [],
      correctAnswerIndex: map['correctIndex'] ?? map['correctAnswerIndex'] ?? 0,
      type: map['type'] ?? 'MCQ',
      filePath: map['filePath'],
      correctAnswer: map['correctAnswer'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'question': question,
      'options': options,
      'correctAnswerIndex': correctAnswerIndex,
      'type': type,
      'filePath': filePath,
      'correctAnswer': correctAnswer,
    };
  }
}
