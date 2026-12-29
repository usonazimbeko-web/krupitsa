import 'package:material_ui/material_ui.dart';

import '../state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'onboarding.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _confirm(
    BuildContext context,
    String title,
    String body,
    String action,
    VoidCallback run,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Отмена')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(action)),
        ],
      ),
    );
    if (ok == true) run();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final t = Theme.of(context);
    final soft = t.colorScheme.onSurfaceVariant;
    return PageBody(
      maxWidth: 760,
      children: [
        Text('Профиль', style: t.textTheme.headlineMedium),
        const SizedBox(height: 18),
        Tile(
          child: Wrap(
            spacing: 32,
            runSpacing: 18,
            children: [
              for (final (value, label) in [
                ('${s.totalGrains}', 'Собрано крупиц'),
                ('${s.streak}', 'Серия дней'),
                ('${s.completed.length}', 'Пройдено уроков'),
                ('${s.cardsLearning}', 'Карточек изучается'),
              ])
                SizedBox(
                  width: 132,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(value, style: t.textTheme.headlineMedium?.copyWith(color: t.colorScheme.primary)),
                      Text(label, style: t.textTheme.bodySmall?.copyWith(color: soft)),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SectionTitle('Достижения'),
        Tile(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
          child: Column(
            children: [
              for (final (i, a) in s.achievements.indexed) ...[
                if (i > 0) const Divider(),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: a.done ? grainGold : t.colorScheme.surfaceContainer,
                        ),
                        child: Icon(a.icon, color: a.done ? const Color(0xFF2B1D00) : soft, size: 22),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(a.title, style: t.textTheme.titleSmall),
                            Text(a.hint, style: t.textTheme.bodySmall?.copyWith(color: soft)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        a.done ? 'Получено' : '${a.current} / ${a.target}',
                        style: t.textTheme.labelMedium?.copyWith(
                          color: a.done ? t.colorScheme.secondary : soft,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SectionTitle('Цель на день'),
        for (final (n, title, hint) in goals)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: GoalOption(
              grains: n,
              title: title,
              hint: hint,
              selected: s.dailyGoal == n,
              onTap: () => s.setGoal(n),
            ),
          ),
        const SectionTitle('Оформление'),
        SegmentedButton<ThemeMode>(
          showSelectedIcon: false,
          style: SegmentedButton.styleFrom(
            minimumSize: const Size(0, 48),
            textStyle: t.textTheme.labelMedium,
          ),
          segments: const [
            ButtonSegment(value: ThemeMode.system, label: Text('Как в системе')),
            ButtonSegment(value: ThemeMode.light, label: Text('Светлое')),
            ButtonSegment(value: ThemeMode.dark, label: Text('Тёмное')),
          ],
          selected: {s.themeMode},
          onSelectionChanged: (v) => s.setTheme(v.first),
        ),
        const SectionTitle('Данные'),
        Text(
          'Прогресс хранится только на этом устройстве.',
          style: t.textTheme.bodyMedium?.copyWith(color: soft),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            OutlinedButton(
              onPressed: () => _confirm(
                context,
                'Включить демо-данные?',
                'Ваш прогресс заменится примером, удобным для показа.',
                'Заменить',
                s.loadDemo,
              ),
              child: const Text('Показать на примере'),
            ),
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: t.colorScheme.error,
                minimumSize: const Size(64, 54),
              ),
              onPressed: () => _confirm(
                context,
                'Сбросить прогресс?',
                'Крупицы, уроки и карточки удалятся без возможности вернуть.',
                'Сбросить',
                s.reset,
              ),
              child: const Text('Сбросить прогресс'),
            ),
          ],
        ),
      ],
    );
  }
}
