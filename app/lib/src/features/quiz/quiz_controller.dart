import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'quiz_models.dart';
import 'quiz_repository.dart';

final quizRepositoryProvider = Provider<QuizRepository>((ref) {
  return QuizRepository();
});

final quizListProvider = FutureProvider<List<Quiz>>((ref) async {
  return ref.watch(quizRepositoryProvider).listQuizzes();
});

final quizByIdProvider = FutureProvider.family<Quiz?, String>((ref, id) async {
  return ref.watch(quizRepositoryProvider).getById(id);
});

