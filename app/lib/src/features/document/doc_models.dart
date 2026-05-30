import 'package:collection/collection.dart';

enum DocLanguage { english, hindi, marathi }

class DocSubject {
  const DocSubject({
    required this.id,
    required this.name,
    required this.language,
    required this.isPaid,
    required this.papers,
  });

  final String id;
  final String name;
  final DocLanguage language;
  final bool isPaid;
  final List<DocPaper> papers;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DocSubject &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          language == other.language &&
          isPaid == other.isPaid &&
          const ListEquality<DocPaper>().equals(papers, other.papers);

  @override
  int get hashCode =>
      const ListEquality<Object?>().hash([id, name, language, isPaid, papers]);
}

class DocPaper {
  const DocPaper({
    required this.id,
    required this.title,
    required this.chapters,
  });

  final String id;
  final String title;
  final List<DocChapter> chapters;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DocPaper &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          const ListEquality<DocChapter>().equals(chapters, other.chapters);

  @override
  int get hashCode => const ListEquality<Object?>().hash([id, title, chapters]);
}

class DocChapter {
  const DocChapter({
    required this.id,
    required this.name,
    required this.notes,
    required this.chartsAndTricks,
    required this.mcqSeed,
  });

  final String id;
  final String name;
  final String notes;
  final String chartsAndTricks;
  final List<String> mcqSeed;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DocChapter &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          notes == other.notes &&
          chartsAndTricks == other.chartsAndTricks &&
          const ListEquality<String>().equals(mcqSeed, other.mcqSeed);

  @override
  int get hashCode => const ListEquality<Object?>()
      .hash([id, name, notes, chartsAndTricks, mcqSeed]);
}

