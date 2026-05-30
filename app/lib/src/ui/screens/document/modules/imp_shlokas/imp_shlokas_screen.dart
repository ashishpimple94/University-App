import 'package:flutter/material.dart';

class ImpShlokasScreen extends StatelessWidget {
  const ImpShlokasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('IMP shlokas')),
      body: const SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'IMP shlokas module (placeholder)\n\nSubject → shloka list',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}

