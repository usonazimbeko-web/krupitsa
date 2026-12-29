import 'package:material_ui/material_ui.dart';

/// Шаг урока: карточка с теорией или вопрос.
sealed class LessonStep {
  const LessonStep();
}

class InfoStep extends LessonStep {
  const InfoStep(this.title, this.body, {this.example});
  final String title;
  final String body;
  final String? example;
}

sealed class QuestionStep extends LessonStep {
  const QuestionStep(this.question, this.explanation);
  final String question;
  final String explanation;
}

class ChoiceStep extends QuestionStep {
  const ChoiceStep(super.question, this.options, this.correct, super.explanation);

  /// Вопрос «верно или неверно».
  const ChoiceStep.trueFalse(String statement, bool isTrue, String explanation)
    : this(statement, const ['Верно', 'Неверно'], isTrue ? 0 : 1, explanation);

  final List<String> options;
  final int correct;
}

/// Нужно расставить пункты по порядку. [items] хранится в верном порядке.
class OrderStep extends QuestionStep {
  const OrderStep(super.question, this.items, super.explanation);
  final List<String> items;
}

/// Карточка для интервального повторения.
class ReviewCard {
  const ReviewCard(this.front, this.back);
  final String front;
  final String back;
}

class Lesson {
  const Lesson({
    required this.id,
    required this.title,
    required this.minutes,
    required this.steps,
    required this.cards,
  });
  final String id;
  final String title;
  final int minutes;
  final List<LessonStep> steps;
  final List<ReviewCard> cards;

  String cardId(int index) => '$id#$index';
}

enum GrainPattern { spiral, rows, wave, rings, burst, scatter }

class Course {
  const Course({
    required this.id,
    required this.title,
    required this.summary,
    required this.category,
    required this.color,
    required this.pattern,
    required this.lessons,
  });
  final String id;
  final String title;
  final String summary;
  final String category;
  final Color color;
  final GrainPattern pattern;
  final List<Lesson> lessons;

  int get minutes => lessons.fold(0, (sum, l) => sum + l.minutes);
}
