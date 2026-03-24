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

    try {
      _programs = await _adminService.getProgramTypes();
    } catch (e) {
      debugPrint("Error loading program types: $e");
    }

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _onProgramChanged(String? val) async {
    if (val == null) return;

    setState(() {
      selectedProgramId = val;
      selectedClassId = null;
      selectedSubjectId = null;
      _classes = [];
      _subjects = [];
      _banks = [];
      _isLoading = true;
    });

    try {
      final allClasses = await _adminService.getClasses();

      if (!mounted) return;

      setState(() {
        _classes = allClasses.where((c) => c.programTypeId == val).toList();
        _isLoading = false;
      });
    } catch (e) {
      debugPrint("Error loading classes: $e");
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _onClassChanged(String? val) async {
    if (val == null) return;

    setState(() {
      selectedClassId = val;
      selectedSubjectId = null;
      _subjects = [];
      _banks = [];
      _isLoading = true;
    });

    try {
      final allSubjects = await _adminService.getSubjects();

      if (!mounted) return;

      setState(() {
        _subjects = allSubjects.where((s) => s.classId == val).toList();
        _isLoading = false;
      });
    } catch (e) {
      debugPrint("Error loading subjects: $e");
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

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

    try {
      final allBanks = await _adminService.getQuestionBanks();

      if (!mounted) return;

      setState(() {
        _banks = allBanks.where((b) => b.subjectId == selectedSubjectId).toList();
        _isLoading = false;
      });
    } catch (e) {
      debugPrint("Error loading question banks: $e");
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showAddEditDialog({QuestionBank? bank}) {
    if (selectedSubjectId == null ||
        selectedClassId == null ||
        selectedProgramId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select Program, Class, and Subject first."),
        ),
      );
      return;
    }

    final titleController = TextEditingController(text: bank?.title ?? "");
    final instController = TextEditingController(text: bank?.institution ?? "");
    final boardController = TextEditingController(text: bank?.board ?? "");
    final yearController = TextEditingController(text: bank?.year ?? "");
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
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;

              final programName =
                  _programs.firstWhere((p) => p.id == selectedProgramId!).name;
              final className =
                  _classes.firstWhere((c) => c.id == selectedClassId!).name;
              final subjectName =
                  _subjects.firstWhere((s) => s.id == selectedSubjectId!).name;

              final newBank = QuestionBank(
                id: bank?.id ??
                    DateTime.now().millisecondsSinceEpoch.toString(),
                title: titleController.text.trim(),
                year: yearController.text.trim(),
                institution: instController.text.trim(),
                board: boardController.text.trim(),
                description: bank?.description ?? "",
                status: bank?.status ?? 'Active',

                // display names
                programType: programName,
                classGrade: className,
                subject: subjectName,

                // foreign keys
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

              if (mounted) {
                Navigator.pop(context);
                _loadBanks();
              }
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  Widget _buildField(
      TextEditingController ctrl,
      String label,
      bool req,
      ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: ctrl,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: (v) {
          if (req && (v == null || v.trim().isEmpty)) {
            return "Required";
          }
          return null;
        },
      ),
    );
  }

  Widget _buildDropdown(
      String hint,
      List<DropdownMenuItem<String>> items,
      String? value,
      void Function(String?)? onChange,
      ) {
    return DropdownButtonFormField<String>(
      value: items.any((item) => item.value == value) ? value : null,
      hint: Text(hint),
      isExpanded: true,
      disabledHint: Text(
        "Select previous step first",
        style: TextStyle(color: Colors.grey.shade400),
      ),
      items: items,
      onChanged: onChange,
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Widget _buildBankCard(QuestionBank bank) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    bank.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit_outlined, size: 20),
                  onPressed: () => _showAddEditDialog(bank: bank),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              "${bank.institution} • ${bank.year}",
              style: const TextStyle(color: Colors.grey),
            ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  bank.status,
                  style: TextStyle(
                    color: bank.status == 'Active' ? Colors.green : Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          ManageQuestionsPage(bank: bank, user: widget.user),
                    ),
                  ),
                  icon: const Icon(Icons.list_alt_rounded, size: 18),
                  label: const Text("Manage Questions"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFA855F7),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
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
                  "Program Type",
                  _programs
                      .map(
                        (e) => DropdownMenuItem<String>(
                      value: e.id,
                      child: Text(e.name),
                    ),
                  )
                      .toList(),
                  selectedProgramId,
                  _onProgramChanged,
                ),
                const SizedBox(height: 8),
                _buildDropdown(
                  "Class",
                  _classes
                      .map(
                        (e) => DropdownMenuItem<String>(
                      value: e.id,
                      child: Text(e.name),
                    ),
                  )
                      .toList(),
                  selectedClassId,
                  selectedProgramId == null ? null : _onClassChanged,
                ),
                const SizedBox(height: 8),
                _buildDropdown(
                  "Subject",
                  _subjects
                      .map(
                        (e) => DropdownMenuItem<String>(
                      value: e.id,
                      child: Text(e.name),
                    ),
                  )
                      .toList(),
                  selectedSubjectId,
                  selectedClassId == null ? null : _onSubjectChanged,
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _banks.isEmpty
                ? const Center(
              child: Text(
                "No Question Banks found. Select filters above.",
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _banks.length,
              itemBuilder: (context, index) {
                final bank = _banks[index];
                return _buildBankCard(bank);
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
}