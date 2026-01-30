import 'package:flutter/material.dart';
import '../models/exam_model.dart';

class ExamViewModel extends ChangeNotifier {
  final ExamModel exam;
  int currentIndex = 0;

  final Map<String, int> selectedAnswers = {};

  ExamViewModel(this.exam);

  void selectAnswer(String questionId, int answerIndex) {
    if (selectedAnswers.containsKey(questionId)) return;
    selectedAnswers[questionId] = answerIndex;
    notifyListeners();
  }

  void nextQuestion() {
    if (currentIndex < exam.questions.length - 1) {
      currentIndex++;
      notifyListeners();
    }
  }

  int get score {
    int s = 0;
    for (var q in exam.questions) {
      if (selectedAnswers[q.id] == q.correctAnswerIndex) {
        s++;
      }
    }
    return s;
  }
}
