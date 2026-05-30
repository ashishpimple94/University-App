import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../features/analytics/quiz_analytics_controller.dart';
import '../../../features/quiz/quiz_controller.dart';
import '../../../features/quiz/quiz_models.dart';

class QuizScreen extends ConsumerStatefulWidget {
  const QuizScreen({
    super.key,
    required this.quizId,
    this.timerSeconds,
  });

  final String quizId;
  final int? timerSeconds;

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  final Map<String, String> _selectedOptionByQuestionId = {};
  Timer? _timer;
  int? _remaining;
  bool _timeUp = false;
  bool _recorded = false;

  @override
  void initState() {
    super.initState();
    final secs = widget.timerSeconds;
    if (secs != null && secs > 0) {
      _remaining = secs;
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        setState(() {
          final r = (_remaining ?? 0) - 1;
          if (r <= 0) {
            _remaining = 0;
            _timeUp = true;
            _timer?.cancel();
            _timer = null;
          } else {
            _remaining = r;
          }
        });
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _persistAttempt(Quiz quiz) async {
    if (_recorded) return;
    _recorded = true;
    final score = _score(quiz);
    await ref.read(quizAnalyticsRepositoryProvider).recordAttempt(
          quizId: widget.quizId,
          score: score,
          total: quiz.questions.length,
        );
    ref.invalidate(quizAttemptsProvider);
    ref.invalidate(quizAnalyticsSummaryProvider);
  }

  @override
  Widget build(BuildContext context) {
    final quizAsync = ref.watch(quizByIdProvider(widget.quizId));

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) async {
        final quiz = quizAsync.valueOrNull;
        if (quiz != null && didPop) {
          await _persistAttempt(quiz);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.timerSeconds != null ? 'MCQ (timed)' : 'MCQ Test'),
          actions: [
            if (_remaining != null)
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Center(
                  child: Chip(
                    avatar: Icon(
                      _timeUp ? Icons.timer_off : Icons.timer_outlined,
                      size: 18,
                      color: _timeUp ? Theme.of(context).colorScheme.error : null,
                    ),
                    label: Text(
                      _timeUp
                          ? '0:00'
                          : '${(_remaining! ~/ 60).toString().padLeft(2, '0')}:${(_remaining! % 60).toString().padLeft(2, '0')}',
                    ),
                  ),
                ),
              ),
          ],
        ),
        body: SafeArea(
          child: quizAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Error: $e')),
            data: (quiz) {
              if (quiz == null) return const Center(child: Text('Quiz not found'));
              return Column(
                children: [
                  if (_timeUp)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.errorContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Padding(
                          padding: EdgeInsets.all(12),
                          child: Row(
                            children: [
                              Icon(Icons.timer_off_outlined),
                              SizedBox(width: 10),
                              Expanded(child: Text('Time is up. Answers are locked.')),
                            ],
                          ),
                        ),
                      ),
                    ),
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: quiz.questions.length + 1,
                      itemBuilder: (context, index) {
                        if (index == quiz.questions.length) {
                          final score = _score(quiz);
                          return Padding(
                            padding: const EdgeInsets.only(top: 16),
                            child: Card(
                              child: ListTile(
                                title: const Text('Score'),
                                subtitle: Text('$score / ${quiz.questions.length}'),
                              ),
                            ),
                          );
                        }

                        final q = quiz.questions[index];
                        final selected = _selectedOptionByQuestionId[q.id];
                        return _QuestionCard(
                          question: q,
                          selectedOptionId: selected,
                          locked: _timeUp,
                          onSelect: (optionId) {
                            if (_timeUp) return;
                            setState(() {
                              _selectedOptionByQuestionId[q.id] = optionId;
                            });
                          },
                        );
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: FilledButton.icon(
                      onPressed: () async {
                        await _persistAttempt(quiz);
                        if (context.mounted) Navigator.of(context).pop();
                      },
                      icon: const Icon(Icons.save_alt),
                      label: const Text('Finish & save'),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  int _score(Quiz quiz) {
    var score = 0;
    for (final q in quiz.questions) {
      final selected = _selectedOptionByQuestionId[q.id];
      if (selected != null && selected == q.correctOptionId) score++;
    }
    return score;
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({
    required this.question,
    required this.selectedOptionId,
    required this.onSelect,
    required this.locked,
  });

  final QuizQuestion question;
  final String? selectedOptionId;
  final ValueChanged<String> onSelect;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              question.prompt,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            for (final opt in question.options)
              _OptionTile(
                option: opt,
                isSelected: selectedOptionId == opt.id,
                showResultColors: selectedOptionId != null,
                isCorrect: opt.id == question.correctOptionId,
                isWrongSelected: selectedOptionId == opt.id && opt.id != question.correctOptionId,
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
    required this.showResultColors,
    required this.isCorrect,
    required this.isWrongSelected,
    required this.onTap,
    required this.locked,
  });

  final QuizOption option;
  final bool isSelected;
  final bool showResultColors;
  final bool isCorrect;
  final bool isWrongSelected;
  final VoidCallback onTap;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    Color? bg;
    if (showResultColors) {
      if (isCorrect) {
        bg = Colors.green.withValues(alpha: 0.18);
      } else if (isWrongSelected) {
        bg = Colors.red.withValues(alpha: 0.18);
      }
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: bg ?? Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: locked ? null : onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: [
                Icon(
                  isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
                  color: locked ? Theme.of(context).disabledColor : null,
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
