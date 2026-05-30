import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../features/quiz/quiz_controller.dart';

class QuizListScreen extends ConsumerWidget {
  const QuizListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quizAsync = ref.watch(quizListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Tests / MCQ')),
      body: SafeArea(
        child: quizAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
          data: (quizzes) {
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: quizzes.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final quiz = quizzes[index];
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.quiz),
                    title: Text(quiz.title),
                    subtitle: Text('${quiz.questions.length} questions'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.go('/home/tests/${quiz.id}'),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

