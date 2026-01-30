import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/exam_model.dart';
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
          final question = exam.questions[vm.currentIndex];
          final selectedIndex = vm.selectedAnswers[question.id];
          final isAnswered = selectedIndex != null;

          return Scaffold(
            appBar: AppBar(
              title: Text(exam.title),
              backgroundColor: Colors.white,
              foregroundColor: Colors.black,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            body: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Q${vm.currentIndex + 1}. ${question.question}",
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 32),

                  ...List.generate(question.options.length, (index) {
                    final isCorrect = index == question.correctAnswerIndex;
                    final isSelected = selectedIndex == index;
                    
                    Color? tileColor;
                    Color? borderColor;
                    IconData icon = isSelected ? Icons.radio_button_checked : Icons.radio_button_off;
                    Color iconColor = const Color(0xFFA855F7);

                    if (isAnswered) {
                      if (isCorrect) {
                        tileColor = Colors.green.withOpacity(0.1);
                        borderColor = Colors.green;
                        icon = Icons.check_circle;
                        iconColor = Colors.green;
                      } else if (isSelected) {
                        tileColor = Colors.red.withOpacity(0.1);
                        borderColor = Colors.red;
                        icon = Icons.cancel;
                        iconColor = Colors.red;
                      }
                    } else if (isSelected) {
                      tileColor = const Color(0xFFA855F7).withOpacity(0.1);
                      borderColor = const Color(0xFFA855F7);
                    }

                    return GestureDetector(
                      onTap: () {
                        if (!isAnswered) {
                          vm.selectAnswer(question.id, index);
                        }
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                        decoration: BoxDecoration(
                          color: tileColor ?? Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: borderColor ?? Colors.grey.shade300,
                            width: borderColor != null ? 2 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(icon, color: iconColor),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                question.options[index],
                                style: const TextStyle(fontSize: 16),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),

                  const Spacer(),

                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: !isAnswered
                          ? null
                          : () {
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
                        disabledBackgroundColor: Colors.grey.shade200,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        vm.currentIndex == exam.questions.length - 1 ? "Finish Exam" : "Next",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isAnswered ? Colors.white : Colors.black26,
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
