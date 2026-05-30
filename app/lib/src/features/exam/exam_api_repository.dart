import '../../core/api_client.dart';
import 'exam_models.dart';

/// Connects Flutter app to Node.js backend exam endpoints.
///
/// Backend base: http://10.0.2.2:3001/api
///
/// Endpoints used:
///   GET  /student/exams                          → list published exams
///   POST /student/exams/:examId/start            → start/resume attempt (returns remainingSeconds)
///   GET  /student/exams/:examId/questions        → fetch questions (no correct answers)
///   POST /student/exams/attempts/:id/submit      → submit answers → score
class ExamApiRepository {
  /// List all published exams from backend.
  Future<List<ExamSummary>> listExams() async {
    final data = await ApiClient.get('/student/exams');
    final list = data['exams'] as List<dynamic>;
    return list
        .map((e) => ExamSummary.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Start (or resume) an exam attempt.
  /// Returns [ExamAttemptInfo] which includes [remainingSeconds] from the server.
  /// This is the authoritative timer value — use it to initialise the countdown.
  Future<ExamAttemptInfo> startExam(String examId) async {
    final data = await ApiClient.post('/student/exams/$examId/start');
    return ExamAttemptInfo.fromJson(data, resumed: data['resumed'] as bool? ?? false);
  }

  /// Fetch questions for an exam (correct answers hidden by server).
  Future<List<ExamQuestion>> getQuestions(String examId) async {
    final data = await ApiClient.get('/student/exams/$examId/questions');
    final list = data['questions'] as List<dynamic>;
    return list
        .map((q) => ExamQuestion.fromJson(q as Map<String, dynamic>))
        .toList();
  }

  /// Submit answers for an attempt.
  /// [answers] = { questionId: selectedOptionId }
  /// Returns score, total, accuracy and whether server considers it timed-out.
  Future<ExamSubmitResult> submitExam({
    required String attemptId,
    required Map<String, String> answers,
  }) async {
    final data = await ApiClient.post(
      '/student/exams/attempts/$attemptId/submit',
      body: {'answers': answers},
    );
    return ExamSubmitResult.fromJson(data);
  }
}
