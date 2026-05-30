import 'package:app/src/features/document/doc_controller.dart';
import 'package:app/src/features/document/doc_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ChapterDetailScreen extends ConsumerWidget {
  const ChapterDetailScreen({
    super.key,
    required this.lang,
    required this.subjectId,
    required this.paperId,
    required this.chapterId,
  });

  final DocLanguage lang;
  final String subjectId;
  final String paperId;
  final String chapterId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subjectsAsync = ref.watch(docSubjectsProvider(lang));

    return Scaffold(
      appBar: AppBar(title: const Text('Chapter')),
      body: SafeArea(
        child: subjectsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
          data: (subjects) {
            final subject = subjects.where((s) => s.id == subjectId).firstOrNull;
            if (subject == null) return const Center(child: Text('Subject not found'));
            final paper = subject.papers.where((p) => p.id == paperId).firstOrNull;
            if (paper == null) return const Center(child: Text('Paper not found'));
            final ch = paper.chapters.where((c) => c.id == chapterId).firstOrNull;
            if (ch == null) return const Center(child: Text('Chapter not found'));

            return DefaultTabController(
              length: 3,
              child: Column(
                children: [
                  Material(
                    color: Theme.of(context).colorScheme.surface,
                    child: TabBar(
                      tabs: const [
                        Tab(text: 'Notes'),
                        Tab(text: 'Charts/Tricks'),
                        Tab(text: 'MCQ'),
                      ],
                    ),
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        _TextPane(title: ch.name, body: ch.notes),
                        _TextPane(title: ch.name, body: ch.chartsAndTricks),
                        _McqPane(mcqSeed: ch.mcqSeed),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _TextPane extends StatelessWidget {
  const _TextPane({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        Text(body),
      ],
    );
  }
}

class _McqPane extends StatelessWidget {
  const _McqPane({required this.mcqSeed});

  final List<String> mcqSeed;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: ListTile(
            leading: const Icon(Icons.quiz),
            title: const Text('Start MCQ'),
            subtitle: Text('Sets: ${mcqSeed.join(', ')}'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.go('/home/document/test/qz1'),
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Next: chapter-wise MCQ sets + AI-generated MCQ.',
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

extension<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}

