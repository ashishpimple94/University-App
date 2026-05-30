import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'quiz_analytics_repository.dart';

final quizAnalyticsRepositoryProvider = Provider<QuizAnalyticsRepository>((ref) {
  return QuizAnalyticsRepository();
});

final quizAttemptsProvider = FutureProvider<List<QuizAttemptRecord>>((ref) async {
  return ref.watch(quizAnalyticsRepositoryProvider).listAttempts();
});

final quizAnalyticsSummaryProvider = FutureProvider<QuizAnalyticsSummary>((ref) async {
  final repo = ref.watch(quizAnalyticsRepositoryProvider);
  final attempts = await repo.listAttempts();
  final accuracy = await repo.overallAccuracyPercent();
  final marks = await repo.totalMarks();
  return QuizAnalyticsSummary(
    attemptCount: attempts.length,
    accuracyPercent: accuracy,
    totalMarks: marks,
  );
});

class QuizAnalyticsSummary {
  const QuizAnalyticsSummary({
    required this.attemptCount,
    required this.accuracyPercent,
    required this.totalMarks,
  });

  final int attemptCount;
  final double accuracyPercent;
  final int totalMarks;
}
