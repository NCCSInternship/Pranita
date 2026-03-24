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
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    double totalMarks = _questions.fold(0, (sum, item) => sum + item.marks);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(widget.bank.title, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: const Color(0xFFA855F7),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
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
                _buildStatItem("Subject", widget.bank.subject, colorScheme),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFFA855F7)))
                : _questions.isEmpty
                    ? const Center(child: Text("No questions added to this bank yet.", style: TextStyle(color: Colors.grey)))
                    : ListView.builder(
                        padding: const EdgeInsets.all(20),
                        itemCount: _questions.length,
                        itemBuilder: (context, index) {
                          final q = _questions[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 16),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20), 
                              side: BorderSide(color: Colors.grey.shade100),
                            ),
                            child: ExpansionTile(
                              collapsedIconColor: const Color(0xFFA855F7),
                              iconColor: const Color(0xFFA855F7),
                              title: Text(
                                "Q${index + 1}. ${q.text}",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1E293B),
                                ),
                              ),
                              subtitle: Text(
                                "Marks: ${q.marks} • Difficulty: ${q.difficulty}",
                                style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                              ),
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(20.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      if (q.type == 'mcq')
                                        ...q.options.asMap().entries.map((entry) {
                                          final opt = entry.value;
                                          return Padding(
                                            padding: const EdgeInsets.only(bottom: 10.0),
                                            child: Row(
                                              children: [
                                                Icon(
                                                  opt.isCorrect ? Icons.check_circle : Icons.circle_outlined,
                                                  color: opt.isCorrect ? Colors.green : Colors.grey.shade300,
                                                  size: 20,
                                                ),
                                                const SizedBox(width: 12),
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
                                        Container(
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(12)),
                                          child: const Text("Descriptive question - no options to display.", style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey)),
                                        ),
                                      const Divider(height: 32),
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
                                            icon: const Icon(Icons.edit_outlined, size: 18),
                                            label: const Text("Edit"),
                                            style: TextButton.styleFrom(foregroundColor: const Color(0xFFA855F7)),
                                          ),
                                          const SizedBox(width: 8),
                                          TextButton.icon(
                                            onPressed: () async {
                                              final confirmed = await showDialog<bool>(
                                                context: context,
                                                builder: (context) => AlertDialog(
                                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                                  title: const Text("Delete Question", style: TextStyle(fontWeight: FontWeight.bold)),
                                                  content: const Text("Are you sure you want to delete this question?"),
                                                  actions: [
                                                    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancel")),
                                                    TextButton(onPressed: () => Navigator.pop(context, true), child: const Text("Delete", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold))),
                                                  ],
                                                ),
                                              );
                                              if (confirmed == true) {
                                                await _adminService.deleteQuestion(q.id, widget.bank.id);
                                                _loadQuestions();
                                              }
                                            },
                                            icon: const Icon(Icons.delete_outline, size: 18),
                                            label: const Text("Delete"),
                                            style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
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
        elevation: 4,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildStatItem(String label, String val, ColorScheme colorScheme) {
    return Column(
      children: [
        Text(label, style: TextStyle(color: Colors.grey.shade500, fontSize: 12, fontWeight: FontWeight.w500)),
        const SizedBox(height: 4),
        Text(val, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF1E293B))),
      ],
    );
  }
}
