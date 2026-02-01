import 'package:flutter/material.dart';
import '../../models/admin_models.dart';
import '../../models/user_model.dart';
import '../../services/admin_service.dart';

class AddEditQuestionPage extends StatefulWidget {
  final QuestionBank bank;
  final UserModel user;
  final Question? question;

  const AddEditQuestionPage({super.key, required this.bank, required this.user, this.question});

  @override
  State<AddEditQuestionPage> createState() => _AddEditQuestionPageState();
}

class _AddEditQuestionPageState extends State<AddEditQuestionPage> {
  final AdminService _adminService = AdminService();
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _textController;
  late TextEditingController _marksController;
  late TextEditingController _explanationController;
  late TextEditingController _hintController;
  late TextEditingController _subjectiveAnswerController;
  
  String _questionType = 'MCQ'; // MCQ or Subjective
  String _difficulty = 'Medium';
  List<MCQOption> _options = [];

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(text: widget.question?.text);
    _marksController = TextEditingController(text: widget.question?.marks.toString() ?? "1.0");
    _explanationController = TextEditingController(text: widget.question?.explanation);
    _hintController = TextEditingController(text: widget.question?.hint);
    _subjectiveAnswerController = TextEditingController(
      text: widget.question?.type == 'Subjective' ? widget.question?.explanation : ""
    );
    
    _questionType = widget.question?.type ?? 'MCQ';
    _difficulty = widget.question?.difficulty ?? 'Medium';

    if (widget.question != null && widget.question!.type == 'MCQ') {
      _options = List.from(widget.question!.options);
    } else {
      _resetOptions();
    }
  }

  void _resetOptions() {
    _options = [
      MCQOption(id: '1', text: '', isCorrect: true, orderCode: '1', status: 'Active'),
      MCQOption(id: '2', text: '', isCorrect: false, orderCode: '2', status: 'Active'),
      MCQOption(id: '3', text: '', isCorrect: false, orderCode: '3', status: 'Active'),
      MCQOption(id: '4', text: '', isCorrect: false, orderCode: '4', status: 'Active'),
    ];
  }

  @override
  void dispose() {
    _textController.dispose();
    _marksController.dispose();
    _explanationController.dispose();
    _hintController.dispose();
    _subjectiveAnswerController.dispose();
    super.dispose();
  }

  void _save() async {
    if (!_formKey.currentState!.validate()) return;

    if (_questionType == 'MCQ') {
      bool hasCorrect = _options.any((o) => o.isCorrect);
      if (!hasCorrect) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select at least one correct option')),
        );
        return;
      }
    }

    final q = Question(
      id: widget.question?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      type: _questionType,
      text: _textController.text,
      marks: double.tryParse(_marksController.text) ?? 1.0,
      difficulty: _difficulty,
      explanation: _questionType == 'Subjective' 
          ? _subjectiveAnswerController.text 
          : _explanationController.text,
      hint: _hintController.text,
      status: 'Active',
      questionBankId: widget.bank.id,
      subjectId: widget.bank.subjectId,
      classId: widget.bank.classId,
      createdBy: widget.question?.createdBy ?? widget.user.name,
      updatedBy: widget.user.name,
      options: _questionType == 'MCQ' ? _options : [],
    );

    if (widget.question == null) {
      await _adminService.addQuestion(q);
    } else {
      await _adminService.updateQuestion(q);
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(widget.question == null ? "Add Question" : "Edit Question"),
        backgroundColor: const Color(0xFFA855F7),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Question Type", style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _questionType,
                items: ['MCQ', 'Subjective'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                onChanged: (v) {
                  setState(() {
                    _questionType = v!;
                    if (_questionType == 'MCQ' && _options.isEmpty) {
                      _resetOptions();
                    }
                  });
                },
                decoration: const InputDecoration(border: OutlineInputBorder()),
              ),
              const SizedBox(height: 20),
              const Text("Question Text", style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _textController,
                maxLines: 3,
                decoration: const InputDecoration(border: OutlineInputBorder(), hintText: "Enter question content"),
                validator: (v) => (v == null || v.isEmpty) ? "Required" : null,
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Marks", style: TextStyle(fontWeight: FontWeight.bold)),
                        TextFormField(
                          controller: _marksController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(border: OutlineInputBorder()),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Difficulty", style: TextStyle(fontWeight: FontWeight.bold)),
                        DropdownButtonFormField<String>(
                          value: _difficulty,
                          items: ['Easy', 'Medium', 'Hard'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                          onChanged: (v) => setState(() => _difficulty = v!),
                          decoration: const InputDecoration(border: OutlineInputBorder()),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              
              if (_questionType == 'MCQ') ...[
                const Text("Options (Mark the correct answer(s))", style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                ..._options.asMap().entries.map((entry) {
                  int idx = entry.key;
                  MCQOption opt = entry.value;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: [
                        Checkbox(
                          value: opt.isCorrect,
                          activeColor: const Color(0xFFA855F7),
                          onChanged: (val) {
                            setState(() {
                              _options[idx] = MCQOption(
                                id: opt.id,
                                text: opt.text,
                                isCorrect: val!,
                                orderCode: opt.orderCode,
                                status: opt.status,
                              );
                            });
                          },
                        ),
                        Expanded(
                          child: TextFormField(
                            initialValue: opt.text,
                            onChanged: (v) {
                              _options[idx] = MCQOption(
                                id: opt.id,
                                text: v,
                                isCorrect: opt.isCorrect,
                                orderCode: opt.orderCode,
                                status: opt.status,
                              );
                            },
                            decoration: InputDecoration(
                              hintText: "Option ${idx + 1}",
                              border: const OutlineInputBorder(),
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
                          onPressed: () {
                            if (_options.length > 2) {
                              setState(() => _options.removeAt(idx));
                            }
                          },
                        )
                      ],
                    ),
                  );
                }),
                TextButton.icon(
                  onPressed: () {
                    setState(() {
                      _options.add(MCQOption(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        text: '',
                        isCorrect: false,
                        orderCode: (_options.length + 1).toString(),
                        status: 'Active',
                      ));
                    });
                  },
                  icon: const Icon(Icons.add, color: Color(0xFFA855F7)),
                  label: const Text("Add Option", style: TextStyle(color: Color(0xFFA855F7))),
                ),
              ] else ...[
                const Text("Model Answer (Subjective)", style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _subjectiveAnswerController,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: "Enter the expected long-form answer here..."
                  ),
                ),
              ],
              
              const SizedBox(height: 24),
              const Text("Hint (Optional)", style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _hintController,
                decoration: const InputDecoration(border: OutlineInputBorder()),
              ),
              
              const SizedBox(height: 20),
              if (_questionType == 'MCQ') ...[
                const Text("Explanation (Optional)", style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _explanationController,
                  maxLines: 2,
                  decoration: const InputDecoration(border: OutlineInputBorder()),
                ),
              ],
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5))]
        ),
        child: ElevatedButton(
          onPressed: _save,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFA855F7),
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: const Text("Save Question", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
        ),
      ),
    );
  }
}
