import 'doc_models.dart';

class DocRepository {
  Future<List<DocSubject>> listSubjects(DocLanguage language) async {
    // Seed data (replace with Firestore later).
    final commonChapters = [
      const DocChapter(
        id: 'c1',
        name: 'Chapter 1',
        notes: 'Sample notes for chapter 1.\n\nYour notes/PDF content will appear here.',
        chartsAndTricks: 'Charts/Tricks/Short points (sample)\n- Point 1\n- Point 2',
        mcqSeed: ['qz1'],
      ),
      const DocChapter(
        id: 'c2',
        name: 'Chapter 2',
        notes: 'Sample notes for chapter 2.',
        chartsAndTricks: 'Short points (sample)',
        mcqSeed: ['qz1'],
      ),
    ];

    return [
      DocSubject(
        id: 's1',
        name: language == DocLanguage.english ? 'Anatomy' : 'शरीर रचना',
        language: language,
        isPaid: language == DocLanguage.english,
        papers: [
          DocPaper(id: 'p1', title: 'Paper 1', chapters: commonChapters),
          DocPaper(id: 'p2', title: 'Paper 2', chapters: commonChapters),
        ],
      ),
      DocSubject(
        id: 's2',
        name: language == DocLanguage.english ? 'Physiology' : 'शरीर क्रिया',
        language: language,
        isPaid: false,
        papers: [
          DocPaper(id: 'p1', title: 'Paper 1', chapters: commonChapters),
          DocPaper(id: 'p2', title: 'Paper 2', chapters: commonChapters),
        ],
      ),
    ];
  }
}

