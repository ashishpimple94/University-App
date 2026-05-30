import 'package:collection/collection.dart';

class NotesFolder {
  const NotesFolder({
    required this.id,
    required this.title,
    required this.notes,
  });

  final String id;
  final String title;
  final List<NoteItem> notes;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NotesFolder &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          const ListEquality<NoteItem>().equals(notes, other.notes);

  @override
  int get hashCode => const ListEquality<Object?>().hash([id, title, notes]);
}

class NoteItem {
  const NoteItem({
    required this.id,
    required this.title,
    required this.isPaid,
    required this.body,
  });

  final String id;
  final String title;
  final bool isPaid;
  final String body;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NoteItem &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          isPaid == other.isPaid &&
          body == other.body;

  @override
  int get hashCode => const ListEquality<Object?>().hash([id, title, isPaid, body]);
}

