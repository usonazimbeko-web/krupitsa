import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/onboarding.dart';
import 'screens/shell.dart';
import 'state.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(['Onest'], await rootBundle.loadString('assets/fonts/OFL.txt'));
  });
  final state = AppState(await SharedPreferences.getInstance());
  runApp(KrupitsaApp(state: state));
}

class KrupitsaApp extends StatelessWidget {
  const KrupitsaApp({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) => AppScope(
    state: state,
    child: Builder(
      builder: (context) {
        final s = AppScope.of(context);
        return MaterialApp(
          title: 'Крупица',
          debugShowCheckedModeBanner: false,
          theme: buildTheme(Brightness.light),
          darkTheme: buildTheme(Brightness.dark),
          themeMode: s.themeMode,
          home: s.onboarded ? const Shell() : const OnboardingScreen(),
        );
      },
    ),
  );
}
