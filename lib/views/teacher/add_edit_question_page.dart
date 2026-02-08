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
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Question' : 'Add New Question'),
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
                value: _type,
                decoration: const InputDecoration(labelText: 'Question Type'),
                items: const [
                  DropdownMenuItem(value: 'mcq', child: Text('Multiple Choice (MCQ)')),
                  DropdownMenuItem(value: 'descriptive', child: Text('Descriptive')),
                ],
                onChanged: (val) => setState(() => _type = val!),
              ),
              const SizedBox(height: 20),
              TextFormField(
                initialValue: _questionText,
                decoration: const InputDecoration(labelText: 'Question Text', border: OutlineInputBorder()),
                validator: (val) => val!.isEmpty ? 'Please enter the question' : null,
                onSaved: (val) => _questionText = val!,
                maxLines: 3,
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      initialValue: _marks.toString(),
                      decoration: const InputDecoration(labelText: 'Marks', border: OutlineInputBorder()),
                      keyboardType: TextInputType.number,
                      validator: (val) => val!.isEmpty ? 'Enter marks' : null,
                      onSaved: (val) => _marks = double.parse(val!),
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _difficulty,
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
                const SizedBox(height: 24),
                Text('Options', style: theme.textTheme.titleLarge),
                const SizedBox(height: 8),
                ..._buildOptionFields(),
                TextButton.icon(
                  icon: const Icon(Icons.add),
                  label: const Text('Add Option'),
                  onPressed: () => setState(() => _options.add(MCQOption(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        text: '',
                        isCorrect: false,
                        orderCode: '0',
                        status: 'active',
                      ))),
                ),
              ],
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _saveQuestion,
                child: const Text('Save Question'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildOptionFields() {
    return _options.asMap().entries.map((entry) {
      int index = entry.key;
      return Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              Radio<int>(
                value: index,
                groupValue: _correctAnswerIndex,
                onChanged: (val) => setState(() => _correctAnswerIndex = val),
              ),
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
                  decoration: InputDecoration(labelText: 'Option ${index + 1}'),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.redAccent),
                onPressed: () => setState(() => _options.removeAt(index)),
              ),
            ],
          ),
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
