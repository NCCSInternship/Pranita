import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../models/admin_models.dart';
import '../../services/admin_service.dart';
import 'add_exercise_questions_page.dart';

class CreateExercisePage extends StatefulWidget {
  final UserModel user;
  const CreateExercisePage({super.key, required this.user});

  @override
  State<CreateExercisePage> createState() => _CreateExercisePageState();
}

class _CreateExercisePageState extends State<CreateExercisePage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _questionCountController = TextEditingController(text: "5");
  
  final AdminService _adminService = AdminService();
  
  List<ProgramType> _programs = [];
  List<ClassModel> _classes = [];
  List<Subject> _subjects = [];
  
  String? _selectedProgramId;
  String? _selectedClassId;
  String? _selectedSubjectId;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final programs = await _adminService.getProgramTypes();
      final classes = await _adminService.getClasses();
      final subjects = await _adminService.getSubjects();
      
      setState(() {
        _programs = programs;
        _classes = classes;
        _subjects = subjects;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredClasses = _selectedProgramId == null
        ? <ClassModel>[]
        : _classes.where((c) => c.programTypeId == _selectedProgramId).toList();

    final filteredSubjects = _selectedClassId == null
        ? <Subject>[]
        : _subjects.where((s) => s.classId == _selectedClassId).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF3F0FF),
      appBar: AppBar(
        title: const Text('Create New Exercise', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: const Color(0xFF673AB7),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle('Basic Information'),
                  const SizedBox(height: 16),
                  _buildTextField(
                    label: 'Exercise Title',
                    controller: _titleController,
                    hint: 'e.g., Midterm Practice - Algebra',
                    validator: (v) => v!.isEmpty ? 'Enter title' : null,
                  ),
                  const SizedBox(height: 20),
                  _buildDropdown<String>(
                    label: 'Program Type',
                    value: _selectedProgramId,
                    items: _programs.map((p) => DropdownMenuItem(value: p.id, child: Text(p.name))).toList(),
                    onChanged: (val) {
                      setState(() {
                        _selectedProgramId = val;
                        _selectedClassId = null;
                        _selectedSubjectId = null;
                      });
                    },
                  ),
                  const SizedBox(height: 20),
                  _buildDropdown<String>(
                    label: 'Class / Level',
                    value: _selectedClassId,
                    items: filteredClasses.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(),
                    onChanged: (val) {
                      setState(() {
                        _selectedClassId = val;
                        _selectedSubjectId = null;
                      });
                    },
                  ),
                  const SizedBox(height: 20),
                  _buildDropdown<String>(
                    label: 'Subject',
                    value: _selectedSubjectId,
                    items: filteredSubjects.map((s) => DropdownMenuItem(value: s.id, child: Text(s.name))).toList(),
                    onChanged: (val) {
                      setState(() => _selectedSubjectId = val);
                    },
                  ),
                  const SizedBox(height: 20),
                  _buildTextField(
                    label: 'Number of Questions',
                    controller: _questionCountController,
                    hint: 'Enter count (1-50)',
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      if (v!.isEmpty) return 'Enter count';
                      final n = int.tryParse(v);
                      if (n == null || n <= 0) return 'Enter valid number';
                      return null;
                    },
                  ),
                  const SizedBox(height: 40),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _onNext,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF673AB7),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 4,
                      ),
                      child: const Text(
                        'Next: Add Questions',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
    );
  }

  void _onNext() {
    if (_formKey.currentState!.validate()) {
      if (_selectedSubjectId == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select a subject')));
        return;
      }
      
      final questionCount = int.parse(_questionCountController.text);
      
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AddExerciseQuestionsPage(
            title: _titleController.text,
            subjectId: _selectedSubjectId!,
            questionCount: questionCount,
            user: widget.user,
          ),
        ),
      );
    }
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF311B92)),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    String? hint,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF4A148C))),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFD1C4E9))),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFD1C4E9))),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF673AB7), width: 2)),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown<T>({
    required String label,
    required T? value,
    required List<DropdownMenuItem<T>> items,
    required void Function(T?) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF4A148C))),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFD1C4E9)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: value,
              isExpanded: true,
              hint: Text('Select $label'),
              items: items,
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}
