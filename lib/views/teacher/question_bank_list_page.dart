import 'package:flutter/material.dart';
import '../../models/admin_models.dart';
import '../../models/user_model.dart';
import '../../services/admin_service.dart';
import 'manage_questions_page.dart';

class QuestionBankListPage extends StatefulWidget {
  final UserModel user;
  const QuestionBankListPage({super.key, required this.user});

  @override
  State<QuestionBankListPage> createState() => _QuestionBankListPageState();
}

class _QuestionBankListPageState extends State<QuestionBankListPage> {
  final AdminService _adminService = AdminService();
  
  String? selectedProgramId;
  String? selectedClassId;
  String? selectedSubjectId;

  List<ProgramType> _programs = [];
  List<ClassModel> _classes = [];
  List<Subject> _subjects = [];
  List<QuestionBank> _banks = [];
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

  // Handle Program Selection
  void _onProgramChanged(String? val) async {
    if (val == null) return;
    setState(() {
      selectedProgramId = val;
      selectedClassId = null; // Reset child
      selectedSubjectId = null; // Reset grandchild
      _classes = [];
      _subjects = [];
      _banks = [];
    });
    
    final allClasses = await _adminService.getClasses();
    if (mounted) {
      setState(() {
        _classes = allClasses.where((c) => c.programTypeId == val).toList();
      });
    }
  }

  // Handle Class Selection
  void _onClassChanged(String? val) async {
    if (val == null) return;
    setState(() {
      selectedClassId = val;
      selectedSubjectId = null; // Reset child
      _subjects = [];
      _banks = [];
    });

    final allSubjects = await _adminService.getSubjects();
    if (mounted) {
      setState(() {
        _subjects = allSubjects.where((s) => s.classId == val).toList();
      });
    }
  }

  // Handle Subject Selection
  void _onSubjectChanged(String? val) {
    if (val == null) return;
    setState(() {
      selectedSubjectId = val;
    });
    _loadBanks();
  }

  Future<void> _loadBanks() async {
    if (selectedSubjectId == null) return;
    setState(() => _isLoading = true);
    final allBanks = await _adminService.getQuestionBanks();
    setState(() {
      _banks = allBanks.where((b) => b.subjectId == selectedSubjectId).toList();
      _isLoading = false;
    });
  }

  void _showAddEditDialog({QuestionBank? bank}) {
    if (selectedSubjectId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select Program, Class, and Subject")),
      );
      return;
    }

    final titleController = TextEditingController(text: bank?.title);
    final yearController = TextEditingController(text: bank?.year);
    final instController = TextEditingController(text: bank?.institution);
    final boardController = TextEditingController(text: bank?.board);
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(bank == null ? "Create Question Bank" : "Edit Question Bank"),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildField(titleController, "Title", true),
                _buildField(yearController, "Year", true),
                _buildField(instController, "Institution", true),
                _buildField(boardController, "Board", true),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                final newBank = QuestionBank(
                  id: bank?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
                  title: titleController.text,
                  year: yearController.text,
                  institution: instController.text,
                  board: boardController.text,
                  description: "",
                  status: bank?.status ?? 'Active',
                  programTypeId: selectedProgramId!,
                  classId: selectedClassId!,
                  subjectId: selectedSubjectId!,
                  createdBy: bank?.createdBy ?? widget.user.name,
                );

                if (bank == null) {
                  await _adminService.addQuestionBank(newBank);
                } else {
                  await _adminService.updateQuestionBank(newBank);
                }
                _loadBanks();
                Navigator.pop(context);
              }
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  Widget _buildField(TextEditingController ctrl, String label, bool req) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: ctrl,
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
        validator: (v) => (req && (v == null || v.isEmpty)) ? "Required" : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text("Question Banks"),
        backgroundColor: const Color(0xFFA855F7),
        elevation: 0,
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildDropdown(
                  "Program", 
                  _programs.map((e) => DropdownMenuItem(value: e.id, child: Text(e.name))).toList(), 
                  selectedProgramId, 
                  _onProgramChanged
                ),
                const SizedBox(height: 8),
                _buildDropdown(
                  "Class", 
                  _classes.map((e) => DropdownMenuItem(value: e.id, child: Text(e.name))).toList(), 
                  selectedClassId, 
                  selectedProgramId == null ? null : _onClassChanged
                ),
                const SizedBox(height: 8),
                _buildDropdown(
                  "Subject", 
                  _subjects.map((e) => DropdownMenuItem(value: e.id, child: Text(e.name))).toList(), 
                  selectedSubjectId, 
                  selectedClassId == null ? null : _onSubjectChanged
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _banks.isEmpty
                    ? const Center(child: Text("No Question Banks found. Select filters above."))
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _banks.length,
                        itemBuilder: (context, index) {
                          final bank = _banks[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(bank.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                      ),
                                      IconButton(icon: const Icon(Icons.edit_outlined, size: 20), onPressed: () => _showAddEditDialog(bank: bank)),
                                    ],
                                  ),
                                  Text("${bank.institution} • ${bank.year}", style: const TextStyle(color: Colors.grey)),
                                  const Divider(height: 24),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(bank.status, style: TextStyle(color: bank.status == 'Active' ? Colors.green : Colors.red, fontWeight: FontWeight.bold)),
                                      ElevatedButton.icon(
                                        onPressed: () => Navigator.push(
                                          context,
                                          MaterialPageRoute(builder: (_) => ManageQuestionsPage(bank: bank, user: widget.user)),
                                        ),
                                        icon: const Icon(Icons.list_alt_rounded, size: 18),
                                        label: const Text("Manage Questions"),
                                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFA855F7), foregroundColor: Colors.white),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: selectedSubjectId != null
          ? FloatingActionButton(
              onPressed: () => _showAddEditDialog(),
              backgroundColor: const Color(0xFFA855F7),
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  Widget _buildDropdown(String hint, List<DropdownMenuItem<String>> items, String? val, void Function(String?)? onChange) {
    return DropdownButtonFormField<String>(
      value: val,
      hint: Text(hint),
      disabledHint: Text(hint, style: const TextStyle(color: Colors.grey)),
      items: items.isEmpty ? null : items,
      onChanged: onChange,
      decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 12), border: OutlineInputBorder()),
    );
  }
}
