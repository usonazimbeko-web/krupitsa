import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/grains.dart';

void openLesson(BuildContext context, Course course, Lesson lesson) => Navigator.of(context).push(
  MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) => LessonScreen(course: course, lesson: lesson),
  ),
);

class LessonScreen extends StatefulWidget {
  const LessonScreen({super.key, required this.course, required this.lesson});
  final Course course;
  final Lesson lesson;

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  /// Вопрос с ошибкой возвращается в конец очереди один раз.
  late final List<LessonStep> _queue = [...widget.lesson.steps];
  final Set<LessonStep> _missed = {};
  int _index = 0;
  int _grains = 0;
  int _right = 0;
  int? _choice;
  List<String> _order = [];
  bool _checked = false;
  bool _finished = false;

  LessonStep get _step => _queue[_index];
  int get _questions => widget.lesson.steps.whereType<QuestionStep>().length;

  bool get _correct => switch (_step) {
    ChoiceStep s => _choice == s.correct,
    OrderStep s => _sameOrder(s.items, _order),
    InfoStep() => true,
  };

  static bool _sameOrder(List<String> a, List<String> b) =>
      a.length == b.length && [for (var i = 0; i < a.length; i++) a[i] == b[i]].every((x) => x);

  bool get _canSubmit => switch (_step) {
    ChoiceStep() => _choice != null,
    OrderStep s => _order.length == s.items.length,
    InfoStep() => true,
  };

  void _submit() {
    if (!_canSubmit) return;
    final step = _step;
    if (step is QuestionStep && !_checked) {
      HapticFeedback.lightImpact();
      setState(() {
        _checked = true;
        if (_correct) {
          _grains += 2;
          if (!_missed.contains(step)) _right++;
        } else if (_missed.add(step)) {
          _queue.add(step);
        }
      });
      return;
    }
    if (step is InfoStep) _grains++;
    if (_index == _queue.length - 1) {
      AppScope.read(context).completeLesson(widget.lesson, _grains);
      setState(() => _finished = true);
      return;
    }
    setState(() {
      _index++;
      _choice = null;
      _order = [];
      _checked = false;
    });
  }

  Future<void> _close() async {
    if (_index == 0 && !_checked) {
      Navigator.of(context).pop();
      return;
    }
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Выйти из урока?'),
        content: const Text('Прогресс этого урока не сохранится.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Выйти')),
          FilledButton(onPressed: () => Navigator.pop(context, false), child: const Text('Продолжить урок')),
        ],
      ),
    );
    if (leave == true && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) return _Result(widget.course, widget.lesson, _grains, _right, _questions);
    final t = Theme.of(context);
    final ink = courseInk(context, widget.course.color);
    final step = _step;
    return PopScope(
      canPop: _index == 0 && !_checked,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 24, 0),
                child: Row(
                  children: [
                    IconButton(tooltip: 'Закрыть урок', onPressed: _close, icon: const Icon(Icons.close)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Semantics(
                        label: 'Шаг ${_index + 1} из ${_queue.length}',
                        child: ThinProgress(
                          value: (_index + (_checked ? 1 : 0)) / _queue.length,
                          color: ink,
                          height: 8,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 600),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        child: KeyedSubtree(
                          key: ValueKey(_index),
                          child: SizedBox(
                            width: double.infinity,
                            child: switch (step) {
                              InfoStep s => _InfoView(s, ink),
                              ChoiceStep s => _ChoiceView(
                                s,
                                _choice,
                                _checked,
                                _checked ? null : (i) => setState(() => _choice = i),
                              ),
                              OrderStep s => _OrderView(
                                s,
                                _order,
                                _checked,
                                onAdd: (x) => setState(() => _order.add(x)),
                                onRemove: (x) => setState(() => _order.remove(x)),
                              ),
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              _bottomBar(t, step),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bottomBar(ThemeData t, LessonStep step) {
    final s = t.colorScheme;
    final ok = _correct;
    final fg = ok ? s.onPrimaryContainer : s.onErrorContainer;
    final showFeedback = _checked && step is QuestionStep;
    return Container(
      width: double.infinity,
      color: showFeedback ? (ok ? s.primaryContainer : s.errorContainer) : null,
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showFeedback)
                Semantics(
                  liveRegion: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(ok ? Icons.check_circle : Icons.info, color: fg, size: 22),
                          const SizedBox(width: 8),
                          Text(
                            ok ? 'Верно, +2 крупицы' : 'Пока нет',
                            style: t.textTheme.titleMedium?.copyWith(color: fg),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(step.explanation, style: t.textTheme.bodyMedium?.copyWith(color: fg)),
                      const SizedBox(height: 14),
                    ],
                  ),
                ),
              FilledButton(
                autofocus: true,
                onPressed: _canSubmit ? _submit : null,
                child: Text(
                  step is InfoStep
                      ? 'Дальше'
                      : _checked
                      ? 'Продолжить'
                      : 'Проверить',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoView extends StatelessWidget {
  const _InfoView(this.step, this.ink);
  final InfoStep step;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(step.title, style: t.textTheme.displaySmall),
        const SizedBox(height: 18),
        Text(step.body, style: t.textTheme.bodyLarge),
        if (step.example case final e?) ...[
          const SizedBox(height: 24),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: t.colorScheme.surfaceContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Пример', style: t.textTheme.labelMedium?.copyWith(color: ink)),
                const SizedBox(height: 4),
                Text(e, style: t.textTheme.bodyLarge),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _ChoiceView extends StatelessWidget {
  const _ChoiceView(this.step, this.choice, this.checked, this.onPick);
  final ChoiceStep step;
  final int? choice;
  final bool checked;
  final ValueChanged<int>? onPick;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final s = t.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(step.question, style: t.textTheme.headlineMedium),
        const SizedBox(height: 24),
        for (final (i, option) in step.options.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Builder(
              builder: (context) {
                final picked = choice == i;
                final right = checked && picked && i == step.correct;
                final wrong = checked && picked && i != step.correct;
                final border = wrong ? s.error : (picked ? s.primary : s.outlineVariant);
                return Semantics(
                  button: true,
                  selected: picked,
                  child: Material(
                    color: wrong
                        ? s.errorContainer
                        : (picked ? s.primaryContainer : s.surfaceContainerLowest),
                    clipBehavior: Clip.antiAlias,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: border, width: picked ? 2 : 1),
                    ),
                    child: InkWell(
                      onTap: onPick == null ? null : () => onPick!(i),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 17),
                        child: Row(
                          children: [
                            Expanded(child: Text(option, style: t.textTheme.titleMedium)),
                            if (right) Icon(Icons.check, color: s.primary),
                            if (wrong) Icon(Icons.close, color: s.error),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _OrderView extends StatelessWidget {
  const _OrderView(this.step, this.order, this.checked, {required this.onAdd, required this.onRemove});
  final OrderStep step;
  final List<String> order;
  final bool checked;
  final ValueChanged<String> onAdd;
  final ValueChanged<String> onRemove;

  /// Постоянный «перемешанный» порядок, который никогда не совпадает с верным.
  List<String> get _shuffled {
    final n = step.items.length;
    return [for (var i = 0; i < n; i++) step.items[(i * (n - 1) + 2) % n]];
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final s = t.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(step.question, style: t.textTheme.headlineMedium),
        const SizedBox(height: 6),
        Text(
          'Нажимайте на пункты в нужном порядке',
          style: t.textTheme.bodyMedium?.copyWith(color: s.onSurfaceVariant),
        ),
        const SizedBox(height: 22),
        for (final item in _shuffled)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Builder(
              builder: (context) {
                final pos = order.indexOf(item);
                final placed = pos >= 0;
                final wrong = checked && step.items.indexOf(item) != pos;
                return Semantics(
                  button: true,
                  selected: placed,
                  child: Material(
                    color: wrong
                        ? s.errorContainer
                        : (placed ? s.primaryContainer : s.surfaceContainerLowest),
                    clipBehavior: Clip.antiAlias,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: wrong ? s.error : (placed ? s.primary : s.outlineVariant),
                        width: placed ? 2 : 1,
                      ),
                    ),
                    child: InkWell(
                      onTap: checked ? null : () => placed ? onRemove(item) : onAdd(item),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        child: Row(
                          children: [
                            Container(
                              width: 30,
                              height: 30,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: placed ? (wrong ? s.error : s.primary) : null,
                                border: placed ? null : Border.all(color: s.outline),
                              ),
                              child: placed
                                  ? Text(
                                      '${pos + 1}',
                                      style: t.textTheme.labelMedium?.copyWith(
                                        color: wrong ? s.onError : s.onPrimary,
                                      ),
                                    )
                                  : null,
                            ),
                            const SizedBox(width: 14),
                            Expanded(child: Text(item, style: t.textTheme.titleMedium)),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _Result extends StatelessWidget {
  const _Result(this.course, this.lesson, this.grains, this.right, this.questions);
  final Course course;
  final Lesson lesson;
  final int grains;
  final int right;
  final int questions;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final text = Theme.of(context).textTheme;
    const light = Color(0xFFF3F8F5);
    const soft = Color(0xFFB9D3CA);
    final next = s.nextLesson(course);
    return Scaffold(
      backgroundColor: deepPine,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: GoalGrains(
                      filled: s.grainsToday,
                      goal: s.dailyGoal,
                      size: 230,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('+$grains', style: text.displaySmall?.copyWith(color: grainGold, height: 1.1)),
                          Text(
                            'сегодня ${s.grainsToday} из ${s.dailyGoal}',
                            style: text.bodySmall?.copyWith(color: soft),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                  Text(
                    s.goalReached ? 'Дневная цель собрана' : 'Урок пройден',
                    textAlign: TextAlign.center,
                    style: text.displaySmall?.copyWith(color: light),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'С первой попытки: $right из $questions. Карточки урока вернутся завтра, чтобы вы их не забыли.',
                    textAlign: TextAlign.center,
                    style: text.bodyLarge?.copyWith(color: soft),
                  ),
                  const SizedBox(height: 32),
                  if (next != null)
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: grainGold,
                        foregroundColor: const Color(0xFF2B1D00),
                      ),
                      onPressed: () => Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          fullscreenDialog: true,
                          builder: (_) => LessonScreen(course: course, lesson: next),
                        ),
                      ),
                      child: Text('Дальше: ${next.title}', textAlign: TextAlign.center),
                    ),
                  const SizedBox(height: 10),
                  TextButton(
                    style: TextButton.styleFrom(foregroundColor: light, minimumSize: const Size(64, 50)),
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Закончить'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
