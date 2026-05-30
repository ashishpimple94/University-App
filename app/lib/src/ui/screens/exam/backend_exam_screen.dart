import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../features/exam/exam_api_repository.dart';
import '../../../features/exam/exam_controller.dart';
import '../../../features/exam/exam_models.dart';

/// Exam screen fully connected to backend.
///
/// Flow:
///   1. Call POST /student/exams/:examId/start  → get attemptId + remainingSeconds
///   2. Call GET  /student/exams/:examId/questions → render questions
///   3. Timer counts down using server-authoritative remainingSeconds
///   4. On Finish / time-up → POST /student/exams/attempts/:id/submit → show result
class BackendExamScreen extends ConsumerStatefulWidget {
  const BackendExamScreen({super.key, required this.examId});
  final String examId;

  @override
  ConsumerState<BackendExamScreen> createState() => _BackendExamScreenState();
}

class _BackendExamScreenState extends ConsumerState<BackendExamScreen> {
  ExamAttemptInfo? _attempt;
  List<ExamQuestion>? _questions;
  String? _error;
  bool _loading = true;

  Timer? _timer;
  int _remaining = 0;
  bool _timeUp = false;
  bool _submitted = false;

  final Map<String, String> _answers = {};
  ExamSubmitResult? _result;

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _init() async {
    try {
      final repo = ref.read(examApiRepositoryProvider);

      // Step 1: start / resume attempt → server returns remainingSeconds
      final attempt = await repo.startExam(widget.examId);

      // Step 2: fetch questions
      final questions = await repo.getQuestions(widget.examId);

      if (!mounted) return;
      setState(() {
        _attempt = attempt;
        _questions = questions;
        _remaining = attempt.remainingSeconds;
        _loading = false;
      });

      _startTimer();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        if (_remaining <= 1) {
          _remaining = 0;
          _timeUp = true;
          _timer?.cancel();
          _timer = null;
          if (!_submitted) _submit(timedOut: true);
        } else {
          _remaining--;
        }
      });
    });
  }

  Future<void> _submit({bool timedOut = false}) async {
    if (_submitted) return;
    setState(() => _submitted = true);
    _timer?.cancel();

    final attempt = _attempt;
    if (attempt == null) return;

    try {
      final repo = ref.read(examApiRepositoryProvider);
      final result = await repo.submitExam(
        attemptId: attempt.attemptId,
        answers: Map<String, String>.from(_answers),
      );
      if (!mounted) return;
      setState(() => _result = result);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Submit error: $e')),
      );
    }
  }

  String get _timerLabel {
    final m = (_remaining ~/ 60).toString().padLeft(2, '0');
    final s = (_remaining % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_attempt?.examId != null ? 'Exam' : 'Loading exam…'),
        actions: [
          if (!_loading && _error == null && _result == null)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Center(
                child: Chip(
                  avatar: Icon(
                    _timeUp ? Icons.timer_off : Icons.timer_outlined,
                    size: 18,
                    color: _timeUp ? Theme.of(context).colorScheme.error : null,
                  ),
                  label: Text(_timeUp ? '0:00' : _timerLabel),
                  backgroundColor: _timeUp
                      ? Theme.of(context).colorScheme.errorContainer
                      : null,
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(child: _buildBody()),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off, size: 48),
              const SizedBox(height: 16),
              Text(
                'Could not load exam.\nMake sure backend is running.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(_error!, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () {
                  setState(() {
                    _loading = true;
                    _error = null;
                  });
                  _init();
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_result != null) return _buildResult();

    final questions = _questions ?? [];

    return Column(
      children: [
        if (_timeUp)
          _banner(
            context,
            icon: Icons.timer_off_outlined,
            text: 'Time is up — answers locked.',
            color: Theme.of(context).colorScheme.errorContainer,
          ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: questions.length,
            itemBuilder: (context, i) {
              final q = questions[i];
              final sel = _answers[q.id];
              return _QuestionCard(
                index: i + 1,
                question: q,
                selectedOptionId: sel,
                locked: _timeUp || _submitted,
                onSelect: (optId) {
                  if (_timeUp || _submitted) return;
                  setState(() => _answers[q.id] = optId);
                },
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: FilledButton.icon(
            onPressed: _submitted ? null : () => _submit(),
            icon: const Icon(Icons.send_rounded),
            label: Text(_submitted ? 'Submitted…' : 'Finish & Submit'),
          ),
        ),
      ],
    );
  }

  Widget _buildResult() {
    final r = _result!;
    final pct = r.accuracyPercent;
    final color = pct >= 70
        ? Colors.green
        : pct >= 40
            ? Colors.orange
            : Colors.red;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 48,
              backgroundColor: color.withValues(alpha: 0.15),
              child: Text(
                '$pct%',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Score: ${r.score} / ${r.total}',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            if (r.timedOut)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Chip(
                  avatar: const Icon(Icons.timer_off, size: 16),
                  label: const Text('Auto-submitted (timed out)'),
                  backgroundColor:
                      Theme.of(context).colorScheme.errorContainer,
                ),
              ),
            const SizedBox(height: 32),
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Back to exams'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _banner(
    BuildContext context, {
    required IconData icon,
    required String text,
    required Color color,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Icon(icon, size: 20),
              const SizedBox(width: 10),
              Expanded(child: Text(text)),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({
    required this.index,
    required this.question,
    required this.selectedOptionId,
    required this.locked,
    required this.onSelect,
  });

  final int index;
  final ExamQuestion question;
  final String? selectedOptionId;
  final bool locked;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Q$index. ${question.prompt}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            for (final opt in question.options)
              _OptionTile(
                option: opt,
                isSelected: selectedOptionId == opt.id,
                locked: locked,
                onTap: () => onSelect(opt.id),
              ),
          ],
        ),
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.option,
    required this.isSelected,
    required this.locked,
    required this.onTap,
  });

  final ExamOption option;
  final bool isSelected;
  final bool locked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: isSelected
            ? Theme.of(context).colorScheme.primaryContainer
            : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: locked ? null : onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Icon(
                  isSelected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                  color: locked
                      ? Theme.of(context).disabledColor
                      : isSelected
                          ? Theme.of(context).colorScheme.primary
                          : null,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(option.text)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
