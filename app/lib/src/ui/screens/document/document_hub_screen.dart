import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../widgets/icon_tile.dart';
import '../../widgets/section_header.dart';

class DocumentHubScreen extends StatelessWidget {
  const DocumentHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Document')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const SectionHeader(
              eyebrow: 'Library',
              title: 'Your materials',
              subtitle: 'Notes, tests, and PDFs in one place.',
            ),
            GridView.count(
              crossAxisCount: MediaQuery.of(context).size.width >= 520 ? 2 : 1,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 2.65,
              children: [
                IconTile(
                  leadingLabel: '1',
                  title: 'Notes',
                  subtitle: 'Subject → Paper → Chapter',
                  icon: Icons.note_alt,
                  onTap: () => context.go('/home/document/notes'),
                ),
                IconTile(
                  leadingLabel: '2',
                  title: 'Charts / Tricks',
                  subtitle: 'Short points per chapter',
                  icon: Icons.auto_graph,
                  onTap: () => context.go('/home/document/notes'),
                ),
                IconTile(
                  leadingLabel: '3',
                  title: 'MCQ',
                  subtitle: 'Practice sets',
                  icon: Icons.quiz,
                  onTap: () => context.go('/home/document/mcq'),
                ),
                IconTile(
                  leadingLabel: '4',
                  title: 'PYQ',
                  subtitle: 'University → Year → Season',
                  icon: Icons.history_edu,
                  onTap: () => context.go('/home/document/pyq'),
                ),
                IconTile(
                  leadingLabel: '5',
                  title: 'Test',
                  subtitle: '20 / 50 / 100 MCQ',
                  icon: Icons.assignment_turned_in,
                  onTap: () => context.go('/home/document/test'),
                ),
                IconTile(
                  leadingLabel: '6',
                  title: 'Syllabus copy',
                  subtitle: 'Direct PDF',
                  icon: Icons.description,
                  onTap: () => context.go('/home/document/syllabus'),
                ),
                IconTile(
                  leadingLabel: '7',
                  title: 'IMP shlokas',
                  subtitle: 'Important shlokas list',
                  icon: Icons.menu_book,
                  onTap: () => context.go('/home/document/shlokas'),
                ),
                IconTile(
                  leadingLabel: '8',
                  title: 'Books',
                  subtitle: 'Reference PDFs',
                  icon: Icons.picture_as_pdf,
                  onTap: () => context.go('/home/document/books'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

