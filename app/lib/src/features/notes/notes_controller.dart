import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'note_models.dart';
import 'notes_repository.dart';

final notesRepositoryProvider = Provider<NotesRepository>((ref) {
  return NotesRepository();
});

final notesFoldersProvider = FutureProvider<List<NotesFolder>>((ref) async {
  return ref.watch(notesRepositoryProvider).listFolders();
});

