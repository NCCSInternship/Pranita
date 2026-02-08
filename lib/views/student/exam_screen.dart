import 'package:flutter/material.dart';
import '../../viewmodels/exam_model.dart';
import 'result_screen.dart';

class ExamScreen extends StatefulWidget {
  final ExamModel exam;
  const ExamScreen({super.key, required this.exam});

  @override
  State<ExamScreen> createState() => _ExamScreenState();
}

class _ExamScreenState extends State<ExamScreen> {
  final Map<int, int?> _mcqAnswers = {};
  final Map<int, String> _subjectiveAnswers = {};
  bool _isSubmitted = false;

  @override
  void initState() {
    super.initState();
    // Initialize answers
    for (int i = 0; i < widget.exam.questions.length; i++) {
      if (widget.exam.questions[i].type == 'MCQ') {
        _mcqAnswers[i] = null;
      } else {
        _subjectiveAnswers[i] = "";
      }
    }
  }

  void _onSubmit() {
    setState(() {
      _isSubmitted = true;
    });

    double mcqMarks = 0;
    double subjectiveMarks = 0;

    for (int i = 0; i < widget.exam.questions.length; i++) {
      final q = widget.exam.questions[i];
      if (q.type == 'MCQ') {
        if (_mcqAnswers[i] == q.correctOptionIndex) {
          mcqMarks += q.marks;
        }
      } else {
        final answer = _subjectiveAnswers[i] ?? "";
        if (answer.trim().isNotEmpty) {
          subjectiveMarks += q.marks; // Simplified logic: if not empty, give marks
        }
      }
    }

    // Show score dialog or navigate to result screen after a short delay to see feedback
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => ResultScreen(
              totalQuestions: widget.exam.questions.length,
              mcqMarks: mcqMarks,
              subjectiveMarks: subjectiveMarks,
              totalMarks: mcqMarks + subjectiveMarks,
            ),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(widget.exam.title, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0F172A),
        elevation: 0,
        actions: [
          if (!_isSubmitted)
            TextButton(
              onPressed: _onSubmit,
              child: const Text("SUBMIT", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFA855F7))),
            ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(24.0),
        itemCount: widget.exam.questions.length,
        itemBuilder: (context, index) {
          final question = widget.exam.questions[index];
          return _buildQuestionCard(question, index);
        },
      ),
      bottomNavigationBar: _isSubmitted ? null : Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
        ),
        child: ElevatedButton(
          onPressed: _onSubmit,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFA855F7),
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: const Text("Submit Exam", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
        ),
      ),
    );
  }

  Widget _buildQuestionCard(QuestionModel q, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Question ${index + 1}",
                style: const TextStyle(color: Color(0xFFA855F7), fontWeight: FontWeight.bold),
              ),
              Text("${q.marks} Marks", style: const TextStyle(color: Colors.grey, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 16),
          Text(q.text, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
          const SizedBox(height: 24),
          q.type == 'MCQ' ? _buildMCQOptions(q, index) : _buildSubjectiveField(index),
        ],
      ),
    );
  }

  Widget _buildMCQOptions(QuestionModel q, int qIndex) {
    return Column(
      children: List.generate(q.options.length, (optIndex) {
        final isSelected = _mcqAnswers[qIndex] == optIndex;
        final isCorrect = optIndex == q.correctOptionIndex;
        
        Color bgColor = Colors.white;
        Color borderColor = Colors.grey.shade200;
        Widget? trailing;

        if (_isSubmitted) {
          if (isSelected) {
            if (isCorrect) {
              bgColor = const Color(0xFFDCFCE7);
              borderColor = const Color(0xFF22C55E);
              trailing = const Icon(Icons.check_circle, color: Color(0xFF22C55E));
            } else {
              bgColor = const Color(0xFFFEE2E2);
              borderColor = const Color(0xFFEF4444);
              trailing = const Icon(Icons.cancel, color: Color(0xFFEF4444));
            }
          } else if (isCorrect) {
            bgColor = const Color(0xFFDCFCE7);
            borderColor = const Color(0xFF22C55E);
            trailing = const Icon(Icons.check_circle_outline, color: Color(0xFF22C55E));
          }
        } else if (isSelected) {
          bgColor = const Color(0xFFF3E8FF);
          borderColor = const Color(0xFFA855F7);
        }

        return GestureDetector(
          onTap: _isSubmitted ? null : () {
            setState(() {
              _mcqAnswers[qIndex] = optIndex;
            });
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: borderColor, width: 2),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    q.options[optIndex],
                    style: TextStyle(
                      color: isSelected && _isSubmitted && !isCorrect ? const Color(0xFF991B1B) : const Color(0xFF1E293B),
                      fontWeight: isSelected || (isCorrect && _isSubmitted) ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ),
                if (trailing != null) trailing,
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildSubjectiveField(int qIndex) {
    return TextField(
      maxLines: 4,
      enabled: !_isSubmitted,
      onChanged: (val) => _subjectiveAnswers[qIndex] = val,
      decoration: InputDecoration(
        hintText: "Type your answer here...",
        filled: true,
        fillColor: Colors.grey.shade50,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderSide: const BorderSide(color: Color(0xFFA855F7)), borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
