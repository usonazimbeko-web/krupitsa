import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/courses.dart';
import 'models.dart';

/// Интервалы повторения в днях: индекс — номер ступени карточки.
const reviewIntervals = [1, 2, 4, 8, 16];

class CardProgress {
  const CardProgress(this.level, this.due);
  final int level;
  final DateTime due;
}

class DueCard {
  const DueCard(this.id, this.card, this.course);
  final String id;
  final ReviewCard card;
  final Course course;
}

class Achievement {
  const Achievement(this.title, this.hint, this.current, this.target, this.icon);
  final String title;
  final String hint;
  final int current;
  final int target;
  final IconData icon;
  bool get done => current >= target;
}

DateTime dayOf(DateTime t) => DateTime(t.year, t.month, t.day);
DateTime addDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);
String _key(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Весь прогресс ученика. Хранится на устройстве и работает без сети.
class AppState extends ChangeNotifier {
  AppState(this._prefs, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now {
    _load();
  }

  static const _storageKey = 'krupitsa.v1';
  final SharedPreferences _prefs;
  final DateTime Function() _clock;

  bool onboarded = false;
  int dailyGoal = 12;
  ThemeMode themeMode = ThemeMode.system;
  int reviewsDone = 0;
  final Set<String> completed = {};
  final Map<String, int> _grainsByDay = {};
  final Map<String, CardProgress> _cards = {};

  DateTime get today => dayOf(_clock());
  int grainsOn(DateTime day) => _grainsByDay[_key(day)] ?? 0;
  int get grainsToday => grainsOn(today);
  int get totalGrains => _grainsByDay.values.fold(0, (a, b) => a + b);
  bool get goalReached => grainsToday >= dailyGoal;

  /// Дни подряд с занятиями. Сегодняшний пропуск серию ещё не обрывает.
  int get streak {
    var day = grainsToday > 0 ? today : addDays(today, -1);
    var n = 0;
    while (grainsOn(day) > 0) {
      n++;
      day = addDays(day, -1);
    }
    return n;
  }

  /// Понедельник — воскресенье текущей недели.
  List<DateTime> get week {
    final monday = addDays(today, 1 - today.weekday);
    return [for (var i = 0; i < 7; i++) addDays(monday, i)];
  }

  int completedIn(Course c) => c.lessons.where((l) => completed.contains(l.id)).length;
  double progressOf(Course c) => completedIn(c) / c.lessons.length;

  Lesson? nextLesson(Course c) {
    for (final l in c.lessons) {
      if (!completed.contains(l.id)) return l;
    }
    return null;
  }

  /// Сначала начатый курс, затем первый непройденный.
  Course? get currentCourse {
    final open = courses.where((c) => nextLesson(c) != null);
    if (open.isEmpty) return null;
    return open.firstWhere((c) => completedIn(c) > 0, orElse: () => open.first);
  }

  List<DueCard> get dueCards => [
    for (final c in courses)
      for (final l in c.lessons)
        for (var i = 0; i < l.cards.length; i++)
          if (_cards[l.cardId(i)] case final p? when !p.due.isAfter(today))
            DueCard(l.cardId(i), l.cards[i], c),
  ];

  int get cardsLearning => _cards.length;
  CardProgress? cardProgress(String id) => _cards[id];

  DateTime? get nextReviewDay {
    final future = _cards.values.map((c) => c.due).where((d) => d.isAfter(today)).toList()..sort();
    return future.firstOrNull;
  }

  List<Achievement> get achievements {
    final coursesDone = courses.where((c) => nextLesson(c) == null).length;
    return [
      Achievement('Первая крупица', 'Пройти один урок', completed.length, 1, Icons.grain),
      Achievement(
        'Три дня подряд',
        'Заниматься 3 дня без пропусков',
        streak,
        3,
        Icons.local_fire_department_outlined,
      ),
      Achievement('Неделя в ритме', 'Заниматься 7 дней без пропусков', streak, 7, Icons.date_range_outlined),
      Achievement('Горсть знаний', 'Собрать 100 крупиц', totalGrains, 100, Icons.scatter_plot_outlined),
      Achievement('Крепкая память', 'Повторить 20 карточек', reviewsDone, 20, Icons.repeat),
      Achievement('Курс до конца', 'Завершить любой курс', coursesDone, 1, Icons.workspace_premium_outlined),
    ];
  }

  void finishOnboarding(int goal) {
    dailyGoal = goal;
    onboarded = true;
    _save();
  }

  void setGoal(int goal) {
    dailyGoal = goal;
    _save();
  }

  void setTheme(ThemeMode mode) {
    themeMode = mode;
    _save();
  }

  void completeLesson(Lesson lesson, int grains) {
    completed.add(lesson.id);
    _addGrains(grains);
    for (var i = 0; i < lesson.cards.length; i++) {
      _cards.putIfAbsent(lesson.cardId(i), () => CardProgress(0, addDays(today, reviewIntervals.first)));
    }
    _save();
  }

  void reviewCard(String id, {required bool remembered}) {
    final old = _cards[id]?.level ?? 0;
    final level = remembered ? (old + 1).clamp(0, reviewIntervals.length - 1) : 0;
    _cards[id] = CardProgress(level, addDays(today, reviewIntervals[level]));
    reviewsDone++;
    _addGrains(1);
    _save();
  }

  /// Наполняет приложение примером прогресса, чтобы показать его на презентации.
  void loadDemo() {
    _clear();
    onboarded = true;
    const history = [8, 14, 12, 7, 18, 12, 13, 6];
    for (var i = 0; i < history.length; i++) {
      _grainsByDay[_key(addDays(today, -i))] = history[i];
    }
    for (final id in ['learn1', 'learn2', 'learn3', 'money1', 'cyber1', 'cyber2', 'en1']) {
      completed.add(id);
      final l = lessonsById[id]!;
      for (var i = 0; i < l.cards.length; i++) {
        final due = id.startsWith('learn') || id == 'en1';
        _cards[l.cardId(i)] = CardProgress(due ? 1 : 2, due ? today : addDays(today, 3));
      }
    }
    reviewsDone = 16;
    _save();
  }

  void reset() {
    _clear();
    _save();
  }

  void _clear() {
    onboarded = false;
    dailyGoal = 12;
    reviewsDone = 0;
    completed.clear();
    _grainsByDay.clear();
    _cards.clear();
  }

  void _addGrains(int n) => _grainsByDay.update(_key(today), (v) => v + n, ifAbsent: () => n);

  void _load() {
    final raw = _prefs.getString(_storageKey);
    if (raw == null) return;
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      final cards = (j['cards'] as Map<String, dynamic>).map(
        (id, v) => MapEntry(id, CardProgress((v as List)[0] as int, DateTime.parse(v[1] as String))),
      );
      final days = (j['days'] as Map<String, dynamic>).cast<String, int>();
      final lessons = (j['completed'] as List).cast<String>().where(lessonsById.containsKey).toList();
      final goal = j['goal'] as int;
      final reviews = j['reviews'] as int;
      final theme = ThemeMode.values.byName(j['theme'] as String);
      onboarded = j['onboarded'] as bool;
      dailyGoal = goal;
      reviewsDone = reviews;
      themeMode = theme;
      completed.addAll(lessons);
      _grainsByDay.addAll(days);
      _cards.addAll(cards);
    } catch (e) {
      debugPrint('Не удалось прочитать сохранённый прогресс: $e');
      _clear();
    }
  }

  void _save() {
    _prefs.setString(
      _storageKey,
      jsonEncode({
        'onboarded': onboarded,
        'goal': dailyGoal,
        'theme': themeMode.name,
        'reviews': reviewsDone,
        'completed': completed.toList(),
        'days': _grainsByDay,
        'cards': _cards.map((id, c) => MapEntry(id, [c.level, _key(c.due)])),
      }),
    );
    notifyListeners();
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  static AppState read(BuildContext context) => context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
