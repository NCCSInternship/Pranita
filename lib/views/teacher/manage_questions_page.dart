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
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    double totalMarks = _questions.fold(0, (sum, item) => sum + item.marks);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.bank.title),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem("Questions", _questions.length.toString(), colorScheme),
                _buildStatItem("Total Marks", totalMarks.toStringAsFixed(1), colorScheme),
                _buildStatItem("Subject", widget.bank.subjectId, colorScheme),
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
                            child: ExpansionTile(
                              collapsedIconColor: colorScheme.primary,
                              iconColor: colorScheme.primary,
                              title: Text(
                                "Q${index + 1}. ${q.text}",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: colorScheme.primary,
                                ),
                              ),
                              subtitle: Text(
                                "Marks: ${q.marks} • Difficulty: ${q.difficulty}",
                                style: TextStyle(fontSize: 12, color: colorScheme.onSurface.withOpacity(0.6)),
                              ),
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      if (q.type == 'mcq')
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
                                                Expanded(
                                                  child: Text(
                                                    opt.text,
                                                    style: TextStyle(
                                                      color: opt.isCorrect ? Colors.black : Colors.black87,
                                                      fontWeight: opt.isCorrect ? FontWeight.bold : FontWeight.normal,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        }),
                                      if (q.type == 'descriptive')
                                        const Padding(
                                          padding: EdgeInsets.symmetric(vertical: 8.0),
                                          child: Text("Descriptive question - no options to display."),
                                        ),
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
                                            style: TextButton.styleFrom(foregroundColor: colorScheme.primary),
                                          ),
                                          TextButton.icon(
                                            onPressed: () async {
                                              final confirmed = await showDialog<bool>(
                                                context: context,
                                                builder: (context) => AlertDialog(
                                                  title: const Text("Delete Question"),
                                                  content: const Text("Are you sure you want to delete this question?"),
                                                  actions: [
                                                    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancel")),
                                                    TextButton(onPressed: () => Navigator.pop(context, true), child: const Text("Delete", style: TextStyle(color: Colors.red))),
                                                  ],
                                                ),
                                              );
                                              if (confirmed == true) {
                                                await _adminService.deleteQuestion(q.id);
                                                _loadQuestions();
                                              }
                                            },
                                            icon: const Icon(Icons.delete, size: 16),
                                            label: const Text("Delete"),
                                            style: TextButton.styleFrom(foregroundColor: Colors.red),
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
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildStatItem(String label, String val, ColorScheme colorScheme) {
    return Column(
      children: [
        Text(label, style: TextStyle(color: colorScheme.onSurface.withOpacity(0.5), fontSize: 12)),
        Text(val, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: colorScheme.primary)),
      ],
    );
  }
}
