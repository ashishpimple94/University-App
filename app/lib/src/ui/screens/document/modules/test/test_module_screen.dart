import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:app/src/ui/widgets/icon_tile.dart';
import 'package:app/src/ui/widgets/section_header.dart';

class TestModuleScreen extends StatelessWidget {
  const TestModuleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Test')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const SectionHeader(
              title: 'Choose test mode',
              subtitle: 'Quick practice to full exam',
            ),
            IconTile(
              title: 'Per test',
              subtitle: '20 MCQ',
              icon: Icons.bolt,
              badge: 'Quick',
              onTap: () => context.go('/home/document/test/qz1'),
            ),
            const SizedBox(height: 12),
            IconTile(
              title: 'Minor',
              subtitle: '50 MCQ',
              icon: Icons.speed,
              badge: 'Mid',
              onTap: () => context.go('/home/document/test/qz1'),
            ),
            const SizedBox(height: 12),
            IconTile(
              title: 'Major',
              subtitle: '100 MCQ',
              icon: Icons.workspace_premium,
              badge: 'Full',
              onTap: () => context.go('/home/document/test/qz1'),
            ),
            const SizedBox(height: 16),
            Text(
              'Next: Subject → Topic → auto 20/50/100 MCQ sets.',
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
}

