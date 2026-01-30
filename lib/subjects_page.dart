import 'package:flutter/material.dart';

class SubjectsPage extends StatelessWidget {
  const SubjectsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final subjects = [
      {"name": "Cloud Computing", "color": Colors.blue},
      {"name": "Entrepreneurship", "color": Colors.green},
      {"name": "Digital Economy", "color": Colors.purple},
      {"name": "Business Intelligence", "color": Colors.orange},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Current Semester Subjects"),
        backgroundColor: Colors.blue,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: subjects.length,
        itemBuilder: (context, index) {
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: subjects[index]["color"] as Color,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              subjects[index]["name"] as String,
              style: const TextStyle(color: Colors.white, fontSize: 16),
            ),
          );
        },
      ),
    );
  }
}
