import 'package:flutter/material.dart';

class PyqModuleScreen extends StatelessWidget {
  const PyqModuleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PYQ')),
      body: const SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'PYQ flow (placeholder)\n\n'
              'University → Year → Summer/Winter → PDF',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}

