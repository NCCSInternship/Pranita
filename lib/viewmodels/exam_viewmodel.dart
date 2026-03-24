import 'package:flutter/material.dart';
import 'exam_model.dart';

class ExamViewModel extends ChangeNotifier {
  final ExamModel exam;
  int currentIndex = 0;

  // Stores selected indices for MCQ/TF and text for FIB/Subjective
  final Map<String, dynamic> selectedAnswers = {};

  ExamViewModel(this.exam);

  void selectAnswer(String questionId, int answerIndex) {
    selectedAnswers[questionId] = answerIndex;
    notifyListeners();
  }

  void saveTextAnswer(String questionId, String text) {
    selectedAnswers[questionId] = text;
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
      final answer = selectedAnswers[q.id];
      if (q.type == 'MCQ' || q.type == 'TF') {
        if (answer == q.correctOptionIndex) {
          s++;
        }
      } else if (q.type == 'FIB') {
        if (answer != null && 
            answer.toString().trim().toLowerCase() == (q.correctAnswer ?? "").toLowerCase()) {
          s++;
        }
      }
      // Subjective scoring is typically manual, so we count participation here
      else if (q.type == 'Subjective') {
        if (answer != null && answer.toString().trim().isNotEmpty) {
          s++; 
        }
      }
    }
    return s;
  }
}
