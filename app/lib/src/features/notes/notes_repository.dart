import 'note_models.dart';

class NotesRepository {
  Future<List<NotesFolder>> listFolders() async {
    // Static seed data (replace with Firestore later).
    return const [
      NotesFolder(
        id: 'f1',
        title: 'Free Notes',
        notes: [
          NoteItem(
            id: 'n1',
            title: 'Chapter 1 - Basics',
            isPaid: false,
            body: 'Sample note. Your notes will appear here.',
          ),
          NoteItem(
            id: 'n2',
            title: 'Chapter 2 - Quick Points',
            isPaid: false,
            body: 'Quick revision points (sample).',
          ),
        ],
      ),
      NotesFolder(
        id: 'f2',
        title: 'Paid Notes',
        notes: [
          NoteItem(
            id: 'pn1',
            title: 'Premium Pack - Unit 1',
            isPaid: true,
            body: 'Premium note content (locked until purchase).',
          ),
          NoteItem(
            id: 'pn2',
            title: 'Premium Pack - Diagrams',
            isPaid: true,
            body: 'Premium diagrams (locked until purchase).',
          ),
        ],
      ),
    ];
  }
}

