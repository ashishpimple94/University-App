import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:app/src/ui/widgets/icon_tile.dart';
import 'package:app/src/ui/widgets/section_header.dart';
import '../../../../../features/exam/exam_controller.dart';

class McqModuleScreen extends ConsumerWidget {
  const McqModuleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('MCQ')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const SectionHeader(
              title: 'Practice',
              subtitle: 'Pick a set and start',
            ),
            IconTile(
              title: 'India MCQ Set',
              subtitle: '4 questions (demo)',
              icon: Icons.quiz,
              badge: 'Demo',
              onTap: () => context.go('/home/document/test/qz1'),
            ),
            const SizedBox(height: 12),
            IconTile(
              title: 'English practice',
              subtitle: '5 questions',
              icon: Icons.translate,
              badge: 'EN',
              onTap: () => context.go('/home/document/test/qz2'),
            ),
            const SizedBox(height: 12),
            IconTile(
              title: 'English — timed',
              subtitle: '5 min countdown (demo)',
              icon: Icons.timer,
              badge: 'Timed',
              onTap: () => context.go('/home/document/test/qz2?timer=300'),
            ),
            const SizedBox(height: 16),
            const SectionHeader(
              title: 'Live Exams (Backend)',
              subtitle: 'Timer from server — authoritative',
            ),
            IconTile(
              title: 'Backend Exam (Live)',
              subtitle: 'Connects to Node.js API — timer from server',
              icon: Icons.cloud_done_rounded,
              badge: 'API',
              onTap: () => _pickExam(context),
            ),
            const SizedBox(height: 12),
            Text(
              'Tip: Create exams from Admin Panel → they appear here with server timer.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  void _pickExam(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => _ExamPickerSheet(onPick: (id) {
        Navigator.of(ctx).pop();
        context.go('/home/exam/$id');
      }),
    );
  }
}

class _ExamPickerSheet extends ConsumerWidget {
  const _ExamPickerSheet({required this.onPick});
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final examsAsync = ref.watch(examListProvider);
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.5,
      builder: (ctx, scroll) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Select Exam', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            Expanded(
              child: examsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(
                  child: Text(
                    'Backend unreachable.\nStart server at port 3001.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
                data: (exams) {
                  if (exams.isEmpty) {
                    return const Center(
                      child: Text(
                        'No published exams yet.\nCreate one from Admin Panel.',
                        textAlign: TextAlign.center,
                      ),
                    );
                  }
                  return ListView.builder(
                    controller: scroll,
                    itemCount: exams.length,
                    itemBuilder: (_, i) {
                      final e = exams[i];
                      final mins = e.durationSeconds ~/ 60;
                      return ListTile(
                        leading: const Icon(Icons.assignment_outlined),
                        title: Text(e.title),
                        subtitle: Text(
                            '${e.questionCount} questions · ${mins}m timer'),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                        onTap: () => onPick(e.id),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
