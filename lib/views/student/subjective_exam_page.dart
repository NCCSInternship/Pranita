import 'package:flutter/material.dart';
import '../../models/admin_models.dart';
import '../../models/user_model.dart';
import 'exam_completed_page.dart';

class SubjectiveExamPage extends StatefulWidget {
  final Exam exam;
  final List<Question> questions;
  final UserModel user;

  const SubjectiveExamPage({
    super.key,
    required this.exam,
    required this.questions,
    required this.user,
  });

  @override
  State<SubjectiveExamPage> createState() => _SubjectiveExamPageState();
}

class _SubjectiveExamPageState extends State<SubjectiveExamPage> {
  int _currentIndex = 0;
  final Map<String, String> _answers = {};

  @override
  Widget build(BuildContext context) {
    final question = widget.questions[_currentIndex];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(widget.exam.name, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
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
                      "Question ${_currentIndex + 1}",
                      style: TextStyle(color: Colors.grey.shade500, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      question.text,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                    ),
                    const SizedBox(height: 32),
                    const Text(
                      "Your Answer",
                      style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      maxLines: 10,
                      onChanged: (val) => _answers[question.id] = val,
                      controller: TextEditingController(text: _answers[question.id] ?? "")..selection = TextSelection.fromPosition(TextPosition(offset: (_answers[question.id] ?? "").length)),
                      decoration: InputDecoration(
                        hintText: "Type your answer here...",
                        filled: true,
                        fillColor: const Color(0xFFF8FAFC),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey.shade200),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Color(0xFFA855F7)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Row(
                children: [
                  if (_currentIndex > 0)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: OutlinedButton(
                          onPressed: () => setState(() => _currentIndex--),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Color(0xFFA855F7)),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: const Text("Previous", style: TextStyle(color: Color(0xFFA855F7), fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ),
                  Expanded(
                    flex: 2,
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
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Text(
                        _currentIndex == widget.questions.length - 1 ? "Submit Exam" : "Next Question",
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _submitExam() {
    // For subjective, score usually requires manual grading, 
    // but for this demo, we'll just navigate to completion.
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ExamCompletedPage(
          score: 0, // Pending grading
          total: widget.questions.length,
          user: widget.user,
        ),
      ),
    );
  }
}
