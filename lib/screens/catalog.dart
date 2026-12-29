import 'package:material_ui/material_ui.dart';

import '../data/courses.dart';
import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/grains.dart';
import 'course.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  String? _category;
  String _query = '';

  bool _matches(Course c) {
    if (_category != null && c.category != _category) return false;
    final q = _query.trim().toLowerCase();
    return q.isEmpty ||
        c.title.toLowerCase().contains(q) ||
        c.summary.toLowerCase().contains(q) ||
        c.lessons.any((l) => l.title.toLowerCase().contains(q));
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final categories = {for (final c in courses) c.category};
    final found = courses.where(_matches).toList();
    return PageBody(
      children: [
        Text('Курсы', style: t.textTheme.headlineMedium),
        const SizedBox(height: 16),
        TextField(
          onChanged: (v) => setState(() => _query = v),
          style: t.textTheme.bodyLarge,
          decoration: InputDecoration(
            hintText: 'Найти курс или урок',
            prefixIcon: const Icon(Icons.search),
            filled: true,
            fillColor: t.colorScheme.surfaceContainerLowest,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: t.colorScheme.outlineVariant),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: t.colorScheme.primary, width: 2),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final c in [null, ...categories])
              ChoiceChip(
                label: Text(c ?? 'Все'),
                labelStyle: t.textTheme.labelMedium,
                selected: _category == c,
                showCheckmark: false,
                selectedColor: t.colorScheme.primaryContainer,
                backgroundColor: t.colorScheme.surfaceContainerLowest,
                side: BorderSide(
                  color: _category == c ? t.colorScheme.primary : t.colorScheme.outlineVariant,
                ),
                onSelected: (_) => setState(() => _category = c),
              ),
          ],
        ),
        const SizedBox(height: 20),
        if (found.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 40),
            child: Text(
              'Ничего не нашлось. Попробуйте другое слово или снимите фильтр.',
              textAlign: TextAlign.center,
              style: t.textTheme.bodyLarge,
            ),
          ),
        LayoutBuilder(
          builder: (context, box) {
            final columns = box.maxWidth > 900
                ? 3
                : box.maxWidth > 560
                ? 2
                : 1;
            const gap = 16.0;
            final w = (box.maxWidth - gap * (columns - 1)) / columns;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final c in found)
                  SizedBox(
                    width: w,
                    child: _CourseCard(course: c, compact: columns == 1),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _CourseCard extends StatelessWidget {
  const _CourseCard({required this.course, required this.compact});
  final Course course;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final t = Theme.of(context);
    final done = s.completedIn(course);
    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(course.title, style: t.textTheme.titleMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
        const SizedBox(height: 4),
        Text(
          course.summary,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 12),
        Text(
          done == 0
              ? '${lessonsText(course.lessons.length)}, ${course.minutes} мин'
              : done == course.lessons.length
              ? 'Курс пройден'
              : 'Пройдено $done из ${course.lessons.length}',
          style: t.textTheme.labelMedium?.copyWith(color: courseInk(context, course.color)),
        ),
      ],
    );
    final cover = CourseCover(course: course, progress: s.progressOf(course));
    return Tile(
      padding: EdgeInsets.zero,
      onTap: () =>
          Navigator.of(context).push(MaterialPageRoute(builder: (_) => CourseScreen(course: course))),
      child: compact
          ? IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(width: 104, child: cover),
                  Expanded(
                    child: Padding(padding: const EdgeInsets.all(16), child: info),
                  ),
                ],
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(height: 124, child: cover),
                SizedBox(
                  height: 142,
                  child: Padding(padding: const EdgeInsets.all(16), child: info),
                ),
              ],
            ),
    );
  }
}
