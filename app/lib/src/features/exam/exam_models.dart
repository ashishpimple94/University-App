/// Lightweight models for backend exam API responses.

class ExamSummary {
  const ExamSummary({
    required this.id,
    required this.title,
    required this.durationSeconds,
    required this.questionCount,
    this.description = '',
  });

  final String id;
  final String title;
  final int durationSeconds;
  final int questionCount;
  final String description;

  factory ExamSummary.fromJson(Map<String, dynamic> j) => ExamSummary(
        id: j['id'] as String,
        title: j['title'] as String,
        durationSeconds: (j['durationSeconds'] as num).toInt(),
        questionCount: (j['questionCount'] as num).toInt(),
        description: j['description'] as String? ?? '',
      );
}

class ExamAttemptInfo {
  const ExamAttemptInfo({
    required this.attemptId,
    required this.examId,
    required this.remainingSeconds,
    required this.durationSeconds,
    required this.total,
    required this.resumed,
  });

  final String attemptId;
  final String examId;
  final int remainingSeconds;
  final int durationSeconds;
  final int total;
  final bool resumed;

  factory ExamAttemptInfo.fromJson(Map<String, dynamic> j, {required bool resumed}) {
    final a = j['attempt'] as Map<String, dynamic>;
    return ExamAttemptInfo(
      attemptId: a['id'] as String,
      examId: a['examId'] as String,
      remainingSeconds: (a['remainingSeconds'] as num).toInt(),
      durationSeconds: (a['durationSeconds'] as num).toInt(),
      total: (a['total'] as num).toInt(),
      resumed: resumed,
    );
  }
}

class ExamQuestion {
  const ExamQuestion({
    required this.id,
    required this.prompt,
    required this.options,
  });

  final String id;
  final String prompt;
  final List<ExamOption> options;

  factory ExamQuestion.fromJson(Map<String, dynamic> j) => ExamQuestion(
        id: j['id'] as String,
        prompt: j['prompt'] as String,
        options: (j['options'] as List<dynamic>)
            .map((o) => ExamOption.fromJson(o as Map<String, dynamic>))
            .toList(),
      );
}

class ExamOption {
  const ExamOption({required this.id, required this.text});
  final String id;
  final String text;

  factory ExamOption.fromJson(Map<String, dynamic> j) =>
      ExamOption(id: j['id'] as String, text: j['text'] as String);
}

class ExamSubmitResult {
  const ExamSubmitResult({
    required this.score,
    required this.total,
    required this.accuracyPercent,
    required this.timedOut,
  });

  final int score;
  final int total;
  final int accuracyPercent;
  final bool timedOut;

  factory ExamSubmitResult.fromJson(Map<String, dynamic> j) => ExamSubmitResult(
        score: (j['score'] as num).toInt(),
        total: (j['total'] as num).toInt(),
        accuracyPercent: (j['accuracyPercent'] as num).toInt(),
        timedOut: j['timedOut'] as bool? ?? false,
      );
}
