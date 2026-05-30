import 'package:flutter/material.dart';

class SyllabusScreen extends StatelessWidget {
  const SyllabusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Syllabus copy')),
      body: const SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Syllabus module (placeholder)\n\nSubject → Direct syllabus PDF',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}

