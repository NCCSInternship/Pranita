import 'package:flutter/material.dart';
import '../../models/admin_models.dart';
import '../../models/user_model.dart';
import '../../services/admin_service.dart';

class ExamManagementPage extends StatefulWidget {
  final UserModel user;
  const ExamManagementPage({super.key, required this.user});

  @override
  State<ExamManagementPage> createState() => _ExamManagementPageState();
}

class _ExamManagementPageState extends State<ExamManagementPage> {
  final AdminService _adminService = AdminService();
  
  String? selectedProgramId;
  String? selectedClassId;
  String? selectedSubjectId;
  String? selectedBankId;

  List<ProgramType> _programs = [];
  List<ClassModel> _classes = [];
  List<Subject> _subjects = [];
  List<QuestionBank> _banks = [];
  
  final _nameController = TextEditingController();
  final _durationController = TextEditingController(text: "60");
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    setState(() => _isLoading = true);
    _programs = await _adminService.getProgramTypes();
    setState(() => _isLoading = false);
  }

  Future<void> _publishExam() async {
    if (selectedBankId == null || _nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please fill all fields and select a Question Bank")));
      return;
    }

    // Calculate total marks from questions in the bank
    final questions = await _adminService.getQuestionsByBank(selectedBankId!);
    double calculatedTotalMarks = questions.fold(0.0, (sum, q) => sum + q.marks);

    if (questions.isEmpty) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Warning: The selected Question Bank is empty.")));
    }

    final newExam = Exam(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text,
      subjectId: selectedSubjectId!,
      classId: selectedClassId!,
      programTypeId: selectedProgramId!,
      questionBankId: selectedBankId!,
      durationMinutes: int.tryParse(_durationController.text) ?? 60,
      totalMarks: calculatedTotalMarks,
      status: 'Published',
      createdBy: widget.user.name,
    );

    await _adminService.saveExam(newExam);
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Exam Published Successfully!")));
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Create New Exam"),
        backgroundColor: const Color(0xFFA855F7),
        elevation: 0,
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator(color: Color(0xFFA855F7)))
        : SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Step 1: Academic Structure", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            _buildDropdown("Program", _programs.map((e) => DropdownMenuItem(value: e.id, child: Text(e.name))).toList(), selectedProgramId, (val) async {
              setState(() { 
                selectedProgramId = val; selectedClassId = null; selectedSubjectId = null; 
                selectedBankId = null; 
                _classes = []; _subjects = []; _banks = []; 
              });
              final classes = await _adminService.getClasses();
              setState(() => _classes = classes.where((c) => c.programTypeId == val).toList());
            }),
            const SizedBox(height: 12),
            _buildDropdown("Class", _classes.map((e) => DropdownMenuItem(value: e.id, child: Text(e.name))).toList(), selectedClassId, (val) async {
              setState(() { 
                selectedClassId = val; selectedSubjectId = null; 
                selectedBankId = null; 
                _subjects = []; _banks = []; 
              });
              final subjects = await _adminService.getSubjects();
              setState(() => _subjects = subjects.where((s) => s.classId == val).toList());
            }),
            const SizedBox(height: 12),
            _buildDropdown("Subject", _subjects.map((e) => DropdownMenuItem(value: e.id, child: Text(e.name))).toList(), selectedSubjectId, (val) async {
              setState(() { 
                selectedSubjectId = val; selectedBankId = null; 
                _banks = []; 
              });
              final banks = await _adminService.getQuestionBanks();
              setState(() {
                _banks = banks.where((b) => b.subjectId == val).toList();
              });
            }),
            
            const SizedBox(height: 40),
            const Text("Step 2: Source Content", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            _buildDropdown("Select Question Bank", _banks.map((e) => DropdownMenuItem(value: e.id, child: Text(e.title))).toList(), selectedBankId, (val) {
              setState(() => selectedBankId = val);
            }),
            
            const SizedBox(height: 40),
            const Text("Step 3: Exam Settings", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: "Exam Name", border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _durationController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Duration (Minutes)", border: OutlineInputBorder()),
            ),
            
            const SizedBox(height: 48),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _publishExam,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFA855F7),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                child: const Text("Publish Exam", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdown(String label, List<DropdownMenuItem<String>> items, String? val, Function(String?) onChange) {
    return DropdownButtonFormField<String>(
      value: val,
      decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
      items: items.isEmpty ? null : items,
      onChanged: onChange,
      disabledHint: Text("Select previous step first", style: TextStyle(color: Colors.grey.shade400, fontSize: 14)),
    );
  }
}
