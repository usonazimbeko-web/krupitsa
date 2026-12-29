import 'package:material_ui/material_ui.dart';

const grainGold = Color(0xFFF0B13C);
const deepPine = Color(0xFF123B34);

ThemeData buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme = ColorScheme(
    brightness: brightness,
    primary: dark ? const Color(0xFF7FD0BB) : const Color(0xFF0E6B5C),
    onPrimary: dark ? const Color(0xFF06231D) : const Color(0xFFF6FBF8),
    primaryContainer: dark ? const Color(0xFF1C4A40) : const Color(0xFFD6EAE2),
    onPrimaryContainer: dark ? const Color(0xFFD6EFE6) : const Color(0xFF0B3F36),
    secondary: dark ? grainGold : const Color(0xFF8A5B00),
    onSecondary: dark ? const Color(0xFF2B1D00) : const Color(0xFFFFFBF2),
    secondaryContainer: dark ? const Color(0xFF1C4A40) : const Color(0xFFD6EAE2),
    onSecondaryContainer: dark ? const Color(0xFFD6EFE6) : const Color(0xFF0B3F36),
    error: dark ? const Color(0xFFF2A08F) : const Color(0xFFB23A26),
    onError: dark ? const Color(0xFF3B0D05) : const Color(0xFFFFF8F6),
    errorContainer: dark ? const Color(0xFF4C2219) : const Color(0xFFF8DDD6),
    onErrorContainer: dark ? const Color(0xFFFBDDD6) : const Color(0xFF6B1F12),
    surface: dark ? const Color(0xFF101A18) : const Color(0xFFF1F5F2),
    onSurface: dark ? const Color(0xFFE6EEEA) : const Color(0xFF14231F),
    onSurfaceVariant: dark ? const Color(0xFFA3B5AF) : const Color(0xFF4F625C),
    surfaceContainerLowest: dark ? const Color(0xFF182522) : const Color(0xFFFCFEFC),
    surfaceContainer: dark ? const Color(0xFF1D2C28) : const Color(0xFFE6EDE9),
    outline: dark ? const Color(0xFF5E726B) : const Color(0xFF7E918A),
    outlineVariant: dark ? const Color(0xFF2B3B37) : const Color(0xFFD3DEd9),
  );

  TextStyle t(double size, FontWeight w, double height, [double spacing = 0]) => TextStyle(
    fontFamily: 'Onest',
    fontSize: size,
    fontWeight: w,
    height: height,
    letterSpacing: spacing,
    color: scheme.onSurface,
  );

  final text = TextTheme(
    displaySmall: t(36, FontWeight.w800, 1.12, -0.8),
    headlineMedium: t(28, FontWeight.w700, 1.18, -0.5),
    headlineSmall: t(23, FontWeight.w700, 1.25, -0.3),
    titleLarge: t(20, FontWeight.w700, 1.3, -0.2),
    titleMedium: t(17, FontWeight.w600, 1.35),
    titleSmall: t(15, FontWeight.w600, 1.35),
    bodyLarge: t(18, FontWeight.w400, 1.5),
    bodyMedium: t(15, FontWeight.w400, 1.45),
    bodySmall: t(13, FontWeight.w400, 1.4),
    labelLarge: t(16, FontWeight.w600, 1.25),
    labelMedium: t(13, FontWeight.w600, 1.3),
    labelSmall: t(12, FontWeight.w500, 1.3),
  );

  final buttonShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    fontFamily: 'Onest',
    textTheme: text,
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 54),
        shape: buttonShape,
        textStyle: text.labelLarge,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 54),
        shape: buttonShape,
        side: BorderSide(color: scheme.outline),
        textStyle: text.labelLarge,
      ),
    ),
    textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(textStyle: text.labelLarge)),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: scheme.surfaceContainerLowest,
      indicatorColor: scheme.primaryContainer,
      labelTextStyle: WidgetStatePropertyAll(text.labelSmall),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: scheme.surfaceContainerLowest,
      indicatorColor: scheme.primaryContainer,
      selectedLabelTextStyle: text.titleSmall,
      unselectedLabelTextStyle: text.titleSmall?.copyWith(color: scheme.onSurfaceVariant),
    ),
    dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1, thickness: 1),
  );
}

/// Цвет курса, читаемый на текущем фоне.
Color courseInk(BuildContext context, Color color) => Theme.of(context).brightness == Brightness.dark
    ? Color.lerp(color, const Color(0xFFFFFFFF), 0.5)!
    : color;

String plural(int n, String one, String few, String many) {
  final m10 = n % 10, m100 = n % 100;
  if (m10 == 1 && m100 != 11) return '$n $one';
  if (m10 >= 2 && m10 <= 4 && (m100 < 12 || m100 > 14)) return '$n $few';
  return '$n $many';
}

String grainsText(int n) => plural(n, 'крупица', 'крупицы', 'крупиц');
String lessonsText(int n) => plural(n, 'урок', 'урока', 'уроков');
String daysText(int n) => plural(n, 'день', 'дня', 'дней');
String cardsText(int n) => plural(n, 'карточка', 'карточки', 'карточек');
