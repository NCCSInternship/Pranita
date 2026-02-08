import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/exam_model.dart';
import '../../models/user_model.dart';
import '../../viewmodels/exam_viewmodel.dart';
import 'exam_completed_page.dart';

class ExamPage extends StatelessWidget {
  final ExamModel exam;
  final UserModel user;

  const ExamPage({
    super.key,
    required this.exam,
    required this.user,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ExamViewModel(exam),
      child: Consumer<ExamViewModel>(
        builder: (context, vm, _) {
          final questionMap = exam.questions[vm.currentIndex];
          final String type = (questionMap as dynamic).toJson()['type'] ?? "MCQ";
          final String questionText = (questionMap as dynamic).toJson()['question'] ?? "";
          final List<String> options = List<String>.from((questionMap as dynamic).toJson()['options'] ?? []);

          return Scaffold(
            backgroundColor: const Color(0xFFF8FAFC),
            appBar: AppBar(
              title: Text(exam.title, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18)),
              backgroundColor: Colors.white,
              elevation: 0,
              iconTheme: const IconThemeData(color: Colors.black),
              actions: [
                Center(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: Text(
                      "${vm.currentIndex + 1} / ${exam.questions.length}",
                      style: const TextStyle(color: Color(0xFFA855F7), fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
            body: SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                    child: LinearProgressIndicator(
                      value: (vm.currentIndex + 1) / exam.questions.length,
                      backgroundColor: Colors.grey.shade200,
                      valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFA855F7)),
                      minHeight: 6,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Q${vm.currentIndex + 1}. $questionText",
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                          ),
                          const SizedBox(height: 32),
                          if (type == "MCQ")
                            ...List.generate(options.length, (index) {
                              final selectedIndex = vm.selectedAnswers[exam.questions[vm.currentIndex].id];
                              final isSelected = selectedIndex == index;
                              
                              return GestureDetector(
                                onTap: () => vm.selectAnswer(exam.questions[vm.currentIndex].id, index),
                                child: Container(
                                  margin: const EdgeInsets.only(bottom: 16),
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: isSelected ? const Color(0xFFF3E8FF) : Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: isSelected ? const Color(0xFFA855F7) : Colors.grey.shade200,
                                      width: isSelected ? 2 : 1,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
                                        color: isSelected ? const Color(0xFFA855F7) : Colors.grey,
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(child: Text(options[index], style: const TextStyle(fontSize: 16))),
                                    ],
                                  ),
                                ),
                              );
                            })
                          else
                            TextField(
                              maxLines: 8,
                              decoration: InputDecoration(
                                hintText: "Type your answer here...",
                                filled: true,
                                fillColor: Colors.white,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide(color: Colors.grey.shade200),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide(color: Colors.grey.shade200),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: () {
                          if (vm.currentIndex < exam.questions.length - 1) {
                            vm.nextQuestion();
                          } else {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ExamCompletedPage(
                                  score: vm.score,
                                  total: exam.questions.length,
                                  user: user,
                                ),
                              ),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFA855F7),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 0,
                        ),
                        child: Text(
                          vm.currentIndex == exam.questions.length - 1 ? "Finish Exam" : "Next Question",
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
