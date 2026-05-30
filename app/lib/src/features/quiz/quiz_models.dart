import 'package:collection/collection.dart';

class Quiz {
  const Quiz({
    required this.id,
    required this.title,
    required this.questions,
  });

  final String id;
  final String title;
  final List<QuizQuestion> questions;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Quiz &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          const ListEquality<QuizQuestion>().equals(questions, other.questions);

  @override
  int get hashCode => const ListEquality<Object?>().hash([id, title, questions]);
}

class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.prompt,
    required this.options,
    required this.correctOptionId,
  });

  final String id;
  final String prompt;
  final List<QuizOption> options;
  final String correctOptionId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is QuizQuestion &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          prompt == other.prompt &&
          const ListEquality<QuizOption>().equals(options, other.options) &&
          correctOptionId == other.correctOptionId;

  @override
  int get hashCode =>
      const ListEquality<Object?>().hash([id, prompt, options, correctOptionId]);
}

class QuizOption {
  const QuizOption({
    required this.id,
    required this.text,
  });

  final String id;
  final String text;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is QuizOption &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          text == other.text;

  @override
  int get hashCode => const ListEquality<Object?>().hash([id, text]);
}

