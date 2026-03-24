import 'package:flutter/material.dart';
import '../../models/admin_models.dart';
import '../../models/user_model.dart';
import '../../services/admin_service.dart';
import 'exam_screen.dart';
import '../../viewmodels/exam_model.dart' as student_model;

class AvailableExamsPage extends StatefulWidget {
  final UserModel user;

  const AvailableExamsPage({super.key, required this.user});

  @override
  State<AvailableExamsPage> createState() => _AvailableExamsPageState();
}

class _AvailableExamsPageState extends State<AvailableExamsPage> {
  final AdminService _adminService = AdminService();
  List<Exam> _exams = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPublishedExams();
  }

  Future<void> _loadPublishedExams() async {
    setState(() => _isLoading = true);
    final allExams = await _adminService.getExams(status: 'Published');
    setState(() {
      _exams = allExams;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text("Available Exams", style: TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(icon: const Icon(Icons.search, color: Colors.grey), onPressed: () {}),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFA855F7)))
          : _exams.isEmpty
              ? _buildEmptyState()
              : RefreshIndicator(
                  onRefresh: _loadPublishedExams,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(24.0),
                    itemCount: _exams.length,
                    itemBuilder: (context, index) {
                      return _buildModernExamCard(context, _exams[index]);
                    },
                  ),
                ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.assignment_outlined, size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text("No exams available at the moment.", style: TextStyle(color: Colors.grey.shade500, fontSize: 16)),
        ],
      ),
    );
  }

  Widget _buildModernExamCard(BuildContext context, Exam exam) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: Colors.black.withAlpha(5), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatusChip("Available", const Color(0xFFDCFCE7), const Color(0xFF166534)),
              Text("${exam.durationMinutes} min", style: const TextStyle(color: Color(0xFF64748B), fontSize: 13, fontWeight: FontWeight.w500)),
            ],
          ),
          const SizedBox(height: 16),
          Text(exam.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
          const SizedBox(height: 8),
          const Text("Calculus Mid-term", style: TextStyle(color: Color(0xFF64748B), fontSize: 14)), // Example subtitle
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              FutureBuilder<int>(
                future: _getQuestionCount(exam.questionBankId),
                builder: (context, snapshot) {
                  return Text("${snapshot.data ?? 0} Questions", style: const TextStyle(color: Color(0xFF64748B), fontSize: 13));
                },
              ),
              ElevatedButton(
                onPressed: () => _startExam(context, exam),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFA855F7),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
                child: const Text("Start Exam", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(String label, Color bgColor, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(label, style: TextStyle(color: textColor, fontSize: 12, fontWeight: FontWeight.bold)),
    );
  }

  Future<int> _getQuestionCount(String bankId) async {
    final questions = await _adminService.getQuestionsByBank(bankId);
    return questions.length;
  }

  void _startExam(BuildContext context, Exam exam) async {
    final questions = await _adminService.getQuestionsByBank(exam.questionBankId);
    if (questions.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("This exam has no questions.")));
      }
      return;
    }

    final studentExam = student_model.ExamModel(
      id: exam.id,
      title: exam.name,
      subject: exam.subjectId, // Ideally fetch subject name
      durationMinutes: exam.durationMinutes,
      displayQuestionCount: questions.length,
      questions: questions.map((q) => student_model.QuestionModel(
        id: q.id,
        type: q.type, // Maintain original type
        text: q.text,
        options: q.options.map((o) => o.text).toList(),
        correctOptionIndex: q.options.indexWhere((o) => o.isCorrect),
        correctAnswer: q.correctAnswer, // Added for FIB
        marks: q.marks,
      )).toList(),
    );

    if (context.mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ExamScreen(exam: studentExam)),
      );
    }
  }
}
