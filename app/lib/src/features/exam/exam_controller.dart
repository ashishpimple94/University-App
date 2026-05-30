import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'exam_api_repository.dart';
import 'exam_models.dart';

final examApiRepositoryProvider = Provider<ExamApiRepository>((ref) {
  return ExamApiRepository();
});

/// Lists all published exams from backend.
/// Uses .autoDispose so every fresh navigation invalidates the cache.
final examListProvider = FutureProvider.autoDispose<List<ExamSummary>>((ref) async {
  return ref.watch(examApiRepositoryProvider).listExams();
});

/// Start/resume an exam attempt → returns [ExamAttemptInfo] with remainingSeconds.
final examStartProvider =
    FutureProvider.family<ExamAttemptInfo, String>((ref, examId) async {
  return ref.watch(examApiRepositoryProvider).startExam(examId);
});

/// Fetch questions (no correct answers) for a given exam.
final examQuestionsProvider =
    FutureProvider.family<List<ExamQuestion>, String>((ref, examId) async {
  return ref.watch(examApiRepositoryProvider).getQuestions(examId);
});
