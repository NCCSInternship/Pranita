// lib/viewmodels/student_dashboard_viewmodel.dart
import 'package:flutter/material.dart';
import 'exam_model.dart';
import '../dummyjson/exam_dummy.dart';

class StudentDashboardViewModel extends ChangeNotifier {
  List<ExamModel> _exams = [];
  List<ExamModel> get exams => _exams;

  void loadDummyExams() {
    _exams = [
      ExamModel.fromJson(mathExamDummy),
      ExamModel.fromJson(physicsExamDummy),
    ];
    notifyListeners();
  }
}
