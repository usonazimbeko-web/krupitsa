import 'package:flutter_test/flutter_test.dart';
import 'package:krupitsa/data/courses.dart';
import 'package:krupitsa/models.dart';
import 'package:krupitsa/state.dart';
import 'package:krupitsa/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  var now = DateTime(2026, 3, 27, 21);
  late SharedPreferences prefs;
  late AppState state;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    now = DateTime(2026, 3, 27, 21);
    prefs = await SharedPreferences.getInstance();
    state = AppState(prefs, clock: () => now);
  });

  void nextDay([int n = 1]) => now = DateTime(now.year, now.month, now.day + n, 9);
  final lesson = courses.first.lessons.first;

  test('серия растёт по дням и обрывается после пропуска', () {
    state.completeLesson(lesson, 6);
    expect(state.streak, 1);
    nextDay();
    expect(state.streak, 1, reason: 'сегодня ещё не занимались, серия жива');
    state.completeLesson(lesson, 6);
    expect(state.streak, 2);
    nextDay(2);
    expect(state.streak, 0);
  });

  test('карточки появляются на следующий день и уходят на больший срок', () {
    state.completeLesson(lesson, 6);
    expect(state.dueCards, isEmpty);
    nextDay();
    final id = state.dueCards.single.id;
    state.reviewCard(id, remembered: true);
    expect(state.dueCards, isEmpty);
    expect(state.cardProgress(id)!.due, DateTime(2026, 3, 30));
    nextDay(2);
    state.reviewCard(id, remembered: false);
    expect(state.cardProgress(id)!.level, 0);
    expect(state.cardProgress(id)!.due, DateTime(2026, 3, 31));
  });

  test('прогресс сохраняется между запусками', () {
    state.finishOnboarding(18);
    state.completeLesson(lesson, 6);
    final again = AppState(prefs, clock: () => now);
    expect(again.onboarded, isTrue);
    expect(again.dailyGoal, 18);
    expect(again.grainsToday, 6);
    expect(again.completed, {lesson.id});
    expect(again.cardsLearning, lesson.cards.length);
  });

  test('повреждённые данные не ломают запуск', () async {
    await prefs.setString('krupitsa.v1', '{"cards": 5');
    expect(AppState(prefs).onboarded, isFalse);
  });

  test('содержание курсов корректно', () {
    final ids = [
      for (final c in courses)
        for (final l in c.lessons) l.id,
    ];
    expect(ids.toSet().length, ids.length);
    for (final c in courses) {
      for (final l in c.lessons) {
        expect(l.cards, isNotEmpty);
        for (final s in l.steps) {
          if (s is ChoiceStep) expect(s.correct, inInclusiveRange(0, s.options.length - 1));
          if (s is OrderStep) expect(s.items.toSet().length, s.items.length);
        }
      }
    }
  });

  test('склонения', () {
    expect([1, 2, 5, 11, 21, 104, 112].map(grainsText), [
      '1 крупица',
      '2 крупицы',
      '5 крупиц',
      '11 крупиц',
      '21 крупица',
      '104 крупицы',
      '112 крупиц',
    ]);
  });
}
