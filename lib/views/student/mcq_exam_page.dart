import 'package:flutter/material.dart';
import '../../models/admin_models.dart';
import '../../models/user_model.dart';
import '../../services/admin_service.dart';
import 'exam_completed_page.dart';

class MCQExamPage extends StatefulWidget {
  final Exam exam;
  final List<Question> questions;
  final UserModel user;

  const MCQExamPage({super.key, required this.exam, required this.questions, required this.user});

  @override
  State<MCQExamPage> createState() => _MCQExamPageState();
}

class _MCQExamPageState extends State<MCQExamPage> {
  int _currentIndex = 0;
  final Map<String, int> _answers = {};
  final AdminService _adminService = AdminService();

  @override
  Widget build(BuildContext context) {
    final question = widget.questions[_currentIndex];
    final selectedIndex = _answers[question.id];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(widget.exam.name, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        leading: IconButton(icon: const Icon(Icons.close, color: Colors.black), onPressed: () => Navigator.pop(context)),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Text(
                "${_currentIndex + 1} / ${widget.questions.length}",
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
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: LinearProgressIndicator(
                value: (_currentIndex + 1) / widget.questions.length,
                backgroundColor: const Color(0xFFF1F5F9),
                valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFA855F7)),
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    Text(
                      question.text,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                    ),
                    const SizedBox(height: 32),
                    ...List.generate(question.options.length, (index) {
                      final option = question.options[index];
                      final isSelected = selectedIndex == index;
                      return GestureDetector(
                        onTap: () => setState(() => _answers[question.id] = index),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isSelected ? const Color(0xFFF3E8FF) : const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: isSelected ? const Color(0xFFA855F7) : Colors.transparent),
                          ),
                          child: Row(
                            children: [
                              Radio<int>(
                                value: index,
                                groupValue: selectedIndex,
                                activeColor: const Color(0xFFA855F7),
                                onChanged: (val) => setState(() => _answers[question.id] = val!),
                              ),
                              const SizedBox(width: 8),
                              Expanded(child: Text(option.text, style: TextStyle(color: isSelected ? Colors.black : Colors.black87))),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () {
                    if (_currentIndex < widget.questions.length - 1) {
                      setState(() => _currentIndex++);
                    } else {
                      _submitExam();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFA855F7),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(
                    _currentIndex == widget.questions.length - 1 ? "Finish Exam" : "Next Question",
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _submitExam() async {
    double score = 0;
    for (var q in widget.questions) {
      if (_answers[q.id] == q.correctAnswerIndex) {
        score += q.marks;
      }
    }

    final attempt = StudentAttempt(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      examId: widget.exam.id,
      studentEmail: widget.user.email,
      answers: _answers,
      startTime: DateTime.now(),
      submitTime: DateTime.now(),
      score: score,
    );

    await _adminService.submitAttempt(attempt);
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ExamCompletedPage(
            score: score.toInt(),
            total: widget.questions.length,
            user: widget.user,
          ),
        ),
      );
    }
  }
}
