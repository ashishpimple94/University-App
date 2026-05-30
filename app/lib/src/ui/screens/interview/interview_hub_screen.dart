import 'package:flutter/material.dart';

class InterviewHubScreen extends StatelessWidget {
  const InterviewHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Interview prep'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'HR'),
              Tab(text: 'Technical'),
              Tab(text: 'Levels'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _TopicList(
              title: 'HR questions',
              items: const [
                'Tell me about yourself',
                'Why this role?',
                'Strengths & weaknesses',
              ],
            ),
            _TopicList(
              title: 'Technical',
              items: const [
                'Data structures warm-up',
                'System design basics',
                'Debugging scenarios',
              ],
            ),
            _TopicList(
              title: 'By level',
              items: const [
                'Beginner — fundamentals',
                'Intermediate — projects',
                'Advanced — architecture',
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TopicList extends StatelessWidget {
  const _TopicList({required this.title, required this.items});

  final String title;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length + 1,
      itemBuilder: (context, i) {
        if (i == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              '$title — demo list. Next: curated Q&A, recordings, rubrics.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          );
        }
        final text = items[i - 1];
        return Card(
          child: ListTile(
            leading: const Icon(Icons.record_voice_over_outlined),
            title: Text(text),
            subtitle: const Text('Tap for placeholder detail'),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Demo: open "$text"')),
              );
            },
          ),
        );
      },
    );
  }
}
