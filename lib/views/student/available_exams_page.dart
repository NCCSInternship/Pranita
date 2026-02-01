import 'package:flutter/material.dart';
import '../../models/exam_model.dart';
import '../../models/user_model.dart';
import '../../dummyjson/exam_dummy.dart';
import 'exam_page.dart';

class AvailableExamsPage extends StatelessWidget {
  final UserModel user;

  const AvailableExamsPage({
    super.key,
    required this.user,
  });

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> dummyExams = [
      {
        "title": "Mathematics",
        "subtitle": "Calculus Mid-term",
        "questions": 3,
        "duration": 90,
        "status": "Available",
        "statusColor": const Color(0xFFDCFCE7),
        "statusTextColor": const Color(0xFF166534),
        "data": mathExamDummy,
      },
      {
        "title": "Physics",
        "subtitle": "Thermodynamics Unit Test",
        "questions": 2,
        "duration": 45,
        "status": "Available",
        "statusColor": const Color(0xFFDCFCE7),
        "statusTextColor": const Color(0xFF166534),
        "data": physicsExamDummy,
      },
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          "Student Portal",
          style: TextStyle(color: Color(0xFFA855F7), fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Available Exams",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
            ),
            const SizedBox(height: 32),
            ...dummyExams.map((exam) => _buildExamCard(context, exam)).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildExamCard(BuildContext context, Map<String, dynamic> exam) {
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
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: exam['statusColor'], borderRadius: BorderRadius.circular(12)),
                child: Text(exam['status'], style: TextStyle(color: exam['statusTextColor'], fontSize: 12, fontWeight: FontWeight.bold)),
              ),
              Row(
                children: [
                  Icon(Icons.access_time, size: 18, color: Colors.grey.shade400),
                  const SizedBox(width: 6),
                  Text("${exam['duration']} min", style: TextStyle(color: Colors.grey.shade500, fontSize: 13)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(exam['title'], style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
          Text(exam['subtitle'], style: const TextStyle(color: Color(0xFF64748B), fontSize: 15)),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("${exam['questions']} Questions", style: TextStyle(color: Colors.grey.shade500, fontSize: 13)),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ExamPage(
                        exam: ExamModel.fromMap(exam['data']),
                        user: user,
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFA855F7),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  elevation: 0,
                ),
                child: const Text("Start Exam", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
