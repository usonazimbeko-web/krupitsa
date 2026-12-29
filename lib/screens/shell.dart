import 'package:material_ui/material_ui.dart';

import '../state.dart';
import 'catalog.dart';
import 'home.dart';
import 'profile.dart';
import 'review.dart';

/// Четыре раздела: панель снизу на телефоне, сбоку на широком экране.
class Shell extends StatefulWidget {
  const Shell({super.key});

  static void go(BuildContext context, int tab) =>
      context.findAncestorStateOfType<_ShellState>()!.select(tab);

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _tab = 0;
  void select(int i) => setState(() => _tab = i);

  static const _items = [
    (Icons.wb_sunny_outlined, Icons.wb_sunny, 'Сегодня'),
    (Icons.menu_book_outlined, Icons.menu_book, 'Курсы'),
    (Icons.style_outlined, Icons.style, 'Повторение'),
    (Icons.person_outline, Icons.person, 'Профиль'),
  ];

  Widget _icon(IconData icon, int i, int due) =>
      Badge(isLabelVisible: i == 2 && due > 0, label: Text('$due'), child: Icon(icon));

  @override
  Widget build(BuildContext context) {
    final due = AppScope.of(context).dueCards.length;
    final width = MediaQuery.sizeOf(context).width;
    final t = Theme.of(context);
    final page = SafeArea(
      bottom: false,
      child: switch (_tab) {
        0 => const HomeScreen(),
        1 => const CatalogScreen(),
        2 => const ReviewScreen(),
        _ => const ProfileScreen(),
      },
    );
    if (width < 760) {
      return Scaffold(
        body: page,
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: select,
          destinations: [
            for (final (i, (icon, active, label)) in _items.indexed)
              NavigationDestination(
                icon: _icon(icon, i, due),
                selectedIcon: _icon(active, i, due),
                label: label,
              ),
          ],
        ),
      );
    }
    final extended = width >= 1100;
    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            extended: extended,
            minExtendedWidth: 220,
            labelType: extended ? NavigationRailLabelType.none : NavigationRailLabelType.all,
            selectedIndex: _tab,
            onDestinationSelected: select,
            leading: Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.grain, color: t.colorScheme.primary, size: 28),
                  if (extended) ...[
                    const SizedBox(width: 10),
                    Text('Крупица', style: t.textTheme.titleLarge),
                  ],
                ],
              ),
            ),
            destinations: [
              for (final (i, (icon, active, label)) in _items.indexed)
                NavigationRailDestination(
                  icon: _icon(icon, i, due),
                  selectedIcon: _icon(active, i, due),
                  label: Text(label),
                ),
            ],
          ),
          VerticalDivider(width: 1, color: t.colorScheme.outlineVariant),
          Expanded(child: page),
        ],
      ),
    );
  }
}
