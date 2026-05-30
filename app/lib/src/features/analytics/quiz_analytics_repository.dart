import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class QuizAttemptRecord {
  const QuizAttemptRecord({
    required this.quizId,
    required this.score,
    required this.total,
    required this.atIso,
  });

  final String quizId;
  final int score;
  final int total;
  final String atIso;

  Map<String, dynamic> toJson() => {
        'quizId': quizId,
        'score': score,
        'total': total,
        'at': atIso,
      };

  static QuizAttemptRecord fromJson(Map<String, dynamic> j) {
    return QuizAttemptRecord(
      quizId: j['quizId'] as String,
      score: j['score'] as int,
      total: j['total'] as int,
      atIso: j['at'] as String,
    );
  }
}

class QuizAnalyticsRepository {
  static const _kAttempts = 'analytics.quiz_attempts';

  Future<List<QuizAttemptRecord>> listAttempts() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_kAttempts);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => QuizAttemptRecord.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> recordAttempt({
    required String quizId,
    required int score,
    required int total,
  }) async {
    final prev = await listAttempts();
    prev.insert(
      0,
      QuizAttemptRecord(
        quizId: quizId,
        score: score,
        total: total,
        atIso: DateTime.now().toIso8601String(),
      ),
    );
    final trimmed = prev.take(50).toList();
    final p = await SharedPreferences.getInstance();
    await p.setString(
      _kAttempts,
      jsonEncode(trimmed.map((e) => e.toJson()).toList()),
    );
  }

  Future<double> overallAccuracyPercent() async {
    final attempts = await listAttempts();
    if (attempts.isEmpty) return 0;
    var correct = 0;
    var total = 0;
    for (final a in attempts) {
      correct += a.score;
      total += a.total;
    }
    if (total == 0) return 0;
    return (correct / total) * 100;
  }

  Future<int> totalMarks() async {
    final attempts = await listAttempts();
    var sum = 0;
    for (final a in attempts) {
      sum += a.score;
    }
    return sum;
  }
}
