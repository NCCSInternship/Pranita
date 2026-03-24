import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../../models/user_model.dart';
import '../../models/admin_models.dart';
import '../../services/admin_service.dart';

class AddExerciseQuestionsPage extends StatefulWidget {
  final String title;
  final String subjectId;
  final int questionCount;
  final UserModel user;

  const AddExerciseQuestionsPage({
    super.key,
    required this.title,
    required this.subjectId,
    required this.questionCount,
    required this.user,
  });

  @override
  State<AddExerciseQuestionsPage> createState() => _AddExerciseQuestionsPageState();
}

class _AddExerciseQuestionsPageState extends State<AddExerciseQuestionsPage> {
  late List<TextEditingController> _controllers;
  late List<String?> _imagePaths;
  final AdminService _adminService = AdminService();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(
      widget.questionCount,
      (_) => TextEditingController(),
    );
    _imagePaths = List.generate(widget.questionCount, (_) => null);
  }

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _pickImage(int index) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
    );

    if (result != null) {
      setState(() {
        _imagePaths[index] = result.files.single.path;
      });
    }
  }

  void _removeImage(int index) {
    setState(() {
      _imagePaths[index] = null;
    });
  }

  Future<void> _submit() async {
    // Basic validation
    for (int i = 0; i < _controllers.length; i++) {
      if (_controllers[i].text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Please fill in Question ${i + 1}')),
        );
        return;
      }
    }

    setState(() => _isSaving = true);

    try {
      // 1. Create the Exercise
      final newExercise = Exercise(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: widget.title,
        orderCode: '1',
        description: 'Subjective Exercise',
        status: 'Active',
        subjectId: widget.subjectId,
        createdBy: widget.user.name,
      );

      await _adminService.addExercise(newExercise);

      // 2. Create a Question Bank to hold these questions
      final newBank = QuestionBank(
        id: 'ex_bank_${newExercise.id}',
        title: '${widget.title} (Questions)',
        year: DateTime.now().year.toString(),
        programType: 'Exercise',
        classGrade: 'N/A',
        subject: 'Exercise',
        institution: 'N/A',
        board: 'N/A',
        status: 'Active',
        subjectId: widget.subjectId,
        classId: '',
        programTypeId: '',
        createdBy: widget.user.name,
      );

      await _adminService.addQuestionBank(newBank);

      // 3. Add each subjective question to the bank
      for (int i = 0; i < _controllers.length; i++) {
        final q = Question(
          id: '${DateTime.now().microsecondsSinceEpoch}_$i',
          type: 'Subjective',
          text: _controllers[i].text.trim(),
          imageUrl: _imagePaths[i], // In a real app, you'd upload this to a server first
          options: [],
          marks: 5.0,
          difficulty: 'Medium',
          status: 'active',
          questionBankId: newBank.id,
        );
        await _adminService.addQuestion(q);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Exercise and questions saved successfully!'), backgroundColor: Colors.green),
        );
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving exercise: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F0FF),
      appBar: AppBar(
        title: const Text('Add Questions', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: const Color(0xFF673AB7),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: const Color(0xFF673AB7).withOpacity(0.1),
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: Color(0xFF673AB7)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Title: ${widget.title}\nTotal Questions: ${widget.questionCount}',
                    style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF311B92)),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(24),
              itemCount: widget.questionCount,
              itemBuilder: (context, index) {
                return _buildQuestionCard(index);
              },
            ),
          ),
          _buildBottomActions(),
        ],
      ),
    );
  }

  Widget _buildQuestionCard(int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF673AB7).withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: const Color(0xFF673AB7),
                    child: Text('${index + 1}', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 12),
                  const Text('Question Text', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF311B92))),
                ],
              ),
              IconButton(
                onPressed: () => _pickImage(index),
                icon: const Icon(Icons.add_photo_alternate_outlined, color: Color(0xFF673AB7)),
                tooltip: 'Add Image',
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_imagePaths[index] != null) ...[
            Stack(
              children: [
                Container(
                  height: 150,
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    image: DecorationImage(
                      image: FileImage(File(_imagePaths[index]!)),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: GestureDetector(
                    onTap: () => _removeImage(index),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                      child: const Icon(Icons.close, color: Colors.white, size: 16),
                    ),
                  ),
                ),
              ],
            ),
          ],
          TextField(
            controller: _controllers[index],
            maxLines: 4,
            decoration: InputDecoration(
              hintText: 'Enter your descriptive question here...',
              filled: true,
              fillColor: const Color(0xFFF3F0FF).withOpacity(0.5),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
              contentPadding: const EdgeInsets.all(16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActions() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5)),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: _isSaving ? null : () => Navigator.pop(context),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                side: const BorderSide(color: Color(0xFFD1C4E9)),
              ),
              child: const Text('Back', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 2,
            child: ElevatedButton(
              onPressed: _isSaving ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF673AB7),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 4,
              ),
              child: _isSaving
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Text('Submit & Save', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }
}
