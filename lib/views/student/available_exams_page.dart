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
    // Fetch only published exams from the persistent service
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
        title: const Text(
          "Available Exams",
          style: TextStyle(color: Color(0xFFA855F7), fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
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
                      return _buildExamCard(context, _exams[index]);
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
          Text(
            "No exams available at the moment.",
            style: TextStyle(color: Colors.grey.shade500, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildExamCard(BuildContext context, Exam exam) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFDCFCE7),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  "Available",
                  style: TextStyle(color: Color(0xFF166534), fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
              const Icon(Icons.star_border, color: Color(0xFFA855F7), size: 20),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            exam.name,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.access_time, size: 16, color: Colors.grey),
              const SizedBox(width: 6),
              Text("${exam.durationMinutes} Minutes", style: const TextStyle(color: Color(0xFF64748B), fontSize: 13)),
              const SizedBox(width: 20),
              const Icon(Icons.emoji_events_outlined, size: 16, color: Colors.grey),
              const SizedBox(width: 6),
              Text("${exam.totalMarks} Total Marks", style: const TextStyle(color: Color(0xFF64748B), fontSize: 13)),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () async {
                // Fetch questions for this exam's question bank
                final questions = await _adminService.getQuestionsByBank(exam.questionBankId);
                
                if (questions.isEmpty) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("This exam has no questions.")),
                    );
                  }
                  return;
                }

                // Map to ExamModel used by ExamScreen
                final studentExam = student_model.ExamModel(
                  id: exam.id,
                  title: exam.name,
                  subject: exam.subjectId, // Should ideally be name
                  durationMinutes: exam.durationMinutes,
                  displayQuestionCount: questions.length,
                  questions: questions.map((q) => student_model.QuestionModel(
                    id: q.id,
                    type: q.type == 'mcq' ? 'MCQ' : 'Subjective',
                    text: q.text,
                    options: q.options.map((o) => o.text).toList(),
                    correctOptionIndex: q.options.indexWhere((o) => o.isCorrect),
                    marks: q.marks,
                  )).toList(),
                );

                if (context.mounted) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => ExamScreen(exam: studentExam)),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFA855F7),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(vertical: 14),
                elevation: 0,
              ),
              child: const Text(
                "Start Assessment",
                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 15),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
