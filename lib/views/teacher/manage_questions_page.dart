import 'package:flutter/material.dart';
import '../../models/admin_models.dart';
import '../../models/user_model.dart';
import '../../services/admin_service.dart';
import 'add_edit_question_page.dart';

class ManageQuestionsPage extends StatefulWidget {
  final QuestionBank bank;
  final UserModel user;

  const ManageQuestionsPage({super.key, required this.bank, required this.user});

  @override
  State<ManageQuestionsPage> createState() => _ManageQuestionsPageState();
}

class _ManageQuestionsPageState extends State<ManageQuestionsPage> {
  final AdminService _adminService = AdminService();
  List<Question> _questions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    setState(() => _isLoading = true);
    _questions = await _adminService.getQuestionsByBank(widget.bank.id);
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    double totalMarks = _questions.fold(0, (sum, item) => sum + item.marks);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(widget.bank.title),
        backgroundColor: const Color(0xFFA855F7),
        elevation: 0,
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            color: Colors.white,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem("Questions", _questions.length.toString()),
                _buildStatItem("Total Marks", totalMarks.toStringAsFixed(1)),
                _buildStatItem("Subject", widget.bank.subjectId), // Should ideally be name
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _questions.isEmpty
                    ? const Center(child: Text("No questions added to this bank yet."))
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _questions.length,
                        itemBuilder: (context, index) {
                          final q = _questions[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            child: ExpansionTile(
                              title: Text("Q${index + 1}. ${q.text}", style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text("Marks: ${q.marks} • Difficulty: ${q.difficulty}", style: const TextStyle(fontSize: 12)),
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      ...q.options.asMap().entries.map((entry) {
                                        final opt = entry.value;
                                        return Padding(
                                          padding: const EdgeInsets.only(bottom: 8.0),
                                          child: Row(
                                            children: [
                                              Icon(
                                                opt.isCorrect ? Icons.check_circle : Icons.circle_outlined,
                                                color: opt.isCorrect ? Colors.green : Colors.grey,
                                                size: 18,
                                              ),
                                              const SizedBox(width: 10),
                                              Expanded(child: Text(opt.text)),
                                            ],
                                          ),
                                        );
                                      }),
                                      const Divider(),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.end,
                                        children: [
                                          TextButton.icon(
                                            onPressed: () async {
                                              await Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) => AddEditQuestionPage(
                                                    bank: widget.bank,
                                                    user: widget.user,
                                                    question: q,
                                                  ),
                                                ),
                                              );
                                              _loadQuestions();
                                            },
                                            icon: const Icon(Icons.edit, size: 16),
                                            label: const Text("Edit"),
                                          ),
                                          TextButton.icon(
                                            onPressed: () async {
                                              await _adminService.deleteQuestion(q.id);
                                              _loadQuestions();
                                            },
                                            icon: const Icon(Icons.delete, size: 16, color: Colors.red),
                                            label: const Text("Delete", style: TextStyle(color: Colors.red)),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AddEditQuestionPage(bank: widget.bank, user: widget.user),
            ),
          );
          _loadQuestions();
        },
        backgroundColor: const Color(0xFFA855F7),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildStatItem(String label, String val) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        Text(val, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
      ],
    );
  }
}
