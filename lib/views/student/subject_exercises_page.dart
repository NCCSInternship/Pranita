import 'package:flutter/material.dart';
import 'package:online_exam_system/models/admin_models.dart';
import 'package:online_exam_system/services/admin_service.dart';
import 'package:online_exam_system/views/student/exercise_questions_page.dart';

class SubjectExercisesPage extends StatefulWidget {
  final Subject subject;

  const SubjectExercisesPage({super.key, required this.subject});

  @override
  State<SubjectExercisesPage> createState() => _SubjectExercisesPageState();
}

class _SubjectExercisesPageState extends State<SubjectExercisesPage> {
  final AdminService _adminService = AdminService();
  late Future<List<QuestionBank>> _questionBanksFuture;

  @override
  void initState() {
    super.initState();
    _questionBanksFuture = _adminService.getQuestionBanks().then((banks) {
      // Filter banks by subject and return
      return banks.where((bank) => bank.subjectId == widget.subject.id).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.subject.name,
          style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),
      body: FutureBuilder<List<QuestionBank>>(
        future: _questionBanksFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No question banks found for this subject.'));
          } else {
            final questionBanks = snapshot.data!;
            return ListView.builder(
              padding: const EdgeInsets.all(24),
              itemCount: questionBanks.length,
              itemBuilder: (context, index) {
                final bank = questionBanks[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade100),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.02),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    title: Text(
                      bank.title,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    subtitle: Text(
                      '${bank.questions.length} questions',
                      style: TextStyle(color: Colors.grey.shade500),
                    ),
                    trailing: const Icon(Icons.chevron_right, color: Color(0xFFA855F7)),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ExerciseQuestionsPage(questionBank: bank),
                        ),
                      );
                    },
                  ),
                );
              },
            );
          }
        },
      ),
    );
  }
}
