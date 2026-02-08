import 'package:flutter/material.dart';
import '../../models/admin_models.dart';
import '../../models/user_model.dart';
import '../../services/admin_service.dart';

class SharedQuestionBankPage extends StatefulWidget {
  final UserModel user;
  const SharedQuestionBankPage({super.key, required this.user});

  @override
  State<SharedQuestionBankPage> createState() => _SharedQuestionBankPageState();
}

class _SharedQuestionBankPageState extends State<SharedQuestionBankPage> {
  final AdminService _adminService = AdminService();
  List<QuestionBank> _banks = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBanks();
  }

  Future<void> _loadBanks() async {
    setState(() => _isLoading = true);
    final banks = await _adminService.getQuestionBanks();
    setState(() {
      _banks = banks.where((b) => b.status == 'Active' || b.status == 'Published').toList();
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3E8FF), // Light purple background from image
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          "Question Bank",
          style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF0F172A)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFA855F7)))
          : _banks.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  itemCount: _banks.length,
                  itemBuilder: (context, index) {
                    final bank = _banks[index];
                    return _buildBankHeader(bank);
                  },
                ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(child: Text("No question banks available."));
  }

  Widget _buildBankHeader(QuestionBank bank) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Text(
            bank.title,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF4A148C)),
          ),
        ),
        FutureBuilder<List<Question>>(
          future: _adminService.getQuestionsByBank(bank.id),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const SizedBox();
            final questions = snapshot.data!;
            return ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: questions.length,
              itemBuilder: (context, qIndex) {
                return _buildSimpleQuestionRow(questions[qIndex], qIndex + 1);
              },
            );
          },
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildSimpleQuestionRow(Question q, int number) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "$number. ",
            style: const TextStyle(fontSize: 16, color: Color(0xFF1E293B)),
          ),
          Expanded(
            child: Text(
              q.text,
              style: const TextStyle(
                fontSize: 16,
                color: Color(0xFF1E293B),
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
