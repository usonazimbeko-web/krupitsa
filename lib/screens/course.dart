import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/grains.dart';
import 'lesson.dart';

class CourseScreen extends StatelessWidget {
  const CourseScreen({super.key, required this.course});
  final Course course;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final t = Theme.of(context);
    final next = s.nextLesson(course);
    return Scaffold(
      body: Column(
        children: [
          SizedBox(
            height: 190 + MediaQuery.paddingOf(context).top,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CourseCover(course: course, progress: s.progressOf(course)),
                SafeArea(
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: IconButton(
                        tooltip: 'Назад',
                        style: IconButton.styleFrom(
                          backgroundColor: deepPine,
                          foregroundColor: const Color(0xFFF3F8F5),
                        ),
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.arrow_back),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: PageBody(
              maxWidth: 680,
              children: [
                Text(course.title, style: t.textTheme.headlineMedium),
                const SizedBox(height: 8),
                Text(
                  course.summary,
                  style: t.textTheme.bodyLarge?.copyWith(color: t.colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: 18),
                ThinProgress(value: s.progressOf(course), color: courseInk(context, course.color)),
                const SizedBox(height: 8),
                Text(
                  'Пройдено ${s.completedIn(course)} из ${course.lessons.length}, всего ${course.minutes} мин',
                  style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: 20),
                for (final (i, l) in course.lessons.indexed) ...[
                  if (i > 0) const Divider(),
                  _LessonRow(
                    course: course,
                    lesson: l,
                    number: i + 1,
                    done: s.completed.contains(l.id),
                    isNext: l == next,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LessonRow extends StatelessWidget {
  const _LessonRow({
    required this.course,
    required this.lesson,
    required this.number,
    required this.done,
    required this.isNext,
  });
  final Course course;
  final Lesson lesson;
  final int number;
  final bool done;
  final bool isNext;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final ink = courseInk(context, course.color);
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => openLesson(context, course, lesson),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 6),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done ? course.color : null,
                border: done
                    ? null
                    : Border.all(color: isNext ? ink : t.colorScheme.outlineVariant, width: 2),
              ),
              child: done
                  ? const Icon(Icons.check, color: Color(0xFFF8FBF9), size: 20, semanticLabel: 'Пройден')
                  : Text(
                      '$number',
                      style: t.textTheme.titleSmall?.copyWith(
                        color: isNext ? ink : t.colorScheme.onSurfaceVariant,
                      ),
                    ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(lesson.title, style: t.textTheme.titleMedium),
                  Text(
                    '${lesson.minutes} мин',
                    style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            if (isNext)
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size(64, 44)),
                onPressed: () => openLesson(context, course, lesson),
                child: const Text('Начать'),
              )
            else if (done)
              Text('Повторить', style: t.textTheme.labelMedium?.copyWith(color: ink)),
          ],
        ),
      ),
    );
  }
}
