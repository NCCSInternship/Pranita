import 'package:flutter/material.dart';
import '../../models/admin_models.dart';
import '../../models/mcq_option_model.dart';
import '../../models/user_model.dart';
import '../../services/admin_service.dart';

class AddEditQuestionPage extends StatefulWidget {
  final QuestionBank bank;
  final UserModel user;
  final Question? question;

  const AddEditQuestionPage({
    super.key,
    required this.bank,
    required this.user,
    this.question,
  });

  @override
  State<AddEditQuestionPage> createState() => _AddEditQuestionPageState();
}

class _AddEditQuestionPageState extends State<AddEditQuestionPage> {
  final _formKey = GlobalKey<FormState>();
  final AdminService _adminService = AdminService();

  late String _questionText;
  late String _difficulty;
  late double _marks;
  late String _type;
  String? _imageUrl;
  List<MCQOption> _options = [];
  int? _correctAnswerIndex;

  bool get _isEditing => widget.question != null;

  @override
  void initState() {
    super.initState();
    _type = widget.question?.type ?? 'mcq';
    _questionText = widget.question?.text ?? '';
    _difficulty = widget.question?.difficulty ?? 'Easy';
    _marks = widget.question?.marks ?? 1.0;
    _imageUrl = widget.question?.imageUrl;
    if (_isEditing) {
      _options = List<MCQOption>.from(widget.question!.options);
      _correctAnswerIndex = _options.indexWhere((opt) => opt.isCorrect);
      if (_correctAnswerIndex == -1) _correctAnswerIndex = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Question' : 'Add New Question'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Question Type Dropdown
              DropdownButtonFormField<String>(
                initialValue: _type,
                decoration: const InputDecoration(labelText: 'Question Type', border: OutlineInputBorder()),
                items: const [
                  DropdownMenuItem(value: 'mcq', child: Text('Multiple Choice (MCQ)')),
                  DropdownMenuItem(value: 'descriptive', child: Text('Descriptive')),
                ],
                onChanged: (val) => setState(() {
                   _type = val!;
                   if (_type == 'descriptive') _options = [];
                }),
              ),
              const SizedBox(height: 20),
              TextFormField(
                initialValue: _questionText,
                decoration: const InputDecoration(labelText: 'Question Text', border: OutlineInputBorder()),
                validator: (val) => val!.isEmpty ? 'Please enter the question' : null,
                onSaved: (val) => _questionText = val!,
                maxLines: 3,
              ),
              const SizedBox(height: 16),

              // Image URL Field
              TextFormField(
                initialValue: _imageUrl,
                decoration: const InputDecoration(
                  labelText: 'Image URL (Optional)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.image_outlined),
                  hintText: 'https://example.com/image.jpg',
                ),
                onSaved: (val) => _imageUrl = (val != null && val.isNotEmpty) ? val : null,
                onChanged: (val) => setState(() => _imageUrl = val),
              ),

              if (_imageUrl != null && _imageUrl!.isNotEmpty) ...[
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    _imageUrl!,
                    height: 150,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      height: 150,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Center(child: Text("Invalid Image URL")),
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      initialValue: _marks.toString(),
                      decoration: const InputDecoration(labelText: 'Marks', border: OutlineInputBorder()),
                      keyboardType: TextInputType.number,
                      validator: (val) => val!.isEmpty ? 'Enter marks' : null,
                      onSaved: (val) => _marks = double.tryParse(val!) ?? 1.0,
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _difficulty,
                      decoration: const InputDecoration(labelText: 'Difficulty', border: OutlineInputBorder()),
                      items: const ['Easy', 'Medium', 'Hard']
                          .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                          .toList(),
                      onChanged: (val) => setState(() => _difficulty = val!),
                    ),
                  ),
                ],
              ),
              if (_type == 'mcq') ...[
                const SizedBox(height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Options', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                    Text('Select Correct', style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                  ],
                ),
                const SizedBox(height: 12),
                ..._buildOptionFields(),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  icon: const Icon(Icons.add),
                  label: const Text('Add Option'),
                  onPressed: () => setState(() => _options.add(MCQOption(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        text: '',
                        isCorrect: false,
                        orderCode: '0',
                        status: 'active',
                      ))),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
              const SizedBox(height: 40),
              ElevatedButton(
                onPressed: _saveQuestion,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFA855F7),
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                child: Text(
                  _isEditing ? 'Update Question' : 'Save Question',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildOptionFields() {
    return _options.asMap().entries.map((entry) {
      int index = entry.key;
      bool isCorrect = _correctAnswerIndex == index;
      return Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isCorrect ? const Color(0xFFF3E8FF) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isCorrect ? const Color(0xFFA855F7) : Colors.grey.shade200),
        ),
        child: Row(
          children: [
            // Use a GestureDetector instead of Radio to bypass deprecation while maintaining behavior
            GestureDetector(
              onTap: () => setState(() => _correctAnswerIndex = index),
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isCorrect ? const Color(0xFFA855F7) : Colors.grey.shade400,
                    width: 2,
                  ),
                  color: isCorrect ? const Color(0xFFA855F7) : Colors.transparent,
                ),
                child: isCorrect ? const Icon(Icons.check, size: 16, color: Colors.white) : null,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: TextFormField(
                initialValue: _options[index].text,
                onChanged: (val) {
                  _options[index] = MCQOption(
                    id: _options[index].id,
                    text: val,
                    isCorrect: _options[index].isCorrect,
                    orderCode: _options[index].orderCode,
                    status: _options[index].status,
                  );
                },
                decoration: const InputDecoration(
                  hintText: 'Enter option text',
                  border: InputBorder.none,
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.remove_circle_outline, color: Colors.redAccent),
              onPressed: () => setState(() => _options.removeAt(index)),
            ),
          ],
        ),
      );
    }).toList();
  }

  void _saveQuestion() async {
    if (!_formKey.currentState!.validate()) return;

    _formKey.currentState!.save();

    List<MCQOption> finalOptions = [];
    if (_type == 'mcq') {
      if (_options.length < 2) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('MCQ must have at least 2 options.')));
        return;
      }
      if (_correctAnswerIndex == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select the correct answer.')));
        return;
      }
      for (int i = 0; i < _options.length; i++) {
        finalOptions.add(MCQOption(
          id: _options[i].id,
          text: _options[i].text,
          isCorrect: (i == _correctAnswerIndex),
          orderCode: i.toString(),
          status: 'active',
        ));
      }
    }

    final newQuestion = Question(
      id: widget.question?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      type: _type,
      text: _questionText,
      imageUrl: _imageUrl,
      options: finalOptions,
      marks: _marks,
      difficulty: _difficulty,
      status: 'active',
      questionBankId: widget.bank.id,
      subjectId: widget.bank.subjectId,
      classId: widget.bank.classId,
      createdBy: widget.user.email,
      updatedBy: _isEditing ? widget.user.email : null,
    );

    if (_isEditing) {
      await _adminService.updateQuestion(newQuestion);
    } else {
      await _adminService.addQuestion(newQuestion);
    }

    if (mounted) {
      Navigator.pop(context);
    }
  }
}
