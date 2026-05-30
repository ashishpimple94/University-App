import 'package:flutter/material.dart';

class AiScreen extends StatelessWidget {
  const AiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AI Features')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: const [
            Card(
              child: ListTile(
                leading: Icon(Icons.quiz),
                title: Text('Generate MCQ from notes'),
                subtitle: Text('Stub (connect AI later)'),
              ),
            ),
            SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: Icon(Icons.auto_graph),
                title: Text('Generate charts / diagrams'),
                subtitle: Text('Stub (connect AI later)'),
              ),
            ),
            SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: Icon(Icons.bolt),
                title: Text('Quick revision points'),
                subtitle: Text('Stub (connect AI later)'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

