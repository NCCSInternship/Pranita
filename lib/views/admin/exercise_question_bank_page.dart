// dart
// lib/views/exercise/exercise_question_bank_page.dart
import 'package:flutter/material.dart';
import '../../services/admin_service.dart';
import '../../models/admin_models.dart';

class ExerciseQuestionBankPage extends StatefulWidget {
  const ExerciseQuestionBankPage({super.key});

  @override
  State<ExerciseQuestionBankPage> createState() => _ExerciseQuestionBankPageState();
}

class _ExerciseQuestionBankPageState extends State<ExerciseQuestionBankPage> {
  final AdminService _service = AdminService();
  bool _isLoading = true;
  List<QuestionBank> _banks = [];

  @override
  void initState() {
    super.initState();
    _loadBanks();
  }

  Future<void> _loadBanks() async {
    setState(() => _isLoading = true);
    try {
      final items = await _service.getQuestionBanks();
      setState(() => _banks = items);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load question banks: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _toggleStatus(QuestionBank bank) async {
    try {
      await _service.toggleQuestionBankStatus(bank.id);
      await _loadBanks();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update status: $e')),
      );
    }
  }

  Future<void> _deleteBank(String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Delete Question Bank'),
        content: const Text('Are you sure you want to delete this question bank?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await _service.deleteQuestionBank(id);
      await _loadBanks();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to delete: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFA855F7),
        elevation: 0,
        title: const Text('Question Banks', style: TextStyle(color: Colors.white)),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _banks.isEmpty
              ? const Center(child: Text('No question banks found.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(24),
                  itemCount: _banks.length,
                  itemBuilder: (context, index) {
                    final bank = _banks[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey.shade100),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  bank.title ?? '',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF0F172A),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${bank.institution ?? ''} • ${bank.year ?? ''}',
                                  style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  bank.status ?? 'Inactive',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: (bank.status == 'Active' || bank.status == 'Published') ? Colors.green : Colors.red,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.sync_alt, color: Colors.blueGrey),
                                tooltip: 'Toggle Status',
                                onPressed: () => _toggleStatus(bank),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                                tooltip: 'Delete',
                                onPressed: () => _deleteBank(bank.id),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFA855F7),
        onPressed: () {
          // navigation to add/edit page could go here
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
