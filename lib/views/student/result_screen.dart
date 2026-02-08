import 'package:flutter/material.dart';

class ResultScreen extends StatelessWidget {
  final int totalQuestions;
  final double mcqMarks;
  final double subjectiveMarks;
  final double totalMarks;

  const ResultScreen({
    super.key,
    required this.totalQuestions,
    required this.mcqMarks,
    required this.subjectiveMarks,
    required this.totalMarks,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Exam Results"),
        backgroundColor: const Color(0xFFA855F7),
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 24),

            const Icon(
              Icons.check_circle_outline,
              color: Colors.green,
              size: 80,
            ),

            const SizedBox(height: 24),

            const Text(
              "Exam Submitted Successfully!",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 40),

            _buildResultRow("Total Questions", totalQuestions.toString()),
            const Divider(),

            _buildResultRow("MCQ Marks", mcqMarks.toStringAsFixed(1)),
            const Divider(),

            _buildResultRow(
              "Subjective Marks",
              subjectiveMarks.toStringAsFixed(1),
            ),
            const Divider(),

            _buildResultRow(
              "Total Marks Achieved",
              totalMarks.toStringAsFixed(1),
              isBold: true,
              color: const Color(0xFFA855F7),
            ),

            const SizedBox(height: 56),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFA855F7),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  "Back to Dashboard",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildResultRow(
      String label,
      String value, {
        bool isBold = false,
        Color? color,
      }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color ?? Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}
