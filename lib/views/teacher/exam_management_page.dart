import 'package:file_picker/file_picker.dart';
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

  // --- Step 1 & 2: Academic & Source ---
  String? selectedProgramId;
  String? selectedClassId;
  String? selectedSubjectId;
  String? selectedBankId;

  List<ProgramType> _programs = [];
  List<ClassModel> _classes = [];
  List<Subject> _subjects = [];
  List<QuestionBank> _banks = [];

  // --- Step 3: Exam Settings ---
  final _nameController = TextEditingController();
  final _durationController = TextEditingController(text: "60");

  // --- Step 4: Question Editor ---
  String selectedType = 'MCQ'; // MCQ, Subjective, Fill in the Blanks, True / False
  int selectedOption = 0; // For MCQ and True/False
  final TextEditingController questionController = TextEditingController();
  final TextEditingController fibController = TextEditingController();
  final List<TextEditingController> optionControllers = [
    TextEditingController(text: 'Option 1'),
    TextEditingController(text: 'Option 2'),
    TextEditingController(text: 'Option 3'),
    TextEditingController(text: 'Option 4'),
  ];
  String? _fileName;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _durationController.dispose();
    questionController.dispose();
    fibController.dispose();
    for (var controller in optionControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    setState(() => _isLoading = true);
    _programs = await _adminService.getProgramTypes();
    setState(() => _isLoading = false);
  }

  Future<void> _pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles();
      if (result != null && result.files.isNotEmpty) {
        setState(() {
          _fileName = result.files.single.name;
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('File picking failed: $e')),
      );
    }
  }

  Future<void> _publishExam() async {
    if (selectedBankId == null || _nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text("Please fill all fields and select a Question Bank")));
      return;
    }

    final questions = await _adminService.getQuestionsByBank(selectedBankId!);
    double calculatedTotalMarks = questions.fold(0.0, (sum, q) => sum + q.marks);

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
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Exam Published Successfully!")));
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Create New Exam",
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFFA855F7),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFFA855F7)))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle("Step 1: Academic Structure"),
                  const SizedBox(height: 16),
                  
                  // Program Dropdown
                  _buildDropdown<ProgramType>(
                    label: "Program",
                    items: _programs,
                    value: selectedProgramId,
                    itemLabel: (p) => p.name,
                    onChanged: (val) async {
                      setState(() {
                        selectedProgramId = val;
                        selectedClassId = null;
                        selectedSubjectId = null;
                        selectedBankId = null;
                        _classes = [];
                        _subjects = [];
                        _banks = [];
                      });
                      final classes = await _adminService.getClasses();
                      setState(() => _classes = classes.where((c) => c.programTypeId == val).toList());
                    }
                  ),
                  const SizedBox(height: 12),

                  // Class Dropdown
                  _buildDropdown<ClassModel>(
                    label: "Class",
                    items: _classes,
                    value: selectedClassId,
                    itemLabel: (c) => c.name,
                    onChanged: (val) async {
                      setState(() {
                        selectedClassId = val;
                        selectedSubjectId = null;
                        selectedBankId = null;
                        _subjects = [];
                        _banks = [];
                      });
                      final subjects = await _adminService.getSubjects();
                      setState(() => _subjects = subjects.where((s) => s.classId == val).toList());
                    }
                  ),
                  const SizedBox(height: 12),

                  // Subject Dropdown
                  _buildDropdown<Subject>(
                    label: "Subject",
                    items: _subjects,
                    value: selectedSubjectId,
                    itemLabel: (s) => s.name,
                    onChanged: (val) async {
                      setState(() {
                        selectedSubjectId = val;
                        selectedBankId = null;
                        _banks = [];
                      });
                      final banks = await _adminService.getQuestionBanks();
                      setState(() => _banks = banks.where((b) => b.subjectId == val).toList());
                    }
                  ),

                  const SizedBox(height: 40),
                  _buildSectionTitle("Step 2: Source Content"),
                  const SizedBox(height: 16),

                  // Question Bank Dropdown
                  _buildDropdown<QuestionBank>(
                    label: "Select Question Bank",
                    items: _banks,
                    value: selectedBankId,
                    itemLabel: (b) => b.title,
                    onChanged: (val) => setState(() => selectedBankId = val),
                  ),

                  const SizedBox(height: 40),
                  _buildSectionTitle("Step 3: Exam Settings"),
                  const SizedBox(height: 16),
                  _buildTextField(_nameController, "Exam Name"),
                  const SizedBox(height: 16),
                  _buildTextField(_durationController, "Duration (Minutes)", isNumber: true),

                  const SizedBox(height: 40),
                  _buildQuestionEditorCard(),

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
                      child: const Text("Publish Exam",
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16)),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold));
  }

  Widget _buildDropdown<T>({
    required String label,
    required List<T> items,
    required String? value,
    required String Function(T) itemLabel,
    required Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
      items: items.isEmpty
          ? null
          : items.map((item) {
              final id = (item as dynamic).id as String;
              return DropdownMenuItem<String>(
                value: id,
                child: Text(itemLabel(item)),
              );
            }).toList(),
      onChanged: items.isEmpty ? null : onChanged,
      disabledHint: Text("Select previous step first",
          style: TextStyle(color: Colors.grey.shade400, fontSize: 14)),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, {bool isNumber = false}) {
    return TextField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
    );
  }

  Widget _buildQuestionEditorCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFA855F7).withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
              color: const Color(0xFFA855F7).withOpacity(0.05),
              blurRadius: 20,
              spreadRadius: 5),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Edit Question',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              Row(
                children: [
                  const Text('Marks',
                      style: TextStyle(
                          color: Colors.grey, fontWeight: FontWeight.w500)),
                  const SizedBox(width: 12),
                  Container(
                    width: 60,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text('1',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 32),
          const Text('Question Type', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(12),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: selectedType,
                isExpanded: true,
                onChanged: (newValue) {
                  setState(() {
                    selectedType = newValue!;
                    if (selectedType == 'MCQ' || selectedType == 'True / False') {
                      selectedOption = 0;
                    }
                  });
                },
                items: <String>['MCQ', 'Subjective', 'Fill in the Blanks', 'True / False']
                    .map<DropdownMenuItem<String>>((value) {
                  return DropdownMenuItem<String>(value: value, child: Text(value));
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 32),
          const Text('Question Text', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          TextField(
            controller: questionController,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: 'Type your question here...',
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade200)),
            ),
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: _pickFile,
            icon: const Icon(Icons.attach_file),
            label: const Text('Attach File'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.black,
              side: BorderSide(color: Colors.grey.shade300),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
          if (_fileName != null) ...[
            const SizedBox(height: 12),
            Text('Selected file: $_fileName', style: const TextStyle(fontSize: 12)),
          ],
          const SizedBox(height: 32),
          if (selectedType != 'Subjective') ...[
            const Text('Answer Details', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            _buildAnswerSection(),
          ],
        ],
      ),
    );
  }

  Widget _buildAnswerSection() {
    switch (selectedType) {
      case 'MCQ':
        return Column(
          children: [
            _buildOptionRow(0, 'A'),
            _buildOptionRow(1, 'B'),
            _buildOptionRow(2, 'C'),
            _buildOptionRow(3, 'D'),
          ],
        );
      case 'True / False':
        return Column(
          children: [
            _buildTFRow(0, 'True'),
            _buildTFRow(1, 'False'),
          ],
        );
      case 'Fill in the Blanks':
        return TextField(
          controller: fibController,
          decoration: InputDecoration(
            hintText: 'Enter the correct answer...',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildTFRow(int index, String label) {
    bool isSelected = selectedOption == index;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        children: [
          Radio<int>(
            value: index,
            groupValue: selectedOption,
            activeColor: const Color(0xFFA855F7),
            onChanged: (val) => setState(() => selectedOption = val!),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFF3E8FF) : const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: isSelected ? const Color(0xFFA855F7) : Colors.transparent),
              ),
              child: Text(label, style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionRow(int index, String label) {
    bool isSelected = selectedOption == index;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        children: [
          Radio<int>(
            value: index,
            groupValue: selectedOption,
            activeColor: const Color(0xFFA855F7),
            onChanged: (val) => setState(() => selectedOption = val!),
          ),
          const SizedBox(width: 8),
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: const Color(0xFFA855F7),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
                child: Text(label,
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold))),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: isSelected ? Colors.white : const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: isSelected
                        ? const Color(0xFFA855F7)
                        : Colors.transparent),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: optionControllers[index],
                      decoration: const InputDecoration(border: InputBorder.none),
                      style: TextStyle(
                          color: isSelected ? Colors.black : Colors.grey.shade600,
                          fontSize: 14),
                    ),
                  ),
                  if (isSelected)
                    const Text('Correct Answer',
                        style: TextStyle(
                            color: Color(0xFFA855F7),
                            fontSize: 12,
                            fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
