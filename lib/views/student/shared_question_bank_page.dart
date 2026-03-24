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
  Map<String, List<QuestionBank>> _groupedBanks = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBanks();
  }

  Future<void> _loadBanks() async {
    setState(() => _isLoading = true);
    final banks = await _adminService.getQuestionBanks();
    final activeBanks = banks.where((b) => b.status == 'Active' || b.status == 'Published').toList();
    
    // Group banks by subject name
    final grouped = <String, List<QuestionBank>>{};
    for (var bank in activeBanks) {
      if (!grouped.containsKey(bank.subject)) {
        grouped[bank.subject] = [];
      }
      grouped[bank.subject]!.add(bank);
    }

    setState(() {
      _groupedBanks = grouped;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3E8FF), // Light purple background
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
          : _groupedBanks.isEmpty
              ? const Center(child: Text("No question banks available."))
              : ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: _groupedBanks.length,
                  itemBuilder: (context, index) {
                    final subject = _groupedBanks.keys.elementAt(index);
                    final banks = _groupedBanks[subject]!;
                    return _buildSubjectCard(subject, banks);
                  },
                ),
    );
  }

  Widget _buildSubjectCard(String subject, List<QuestionBank> banks) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: true,
          title: Text(
            subject,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF4A148C),
            ),
          ),
          children: [
            ...banks.map((bank) => _buildBankContent(bank)).toList(),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildBankContent(QuestionBank bank) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (banksForSubject(bank.subject).length > 1)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Text(
              bank.title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFF6B7280),
              ),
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
      ],
    );
  }

  List<QuestionBank> banksForSubject(String subject) => _groupedBanks[subject] ?? [];

  Widget _buildSimpleQuestionRow(Question q, int number) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "$number. ",
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: Color(0xFF334155),
            ),
          ),
          Expanded(
            child: Text(
              q.text,
              style: const TextStyle(
                fontSize: 15,
                color: Color(0xFF334155),
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
