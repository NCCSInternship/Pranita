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
  final Map<int, dynamic> _answers = {};
  bool _isSubmitted = false;

  @override
  void initState() {
    super.initState();
    // Initialize answers based on type
    for (int i = 0; i < widget.exam.questions.length; i++) {
      final q = widget.exam.questions[i];
      if (q.type == 'MCQ' || q.type == 'TF') {
        _answers[i] = null; // Store index
      } else {
        _answers[i] = ""; // Store text
      }
    }
  }

  void _onSubmit() {
    setState(() => _isSubmitted = true);

    double totalScore = 0;

    for (int i = 0; i < widget.exam.questions.length; i++) {
      final q = widget.exam.questions[i];
      final answer = _answers[i];

      if (q.type == 'MCQ' || q.type == 'TF') {
        if (answer == q.correctOptionIndex) totalScore += q.marks;
      } else if (q.type == 'FIB') {
        if (answer.toString().trim().toLowerCase() == (q.correctAnswer ?? "").toLowerCase()) {
          totalScore += q.marks;
        }
      } else if (q.type == 'Subjective') {
        if (answer.toString().trim().isNotEmpty) totalScore += q.marks;
      }
    }

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => ResultScreen(
              totalQuestions: widget.exam.questions.length,
              mcqMarks: totalScore, // Simplified for now
              subjectiveMarks: 0,
              totalMarks: totalScore,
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
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(24.0),
        itemCount: widget.exam.questions.length,
        itemBuilder: (context, index) {
          final question = widget.exam.questions[index];
          return _buildQuestionCard(question, index);
        },
      ),
      bottomNavigationBar: _isSubmitted ? null : _buildSubmitButton(),
    );
  }

  Widget _buildSubmitButton() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]),
      child: ElevatedButton(
        onPressed: _onSubmit,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFA855F7),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: const Text("Submit Exam", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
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
              _buildTypeBadge(q.type),
              Text("${q.marks} Marks", style: const TextStyle(color: Colors.grey, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 16),
          Text(q.text, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
          const SizedBox(height: 24),
          _buildInputArea(q, index),
        ],
      ),
    );
  }

  Widget _buildTypeBadge(String type) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: const Color(0xFFF3E8FF), borderRadius: BorderRadius.circular(8)),
      child: Text(type, style: const TextStyle(color: Color(0xFFA855F7), fontSize: 11, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildInputArea(QuestionModel q, int index) {
    if (q.type == 'MCQ') return _buildSelectionOptions(q.options, index, q.correctOptionIndex);
    if (q.type == 'TF') return _buildSelectionOptions(['True', 'False'], index, q.correctOptionIndex);
    if (q.type == 'FIB') return _buildTextField(index, false);
    return _buildTextField(index, true); // Subjective
  }

  Widget _buildSelectionOptions(List<String> options, int qIndex, int? correctIdx) {
    return Column(
      children: List.generate(options.length, (optIndex) {
        final isSelected = _answers[qIndex] == optIndex;
        final isCorrect = optIndex == correctIdx;
        
        Color bgColor = isSelected ? const Color(0xFFF3E8FF) : Colors.white;
        Color borderColor = isSelected ? const Color(0xFFA855F7) : Colors.grey.shade200;

        if (_isSubmitted) {
          if (isSelected) {
            bgColor = isCorrect ? const Color(0xFFDCFCE7) : const Color(0xFFFEE2E2);
            borderColor = isCorrect ? const Color(0xFF22C55E) : const Color(0xFFEF4444);
          } else if (isCorrect) {
            bgColor = const Color(0xFFDCFCE7);
            borderColor = const Color(0xFF22C55E);
          }
        }

        return GestureDetector(
          onTap: _isSubmitted ? null : () => setState(() => _answers[qIndex] = optIndex),
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: borderColor, width: 2),
            ),
            child: Row(
              children: [
                Expanded(child: Text(options[optIndex], style: const TextStyle(fontSize: 15))),
                if (_isSubmitted && (isSelected || isCorrect))
                  Icon(isCorrect ? Icons.check_circle : Icons.cancel, color: isCorrect ? Colors.green : Colors.red, size: 20),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildTextField(int qIndex, bool isLong) {
    return TextField(
      maxLines: isLong ? 5 : 1,
      enabled: !_isSubmitted,
      onChanged: (val) => _answers[qIndex] = val,
      decoration: InputDecoration(
        hintText: isLong ? "Type your detailed answer here..." : "Type your answer...",
        filled: true,
        fillColor: Colors.grey.shade50,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderSide: const BorderSide(color: Color(0xFFA855F7)), borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
