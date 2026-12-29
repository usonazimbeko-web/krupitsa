import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/grains.dart';
import 'course.dart';
import 'lesson.dart';
import 'shell.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final t = Theme.of(context);
    final course = s.currentCourse;
    final due = s.dueCards.length;
    final next = course == null ? null : _ContinueTile(course: course, lesson: s.nextLesson(course)!);
    final review = _ReviewTile(due: due);
    return PageBody(
      children: [
        const _GoalPanel(),
        const SectionTitle('Продолжить'),
        LayoutBuilder(
          builder: (context, box) {
            final first =
                next ??
                Tile(
                  child: Text(
                    'Все уроки пройдены. Возвращайтесь к карточкам, чтобы не забыть.',
                    style: t.textTheme.bodyMedium,
                  ),
                );
            if (box.maxWidth < 700) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [first, const SizedBox(height: 12), review],
              );
            }
            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(flex: 3, child: first),
                  const SizedBox(width: 16),
                  Expanded(flex: 2, child: review),
                ],
              ),
            );
          },
        ),
        const SectionTitle('Эта неделя'),
        const WeekChart(),
      ],
    );
  }
}

class _GoalPanel extends StatelessWidget {
  const _GoalPanel();

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final text = Theme.of(context).textTheme;
    const light = Color(0xFFF3F8F5);
    const soft = Color(0xFFB9D3CA);
    final left = s.dailyGoal - s.grainsToday;
    return Container(
      decoration: BoxDecoration(color: deepPine, borderRadius: BorderRadius.circular(26)),
      padding: const EdgeInsets.all(22),
      child: LayoutBuilder(
        builder: (context, box) {
          final wide = box.maxWidth > 520;
          final ring = Semantics(
            label: 'Собрано ${s.grainsToday} из ${s.dailyGoal}',
            excludeSemantics: true,
            child: GoalGrains(
              filled: s.grainsToday,
              goal: s.dailyGoal,
              size: wide ? 210 : 190,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('${s.grainsToday}', style: text.displaySmall?.copyWith(color: light, height: 1)),
                  Text('из ${s.dailyGoal}', style: text.bodySmall?.copyWith(color: soft)),
                ],
              ),
            ),
          );
          final words = Column(
            crossAxisAlignment: wide ? CrossAxisAlignment.start : CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                s.goalReached
                    ? 'Цель на сегодня собрана'
                    : s.grainsToday == 0
                    ? 'Соберите первую крупицу'
                    : 'До цели ${grainsText(left)}',
                textAlign: wide ? TextAlign.start : TextAlign.center,
                style: text.headlineMedium?.copyWith(color: light),
              ),
              const SizedBox(height: 8),
              Text(
                s.streak == 0
                    ? 'Один урок занимает около трёх минут.'
                    : '${daysText(s.streak)} подряд. ${s.grainsToday == 0 ? 'Продолжите серию сегодня.' : 'Сегодняшний день уже в серии.'}',
                textAlign: wide ? TextAlign.start : TextAlign.center,
                style: text.bodyMedium?.copyWith(color: soft),
              ),
            ],
          );
          return wide
              ? Row(
                  children: [
                    ring,
                    const SizedBox(width: 32),
                    Expanded(child: words),
                  ],
                )
              : Column(children: [ring, const SizedBox(height: 18), words]);
        },
      ),
    );
  }
}

class _ContinueTile extends StatelessWidget {
  const _ContinueTile({required this.course, required this.lesson});
  final Course course;
  final Lesson lesson;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Tile(
      padding: EdgeInsets.zero,
      onTap: () =>
          Navigator.of(context).push(MaterialPageRoute(builder: (_) => CourseScreen(course: course))),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 104,
              child: CourseCover(course: course, progress: AppScope.of(context).progressOf(course)),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      course.title,
                      style: t.textTheme.labelMedium?.copyWith(color: courseInk(context, course.color)),
                    ),
                    const SizedBox(height: 4),
                    Text(lesson.title, style: t.textTheme.titleLarge),
                    const SizedBox(height: 14),
                    FilledButton(
                      onPressed: () => openLesson(context, course, lesson),
                      child: Text('Начать, ${lesson.minutes} мин'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile({required this.due});
  final int due;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Tile(
      onTap: () => Shell.go(context, 2),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  due == 0 ? 'Повторять пока нечего' : 'Повторить: ${cardsText(due)}',
                  style: t.textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  due == 0
                      ? 'Карточки появятся на следующий день после урока.'
                      : 'Сегодня лучший момент, чтобы их вспомнить.',
                  style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Icon(Icons.arrow_forward, color: t.colorScheme.primary),
        ],
      ),
    );
  }
}

class WeekChart extends StatelessWidget {
  const WeekChart({super.key});
  static const _names = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final t = Theme.of(context);
    final days = s.week;
    final top = days.map(s.grainsOn).fold(s.dailyGoal, (a, b) => a > b ? a : b);
    return Tile(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final (i, day) in days.indexed)
            Expanded(
              child: Semantics(
                label: '${_names[i]}: ${grainsText(s.grainsOn(day))}',
                excludeSemantics: true,
                child: Column(
                  children: [
                    Text(s.grainsOn(day) == 0 ? '' : '${s.grainsOn(day)}', style: t.textTheme.labelMedium),
                    const SizedBox(height: 6),
                    Container(
                      width: 26,
                      height: 6 + 84 * s.grainsOn(day) / top,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: s.grainsOn(day) == 0
                            ? t.colorScheme.surfaceContainer
                            : s.grainsOn(day) >= s.dailyGoal
                            ? grainGold
                            : t.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _names[i],
                      style: day == s.today
                          ? t.textTheme.labelMedium?.copyWith(color: t.colorScheme.primary)
                          : t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
