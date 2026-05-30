import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'doc_models.dart';
import 'doc_repository.dart';

final docRepositoryProvider = Provider<DocRepository>((ref) {
  return DocRepository();
});

final docSubjectsProvider =
    FutureProvider.family<List<DocSubject>, DocLanguage>((ref, lang) async {
  return ref.watch(docRepositoryProvider).listSubjects(lang);
});

