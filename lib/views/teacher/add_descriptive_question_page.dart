import 'dart:io';
import 'package:flutter/material.dart';
import '../../models/admin_models.dart';

class DescriptiveQuestion {
  final String id;
  final String text;
  final String? imagePath;

  DescriptiveQuestion({
    required this.id,
    required this.text,
    this.imagePath,
  });
}

class AddDescriptiveQuestionPage extends StatefulWidget {
  final String bankTitle;
  const AddDescriptiveQuestionPage({super.key, required this.bankTitle});

  @override
  State<AddDescriptiveQuestionPage> createState() => _AddDescriptiveQuestionPageState();
}

class _AddDescriptiveQuestionPageState extends State<AddDescriptiveQuestionPage> {
  final List<DescriptiveQuestion> _questions = [];
  final TextEditingController _questionController = TextEditingController();
  // Image selection disabled temporarily until image_picker is added to pubspec.yaml
  String? _selectedImagePath;

  Future<void> _pickImage() async {
    // Simulated image picker logic to avoid compile errors
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Image picker requires 'image_picker' package in pubspec.yaml")),
    );
  }

  void _removeImage() {
    setState(() {
      _selectedImagePath = null;
    });
  }

  void _addQuestion() {
    if (_questionController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter question text")),
      );
      return;
    }

    setState(() {
      _questions.add(DescriptiveQuestion(
        id: (_questions.length + 1).toString(),
        text: _questionController.text.trim(),
        imagePath: _selectedImagePath,
      ));
      _questionController.clear();
      _selectedImagePath = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text("Add Questions to ${widget.bankTitle}"),
        backgroundColor: const Color(0xFFA855F7),
        elevation: 0,
      ),
      body: Column(
        children: [
          // Input Area
          Container(
            padding: const EdgeInsets.all(20),
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Question ${_questions.length + 1}",
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _questionController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: "Type your descriptive question here...",
                    filled: true,
                    fillColor: const Color(0xFFF3F4F6),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                
                // Image Preview / Upload Button
                if (_selectedImagePath != null)
                  Stack(
                    children: [
                      Container(
                        height: 150,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          image: DecorationImage(
                            image: FileImage(File(_selectedImagePath!)),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: GestureDetector(
                          onTap: _removeImage,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                            child: const Icon(Icons.close, color: Colors.white, size: 18),
                          ),
                        ),
                      ),
                    ],
                  )
                else
                  OutlinedButton.icon(
                    onPressed: _pickImage,
                    icon: const Icon(Icons.image_outlined),
                    label: const Text("Attach Image (Optional)"),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFA855F7),
                      side: const BorderSide(color: Color(0xFFA855F7)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _addQuestion,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFA855F7),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text("Save Question", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
          
          // Question List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: _questions.length,
              itemBuilder: (context, index) {
                final q = _questions[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Q${index + 1}. ${q.text}", style: const TextStyle(fontWeight: FontWeight.bold)),
                        if (q.imagePath != null) ...[
                          const SizedBox(height: 12),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(File(q.imagePath!), height: 100, width: double.infinity, fit: BoxFit.cover),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
