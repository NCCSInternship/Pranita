import 'package:flutter/material.dart';
import '../../models/admin_models.dart';
import '../../services/admin_service.dart';

class ExerciseQuestionBankPage extends StatefulWidget {
  const ExerciseQuestionBankPage({super.key});

  @override
  State<ExerciseQuestionBankPage> createState() => _ExerciseQuestionBankPageState();
}

class _ExerciseQuestionBankPageState extends State<ExerciseQuestionBankPage> {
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
        const SnackBar(content: Text("Please select a Program, Class, and Subject first")),
      );
      return;
    }

    final titleController = TextEditingController(text: bank?.title);
    final yearController = TextEditingController(text: bank?.year);
    final institutionController = TextEditingController(text: bank?.institution);
    final boardController = TextEditingController(text: bank?.board);
    final descController = TextEditingController(text: bank?.description);
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(bank == null ? "Add Question Bank" : "Edit Question Bank"),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildField(titleController, "Title", true),
                _buildField(yearController, "Year", true),
                _buildField(institutionController, "Institution", true),
                _buildField(boardController, "Board", true),
                _buildField(descController, "Description", false),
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
                  institution: institutionController.text,
                  board: boardController.text,
                  description: descController.text,
                  status: bank?.status ?? 'Active',
                  programTypeId: selectedProgramId!,
                  classId: selectedClassId!,
                  subjectId: selectedSubjectId!,
                  createdBy: bank?.createdBy ?? 'admin',
                );

                try {
                  if (bank == null) {
                    await _adminService.addQuestionBank(newBank);
                  } else {
                    await _adminService.updateQuestionBank(newBank);
                  }
                  if (!mounted) return;
                  _loadBanks();
                  Navigator.pop(context);
                } catch (e) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
                }
              }
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  Widget _buildField(TextEditingController ctrl, String label, bool required) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: ctrl,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: const Color(0xFFF1F5F9),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        ),
        validator: (v) => (required && (v == null || v.isEmpty)) ? "Required" : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Exercise / Question Bank"),
        backgroundColor: const Color(0xFFA855F7),
        iconTheme: const IconThemeData(color: Colors.white70),
        titleTextStyle: const TextStyle(color: Colors.white70, fontSize: 18, fontWeight: FontWeight.bold),
        elevation: 0,
      ),
      body: Column(
        children: [
          // Hierarchy Selectors
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              children: [
                _buildDropdown("Select Program Type", _programs.map((e) => DropdownMenuItem(value: e.id, child: Text(e.name))).toList(), selectedProgramId, (val) async {
                  setState(() {
                    selectedProgramId = val;
                    selectedClassId = null;
                    selectedSubjectId = null;
                    _banks = [];
                  });
                  final classes = await _adminService.getClasses();
                  setState(() => _classes = classes.where((c) => c.programTypeId == val).toList());
                }),
                _buildDropdown("Select Class", _classes.map((e) => DropdownMenuItem(value: e.id, child: Text(e.name))).toList(), selectedClassId, (val) async {
                  setState(() {
                    selectedClassId = val;
                    selectedSubjectId = null;
                    _banks = [];
                  });
                  final subjects = await _adminService.getSubjects();
                  setState(() => _subjects = subjects.where((s) => s.classId == val).toList());
                }),
                _buildDropdown("Select Subject", _subjects.map((e) => DropdownMenuItem(value: e.id, child: Text(e.name))).toList(), selectedSubjectId, (val) {
                  setState(() => selectedSubjectId = val);
                  _loadBanks();
                }),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : selectedSubjectId == null 
                  ? const Center(child: Text("Please select a subject to view Question Banks"))
                  : _banks.isEmpty
                    ? const Center(child: Text("No Question Banks found for this subject"))
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _banks.length,
                        itemBuilder: (context, index) {
                          final bank = _banks[index];
                          return Card(
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade100)),
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                              title: Text(bank.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text("${bank.institution} • ${bank.year}"),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Switch(
                                    value: bank.status == 'Active',
                                    activeColor: const Color(0xFFA855F7),
                                    onChanged: (v) async {
                                      await _adminService.toggleQuestionBankStatus(bank.id);
                                      _loadBanks();
                                    },
                                  ),
                                  IconButton(icon: const Icon(Icons.edit_outlined, color: Colors.blueGrey), onPressed: () => _showAddEditDialog(bank: bank)),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                                    onPressed: () async {
                                      await _adminService.deleteQuestionBank(bank.id);
                                      _loadBanks();
                                    },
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
      floatingActionButton: selectedSubjectId != null ? FloatingActionButton(
        backgroundColor: const Color(0xFFA855F7),
        onPressed: () => _showAddEditDialog(),
        child: const Icon(Icons.add, color: Colors.white),
      ) : null,
    );
  }

  Widget _buildDropdown(String hint, List<DropdownMenuItem<String>> items, String? value, Function(String?) onChanged) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: DropdownButtonFormField<String>(
        value: value,
        hint: Text(hint, style: const TextStyle(color: Colors.grey, fontSize: 14)),
        decoration: const InputDecoration(
          enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.grey)),
          focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.grey)),
        ),
        items: items,
        onChanged: onChanged,
      ),
    );
  }
}
