import 'package:material_ui/material_ui.dart';

import '../data/courses.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/grains.dart';

const goals = [
  (6, 'Спокойно', 'Один урок в день'),
  (12, 'Уверенно', 'Два урока в день'),
  (18, 'Интенсивно', 'Три урока в день'),
];

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _goal = 12;
  bool _choosing = false;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width > 860;
    final cover = CourseCover(course: courses.first, progress: _choosing ? _goal / 20 : 0.22);
    final content = AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: _choosing ? _goalStep(context) : _welcome(context),
    );
    return Scaffold(
      body: wide
          ? Row(
              children: [
                Expanded(child: cover),
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 480),
                      child: SingleChildScrollView(padding: const EdgeInsets.all(32), child: content),
                    ),
                  ),
                ),
              ],
            )
          : Column(
              children: [
                Expanded(child: cover),
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.78),
                  child: SafeArea(
                    top: false,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                      child: content,
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _welcome(BuildContext context) {
    final t = Theme.of(context);
    return Column(
      key: const ValueKey('welcome'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Крупица', style: t.textTheme.titleLarge?.copyWith(color: t.colorScheme.primary)),
        const SizedBox(height: 12),
        Text('Большие знания собираются по крупицам', style: t.textTheme.displaySmall),
        const SizedBox(height: 14),
        Text(
          'Уроки по 2–3 минуты, вопросы сразу после теории и повторение в нужный день.',
          style: t.textTheme.bodyLarge?.copyWith(color: t.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 28),
        FilledButton(
          onPressed: () => setState(() => _choosing = true),
          child: const Text('Выбрать цель на день'),
        ),
      ],
    );
  }

  Widget _goalStep(BuildContext context) {
    final t = Theme.of(context);
    return Column(
      key: const ValueKey('goal'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Сколько крупиц в день?', style: t.textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(
          'Крупица — это прочитанная карточка или повторение. За верный ответ дают две.',
          style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 20),
        for (final (n, title, hint) in goals)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: GoalOption(
              grains: n,
              title: title,
              hint: hint,
              selected: _goal == n,
              onTap: () => setState(() => _goal = n),
            ),
          ),
        const SizedBox(height: 14),
        FilledButton(
          onPressed: () => AppScope.read(context).finishOnboarding(_goal),
          child: const Text('Начать учиться'),
        ),
      ],
    );
  }
}

class GoalOption extends StatelessWidget {
  const GoalOption({
    super.key,
    required this.grains,
    required this.title,
    required this.hint,
    required this.selected,
    required this.onTap,
  });
  final int grains;
  final String title;
  final String hint;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final s = t.colorScheme;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? s.primaryContainer : s.surfaceContainerLowest,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: selected ? s.primary : s.outlineVariant, width: selected ? 2 : 1),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: t.textTheme.titleMedium),
                      Text(hint, style: t.textTheme.bodySmall?.copyWith(color: s.onSurfaceVariant)),
                    ],
                  ),
                ),
                Text(grainsText(grains), style: t.textTheme.titleSmall?.copyWith(color: s.primary)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
