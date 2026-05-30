import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:app/src/features/payments/entitlement_controller.dart';

class NotesModuleScreen extends ConsumerWidget {
  const NotesModuleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unlocked = ref.watch(paidNotesUnlockedProvider).valueOrNull ?? false;

    return Scaffold(
      appBar: AppBar(title: const Text('Notes')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Select language', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            _LangTile(
              title: 'English',
              isPaid: true,
              unlocked: unlocked,
              onTap: () => context.go('/home/document/notes/en'),
            ),
            _LangTile(
              title: 'Hindi',
              isPaid: false,
              unlocked: unlocked,
              onTap: () => context.go('/home/document/notes/hi'),
            ),
            _LangTile(
              title: 'Marathi',
              isPaid: false,
              unlocked: unlocked,
              onTap: () => context.go('/home/document/notes/mr'),
            ),
            const SizedBox(height: 16),
            const Text('Subject → Paper 1/2 → Chapter → Notes/Charts/MCQ',
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _LangTile extends StatelessWidget {
  const _LangTile({
    required this.title,
    required this.isPaid,
    required this.unlocked,
    required this.onTap,
  });

  final String title;
  final bool isPaid;
  final bool unlocked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final canOpen = !isPaid || unlocked;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(isPaid ? Icons.lock : Icons.language),
        title: Text(title),
        subtitle: Text(isPaid ? 'Paid' : 'Free'),
        trailing: Icon(canOpen ? Icons.chevron_right : Icons.lock_outline),
        onTap: () {
          if (!canOpen) {
            context.go('/home/paywall');
            return;
          }
          onTap();
        },
      ),
    );
  }
}

