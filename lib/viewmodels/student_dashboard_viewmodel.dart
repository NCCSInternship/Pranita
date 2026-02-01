import 'package:flutter/material.dart';
import '../models/exam_model.dart';
import '../dummyjson/exam_dummy.dart';

class StudentDashboardViewModel extends ChangeNotifier {
  List<ExamModel> _exams = [];
  List<ExamModel> get exams => _exams;

  void loadDummyExams() {
    _exams = [
      ExamModel.fromMap(mathExamDummy),
      ExamModel.fromMap(physicsExamDummy),
    ];
    notifyListeners();
  }
}
