import 'package:flutter/material.dart';
import '../../models/question_model.dart';
import '../../models/user_model.dart';
import 'exam_completed_page.dart';

class MCQExamPage extends StatefulWidget {
  final List<QuestionModel> questions;
  final UserModel user;
  final String examTitle;

  const MCQExamPage({
    super.key,
    required this.questions,
    required this.user,
    required this.examTitle,
  });

  @override
  State<MCQExamPage> createState() => _MCQExamPageState();
}

class _MCQExamPageState extends State<MCQExamPage> {
  final Map<String, int> _selectedAnswers = {};
  bool _submitted = false;

  int get score {
    int s = 0;
    for (final q in widget.questions) {
      if (_selectedAnswers[q.id] == q.correctAnswerIndex) {
        s += 1;
      }
    }
    return s;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(widget.examTitle,
            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Column(
        children: [
          if (_submitted)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
              color: const Color(0xFFDCFCE7),
              child: Column(
                children: [
                  const Text(
                    "Exam Completed!",
                    style: TextStyle(
                        color: Color(0xFF166534), fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Your Score: $score / ${widget.questions.length}",
                    style: const TextStyle(
                        color: Color(0xFF166534), fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: widget.questions.length,
              itemBuilder: (context, index) {
                final q = widget.questions[index];
                return _buildQuestionCard(q);
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _submitted ? null : _onSubmit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFA855F7),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(
                  _submitted ? "Please wait..." : "Submit Exam",
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionCard(QuestionModel q) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            q.question,
            style: const TextStyle(
                fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
          ),
          const SizedBox(height: 20),
          ...List.generate(q.options.length, (index) {
            final isSelected = _selectedAnswers[q.id] == index;
            final isCorrect = q.correctAnswerIndex == index;

            Color? bgColor;
            Color? borderColor;
            Widget? suffixIcon;

            if (_submitted) {
              if (isCorrect) {
                bgColor = const Color(0xFFDCFCE7);
                borderColor = const Color(0xFF166534);
                suffixIcon = const Icon(Icons.check_circle, color: Color(0xFF166534), size: 20);
              } else if (isSelected && !isCorrect) {
                bgColor = const Color(0xFFFEE2E2);
                borderColor = const Color(0xFF991B1B);
                suffixIcon = const Icon(Icons.cancel, color: Color(0xFF991B1B), size: 20);
              }
            } else if (isSelected) {
              bgColor = const Color(0xFFF3E8FF);
              borderColor = const Color(0xFFA855F7);
            }

            return GestureDetector(
              onTap: _submitted ? null : () => setState(() => _selectedAnswers[q.id] = index),
              child: Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: bgColor ?? Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: borderColor ?? Colors.grey.shade200),
                ),
                child: Row(
                  children: [
                    Radio<int>(
                      value: index,
                      groupValue: _selectedAnswers[q.id],
                      activeColor: _submitted
                          ? (isCorrect ? Colors.green : Colors.red)
                          : const Color(0xFFA855F7),
                      onChanged: _submitted
                          ? null
                          : (val) {
                              setState(() {
                                _selectedAnswers[q.id] = val!;
                              });
                            },
                    ),
                    Expanded(
                      child: Text(
                        q.options[index],
                        style: TextStyle(
                          fontSize: 16,
                          color: isSelected || (isCorrect && _submitted)
                              ? Colors.black
                              : Colors.black87,
                          fontWeight: isSelected || (isCorrect && _submitted)
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                    ),
                    if (suffixIcon != null) suffixIcon,
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  void _onSubmit() {
    setState(() {
      _submitted = true;
    });
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) {
        _onFinish();
      }
    });
  }

  void _onFinish() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ExamCompletedPage(
          score: score,
          total: widget.questions.length,
          user: widget.user,
        ),
      ),
    );
  }
}
