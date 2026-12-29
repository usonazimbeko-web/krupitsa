import 'package:material_ui/material_ui.dart';

import '../state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'shell.dart';

class ReviewScreen extends StatefulWidget {
  const ReviewScreen({super.key});

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  bool _open = false;
  int _done = 0;

  void _answer(DueCard card, bool remembered) {
    AppScope.read(context).reviewCard(card.id, remembered: remembered);
    setState(() {
      _open = false;
      _done++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final t = Theme.of(context);
    final due = s.dueCards;
    if (due.isEmpty) return _empty(context, s, t);
    final card = due.first;
    final ink = courseInk(context, card.course.color);
    final level = s.cardProgress(card.id)!.level;
    final nextDays = reviewIntervals[(level + 1).clamp(0, reviewIntervals.length - 1)];
    return PageBody(
      maxWidth: 620,
      children: [
        Text('Повторение', style: t.textTheme.headlineMedium),
        const SizedBox(height: 14),
        ThinProgress(value: _done / (_done + due.length)),
        const SizedBox(height: 8),
        Text(
          'Осталось: ${cardsText(due.length)}',
          style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 20),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: Tile(
            key: ValueKey(card.id),
            padding: const EdgeInsets.all(26),
            onTap: _open ? null : () => setState(() => _open = true),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 250, minWidth: double.infinity),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(card.course.title, style: t.textTheme.labelMedium?.copyWith(color: ink)),
                  const SizedBox(height: 12),
                  Text(card.card.front, style: t.textTheme.headlineMedium),
                  const SizedBox(height: 20),
                  if (_open) ...[
                    const Divider(),
                    const SizedBox(height: 20),
                    Text(card.card.back, style: t.textTheme.bodyLarge),
                  ] else
                    Text(
                      'Сначала вспомните ответ сами, потом откройте его.',
                      style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant),
                    ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        if (!_open)
          FilledButton(onPressed: () => setState(() => _open = true), child: const Text('Показать ответ'))
        else
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _Answer(
                  'через ${daysText(1)}',
                  OutlinedButton(onPressed: () => _answer(card, false), child: const Text('Не помню')),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _Answer(
                  'через ${daysText(nextDays)}',
                  FilledButton(onPressed: () => _answer(card, true), child: const Text('Помню')),
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _empty(BuildContext context, AppState s, ThemeData t) {
    final next = s.nextReviewDay;
    final days = next?.difference(s.today).inHours;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            children: [
              Icon(
                _done > 0 ? Icons.check_circle_outline : Icons.style_outlined,
                size: 56,
                color: t.colorScheme.primary,
              ),
              const SizedBox(height: 18),
              Text(
                _done > 0 ? 'На сегодня всё' : 'Карточек на сегодня нет',
                textAlign: TextAlign.center,
                style: t.textTheme.headlineMedium,
              ),
              const SizedBox(height: 10),
              Text(
                days == null
                    ? 'Пройдите урок, и его главные мысли появятся здесь на следующий день.'
                    : 'Следующие карточки через ${daysText((days / 24).round())}.',
                textAlign: TextAlign.center,
                style: t.textTheme.bodyLarge?.copyWith(color: t.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 26),
              FilledButton(onPressed: () => Shell.go(context, 1), child: const Text('Выбрать урок')),
            ],
          ),
        ),
      ),
    );
  }
}

class _Answer extends StatelessWidget {
  const _Answer(this.when, this.button);
  final String when;
  final Widget button;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      button,
      const SizedBox(height: 6),
      Text(
        'Вернётся $when',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
    ],
  );
}
