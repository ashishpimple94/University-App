import 'package:app/src/features/document/doc_controller.dart';
import 'package:app/src/features/document/doc_models.dart';
import 'package:app/src/features/payments/entitlement_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class NotesSubjectsScreen extends ConsumerWidget {
  const NotesSubjectsScreen({super.key, required this.lang});

  final DocLanguage lang;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subjectsAsync = ref.watch(docSubjectsProvider(lang));
    final unlocked = ref.watch(paidNotesUnlockedProvider).valueOrNull ?? false;

    return Scaffold(
      appBar: AppBar(title: Text('${_langLabel(lang)} Subjects')),
      body: SafeArea(
        child: subjectsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
          data: (subjects) {
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: subjects.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final s = subjects[index];
                final canOpen = !s.isPaid || unlocked;
                return Card(
                  child: ListTile(
                    leading: Icon(s.isPaid ? Icons.lock : Icons.book),
                    title: Text(s.name),
                    subtitle: Text(s.isPaid ? 'Paid subject' : 'Free subject'),
                    trailing:
                        Icon(canOpen ? Icons.chevron_right : Icons.lock_outline),
                    onTap: () {
                      if (!canOpen) {
                        context.go('/home/paywall');
                        return;
                      }
                      context.go('/home/document/notes/${_langKey(lang)}/${s.id}');
                    },
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  String _langLabel(DocLanguage l) => switch (l) {
        DocLanguage.english => 'English',
        DocLanguage.hindi => 'Hindi',
        DocLanguage.marathi => 'Marathi',
      };

  String _langKey(DocLanguage l) => switch (l) {
        DocLanguage.english => 'en',
        DocLanguage.hindi => 'hi',
        DocLanguage.marathi => 'mr',
      };
}

