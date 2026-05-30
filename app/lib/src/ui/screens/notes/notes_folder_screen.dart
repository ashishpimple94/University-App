import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../features/notes/note_models.dart';
import '../../../features/notes/notes_controller.dart';
import '../../../features/payments/entitlement_controller.dart';

class NotesFolderScreen extends ConsumerWidget {
  const NotesFolderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final foldersAsync = ref.watch(notesFoldersProvider);
    final unlockedAsync = ref.watch(paidNotesUnlockedProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Notes')),
      body: SafeArea(
        child: foldersAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
          data: (folders) {
            final unlocked = unlockedAsync.valueOrNull ?? false;
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: folders.length,
              itemBuilder: (context, index) {
                final folder = folders[index];
                return _FolderCard(folder: folder, paidUnlocked: unlocked);
              },
            );
          },
        ),
      ),
    );
  }
}

class _FolderCard extends StatelessWidget {
  const _FolderCard({required this.folder, required this.paidUnlocked});

  final NotesFolder folder;
  final bool paidUnlocked;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        title: Text(folder.title),
        childrenPadding: const EdgeInsets.only(bottom: 12),
        children: [
          for (final note in folder.notes)
            _NoteTile(
              note: note,
              canOpen: !note.isPaid || paidUnlocked,
            ),
        ],
      ),
    );
  }
}

class _NoteTile extends StatelessWidget {
  const _NoteTile({
    required this.note,
    required this.canOpen,
  });

  final NoteItem note;
  final bool canOpen;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(note.isPaid ? Icons.lock : Icons.description),
      title: Text(note.title),
      subtitle: Text(note.isPaid ? 'Paid note' : 'Free note'),
      trailing: canOpen ? const Icon(Icons.open_in_new) : const Icon(Icons.lock_outline),
      onTap: () {
        if (!canOpen) {
          context.go('/home/paywall');
          return;
        }
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          builder: (context) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(note.title, style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 8),
                    Text(note.body),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Close'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

