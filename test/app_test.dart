import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:krupitsa/data/courses.dart';
import 'package:krupitsa/main.dart';
import 'package:krupitsa/models.dart';
import 'package:krupitsa/state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppState> pumpApp(WidgetTester tester, Size size, {bool demo = false, ThemeMode? theme}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
  final state = AppState(await SharedPreferences.getInstance());
  if (demo) state.loadDemo();
  if (theme != null) state.setTheme(theme);
  await tester.pumpWidget(KrupitsaApp(state: state));
  await tester.pumpAndSettle();
  return state;
}

Future<void> tapText(WidgetTester tester, String text) async {
  final f = find.text(text).last;
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    final loader = FontLoader('Onest');
    for (final w in [400, 500, 600, 700, 800]) {
      loader.addFont(rootBundle.load('assets/fonts/Onest-$w.ttf'));
    }
    await loader.load();
  });

  testWidgets('первый запуск, урок с ошибкой и результат', (tester) async {
    final state = await pumpApp(tester, const Size(390, 844));
    await tapText(tester, 'Выбрать цель на день');
    await tapText(tester, 'Начать учиться');
    expect(find.text('Соберите первую крупицу'), findsOneWidget);

    await tapText(tester, 'Начать, 3 мин');
    final lesson = courses.first.lessons.first;
    var mistake = false;
    final queue = [...lesson.steps];
    for (var i = 0; i < queue.length; i++) {
      final step = queue[i];
      if (step is InfoStep) {
        expect(find.text(step.title), findsOneWidget);
        await tapText(tester, 'Дальше');
      } else if (step is ChoiceStep) {
        if (!mistake) {
          mistake = true;
          queue.add(step);
          await tapText(tester, step.options[(step.correct + 1) % step.options.length]);
          await tapText(tester, 'Проверить');
          expect(find.text('Пока нет'), findsOneWidget);
        } else {
          await tapText(tester, step.options[step.correct]);
          await tapText(tester, 'Проверить');
          expect(find.text('Верно, +2 крупицы'), findsOneWidget);
        }
        await tapText(tester, 'Продолжить');
      }
    }
    expect(find.text('Урок пройден'), findsOneWidget);
    expect(find.textContaining('С первой попытки: 1 из 2'), findsOneWidget);
    expect(state.completed, {lesson.id});
    expect(state.grainsToday, 6);
    await tapText(tester, 'Закончить');
    expect(find.text('Вспоминать, а не перечитывать'), findsOneWidget);
  });

  testWidgets('задание на порядок', (tester) async {
    await pumpApp(tester, const Size(390, 844), demo: true);
    await tapText(tester, 'Курсы');
    await tapText(tester, 'Искусственный интеллект');
    await tapText(tester, 'Начать');
    await tapText(tester, 'Дальше');
    await tapText(tester, 'Дальше');
    final step = courses.firstWhere((c) => c.id == 'ai').lessons.first.steps.whereType<OrderStep>().first;
    for (final item in step.items) {
      await tapText(tester, item);
    }
    await tapText(tester, 'Проверить');
    expect(find.text('Верно, +2 крупицы'), findsOneWidget);
  });

  testWidgets('повторение всех карточек', (tester) async {
    final state = await pumpApp(tester, const Size(390, 844), demo: true);
    final n = state.dueCards.length;
    expect(n, greaterThan(2));
    await tapText(tester, 'Повторение');
    for (var i = 0; i < n; i++) {
      await tapText(tester, 'Показать ответ');
      await tapText(tester, 'Помню');
    }
    expect(find.text('На сегодня всё'), findsOneWidget);
  });

  testWidgets('поиск в каталоге', (tester) async {
    await pumpApp(tester, const Size(1280, 800), demo: true);
    await tapText(tester, 'Курсы');
    await tester.enterText(find.byType(TextField), 'фишинг');
    await tester.pumpAndSettle();
    expect(find.text('Цифровая безопасность'), findsOneWidget);
    expect(find.text('Личные финансы'), findsNothing);
    await tester.enterText(find.byType(TextField), 'ъъъ');
    await tester.pumpAndSettle();
    expect(find.textContaining('Ничего не нашлось'), findsOneWidget);
  });

  // Любое переполнение вёрстки роняет тест.
  for (final size in const [Size(320, 568), Size(390, 844), Size(800, 1100), Size(1440, 900)]) {
    for (final theme in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets('экраны помещаются ${size.width.toInt()} ${theme.name}', (tester) async {
        await pumpApp(tester, size, demo: true, theme: theme);
        for (final tab in ['Курсы', 'Повторение', 'Профиль', 'Сегодня']) {
          await tapText(tester, tab);
        }
      });
    }
  }
}
