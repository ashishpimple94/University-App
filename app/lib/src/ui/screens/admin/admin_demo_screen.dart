import 'package:flutter/material.dart';

class AdminDemoScreen extends StatefulWidget {
  const AdminDemoScreen({super.key});

  @override
  State<AdminDemoScreen> createState() => _AdminDemoScreenState();
}

class _AdminDemoScreenState extends State<AdminDemoScreen> {
  final _pin = TextEditingController();
  bool _unlocked = false;

  static const _demoPin = 'demo123';

  @override
  void dispose() {
    _pin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: _unlocked ? _AdminPanel() : _PinForm(controller: _pin, onSubmit: _tryUnlock),
        ),
      ),
    );
  }

  void _tryUnlock() {
    if (_pin.text.trim() == _demoPin) {
      setState(() => _unlocked = true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid PIN (demo: demo123)')),
      );
    }
  }
}

class _PinForm extends StatelessWidget {
  const _PinForm({required this.controller, required this.onSubmit});

  final TextEditingController controller;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Demo admin gate',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Text(
          'Production: role-based auth + secure APIs. PIN is local-only for this MVP.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: controller,
          obscureText: true,
          decoration: const InputDecoration(
            labelText: 'Admin PIN',
            border: OutlineInputBorder(),
          ),
          onSubmitted: (_) => onSubmit(),
        ),
        const SizedBox(height: 12),
        FilledButton(onPressed: onSubmit, child: const Text('Unlock')),
      ],
    );
  }
}

class _AdminPanel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        Text(
          'Overview',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        const Card(
          child: ListTile(
            leading: Icon(Icons.people_outline),
            title: Text('Users'),
            subtitle: Text('Stub — connect admin API'),
          ),
        ),
        const Card(
          child: ListTile(
            leading: Icon(Icons.payment),
            title: Text('Subscriptions'),
            subtitle: Text('Stub — Play Billing reports'),
          ),
        ),
        const Card(
          child: ListTile(
            leading: Icon(Icons.picture_as_pdf),
            title: Text('PDF assets'),
            subtitle: Text('Stub — CDN / Storage'),
          ),
        ),
        const Card(
          child: ListTile(
            leading: Icon(Icons.quiz_outlined),
            title: Text('Question bank'),
            subtitle: Text('Stub — moderation queue'),
          ),
        ),
      ],
    );
  }
}
