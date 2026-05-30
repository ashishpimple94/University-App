import 'package:app/src/features/document/doc_controller.dart';
import 'package:app/src/features/document/doc_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class NotesChaptersScreen extends ConsumerWidget {
  const NotesChaptersScreen({
    super.key,
    required this.lang,
    required this.subjectId,
    required this.paperId,
  });

  final DocLanguage lang;
  final String subjectId;
  final String paperId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subjectsAsync = ref.watch(docSubjectsProvider(lang));

    return Scaffold(
      appBar: AppBar(title: const Text('Chapters')),
      body: SafeArea(
        child: subjectsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
          data: (subjects) {
            final subject = subjects.where((s) => s.id == subjectId).firstOrNull;
            if (subject == null) return const Center(child: Text('Subject not found'));
            final paper = subject.papers.where((p) => p.id == paperId).firstOrNull;
            if (paper == null) return const Center(child: Text('Paper not found'));

            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: paper.chapters.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final ch = paper.chapters[index];
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.menu_book),
                    title: Text(ch.name),
                    subtitle: const Text('Notes • Charts • MCQ'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      context.go(
                        '/home/document/notes/${_langKey(lang)}/$subjectId/$paperId/${ch.id}',
                      );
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

  String _langKey(DocLanguage l) => switch (l) {
        DocLanguage.english => 'en',
        DocLanguage.hindi => 'hi',
        DocLanguage.marathi => 'mr',
      };
}

extension<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}

