import 'package:flutter/material.dart';
import '../../models/admin_models.dart';
import '../../services/admin_service.dart';

class ManagementPage extends StatefulWidget {
  final String type;
  final bool isViewOnly;

  const ManagementPage({
    super.key,
    required this.type,
    this.isViewOnly = false,
  });

  @override
  State<ManagementPage> createState() => _ManagementPageState();
}

class _ManagementPageState extends State<ManagementPage> {
  final AdminService _service = AdminService();
  bool _isLoading = true;
  List<dynamic> _items = [];

  String get title {
    switch (widget.type) {
      case 'program_type':
        return 'Program Types';
      case 'class':
        return 'Classes';
      case 'subject':
        return 'Subjects';
      case 'exercise':
        return 'Exercises';
      case 'question_bank':
        return 'Question Banks';
      case 'exam':
        return 'All Exams';
      default:
        return 'Management';
    }
  }

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    switch (widget.type) {
      case 'program_type':
        _items = await _service.getProgramTypes();
        break;
      case 'class':
        _items = await _service.getClasses();
        break;
      case 'subject':
        _items = await _service.getSubjects();
        break;
      case 'exercise':
        _items = await _service.getExercises();
        break;
      case 'question_bank':
        _items = await _service.getQuestionBanks();
        break;
      case 'exam':
        _items = await _service.getExams();
        break;
    }

    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFA855F7),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _items.isEmpty
          ? Center(child: Text("No $title found."))
          : ListView.builder(
        padding: const EdgeInsets.all(24),
        itemCount: _items.length,
        itemBuilder: (context, index) {
          final item = _items[index];
          String name = "";
          String subtitle = "";
          String status = "Active";

          if (widget.type == 'exam') {
            final exam = item as Exam;
            name = exam.name;
            subtitle = "Status: ${exam.status}";
            status = exam.status;
          }
          else if (widget.type == 'question_bank') {
            final bank = item as QuestionBank;
            name = bank.title;
            subtitle = "${bank.institution} • ${bank.year}";
            status = bank.status;
          }
          else {
            name = item.name;
            status = item.status;
          }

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
                        name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      if (subtitle.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          style: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 13,
                          ),
                        ),
                      ],
                      const SizedBox(height: 4),
                      Text(
                        status,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: (status == "Active" ||
                              status == "Published")
                              ? Colors.green
                              : Colors.red,
                        ),
                      ),
                    ],
                  ),
                ),
                if (!widget.isViewOnly &&
                    widget.type != 'exam' &&
                    widget.type != 'question_bank')
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.edit_outlined,
                          color: Colors.blueGrey,
                          size: 20,
                        ),
                        onPressed: () =>
                            _showAddEditDialog(context, item: item),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.redAccent,
                          size: 20,
                        ),
                        onPressed: () async {
                          await _deleteItem(item.id);
                          _loadData();
                        },
                      ),
                    ],
                  ),
              ],
            ),
          );
        },
      ),
      floatingActionButton:
      (widget.isViewOnly ||
          widget.type == 'exam' ||
          widget.type == 'question_bank')
          ? null
          : FloatingActionButton(
        backgroundColor: const Color(0xFFA855F7),
        onPressed: () => _showAddEditDialog(context),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Future<void> _deleteItem(String id) async {
    switch (widget.type) {
      case 'program_type':
        await _service.deleteProgramType(id);
        break;
      case 'class':
        await _service.deleteClass(id);
        break;
      case 'subject':
        await _service.deleteSubject(id);
        break;
      case 'exercise':
        await _service.deleteExercise(id);
        break;
    }
  }

  void _showAddEditDialog(BuildContext context, {dynamic item}) {
    final bool isEditing = item != null;
    final nameController =
    TextEditingController(text: isEditing ? item.name : "");
    String status = isEditing ? item.status : "Active";

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Text(
              isEditing ? "Edit $title" : "Add New",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: "Name",
                    filled: true,
                    fillColor: const Color(0xFFF1F5F9),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: status,
                  decoration: InputDecoration(
                    labelText: "Status",
                    filled: true,
                    fillColor: const Color(0xFFF1F5F9),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(value: "Active", child: Text("Active")),
                    DropdownMenuItem(value: "Inactive", child: Text("Inactive")),
                  ],
                  onChanged: (v) =>
                      setDialogState(() => status = v ?? "Active"),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  "Cancel",
                  style: TextStyle(color: Colors.blueGrey),
                ),
              ),
              ElevatedButton(
                onPressed: () async {
                  final id = isEditing
                      ? item.id
                      : DateTime.now()
                      .millisecondsSinceEpoch
                      .toString();

                  if (widget.type == 'program_type') {
                    final pt = ProgramType(
                      id: id,
                      name: nameController.text,
                      code: isEditing ? item.code : "",
                      status: status,
                    );
                    isEditing
                        ? await _service.updateProgramType(pt)
                        : await _service.addProgramType(pt);
                  } else if (widget.type == 'class') {
                    final cl = ClassModel(
                      id: id,
                      name: nameController.text,
                      longName: "",
                      shortName: "",
                      orderCode: "",
                      status: status,
                      programTypeId: "1",
                    );
                    isEditing
                        ? await _service.updateClass(cl)
                        : await _service.addClass(cl);
                  } else if (widget.type == 'subject') {
                    final sub = Subject(
                      id: id,
                      name: nameController.text,
                      code: "",
                      orderCode: "",
                      status: status,
                      classId: "1",
                    );
                    isEditing
                        ? await _service.updateSubject(sub)
                        : await _service.addSubject(sub);
                  } else if (widget.type == 'exercise') {
                    final ex = Exercise(
                      id: id,
                      name: nameController.text,
                      orderCode: "",
                      description: "",
                      status: status,
                      subjectId: "1",
                      createdBy: isEditing ? item.createdBy : "admin",
                      updatedBy: isEditing ? "admin" : null,
                    );
                    isEditing
                        ? await _service.updateExercise(ex)
                        : await _service.addExercise(ex);
                  }

                  if (mounted) {
                    _loadData();
                    Navigator.pop(context);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFA855F7),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child:
                const Text("Save", style: TextStyle(color: Colors.white)),
              ),
            ],
          );
        },
      ),
    );
  }
}
