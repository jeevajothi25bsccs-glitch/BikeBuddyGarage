import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'core/widgets/garage_scope.dart';
import 'features/dashboard/dashboard_screen.dart';
import 'features/guides/guides_screen.dart';
import 'features/mechanics/mechanics_screen.dart';
import 'features/services/services_screen.dart';
import 'features/profile/profile_screen.dart';
import 'state/garage_controller.dart';

class BikeBuddyGarageApp extends StatefulWidget {
  const BikeBuddyGarageApp({super.key, required this.controller});

  final GarageController controller;

  @override
  State<BikeBuddyGarageApp> createState() => _BikeBuddyGarageAppState();
}

class _BikeBuddyGarageAppState extends State<BikeBuddyGarageApp> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return GarageScope(
      controller: widget.controller,
      child: ListenableBuilder(
        listenable: widget.controller,
        builder: (BuildContext context, Widget? child) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'BikeBuddyGarage',
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: widget.controller.settings.flutterThemeMode,
            home: _MainShell(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (int index) =>
                  setState(() => _selectedIndex = index),
            ),
          );
        },
      ),
    );
  }
}

class _MainShell extends StatelessWidget {
  const _MainShell({
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: selectedIndex,
        children: <Widget>[
          DashboardScreen(onNavigate: onDestinationSelected),
          const ServicesScreen(),
          const GuidesScreen(),
          const MechanicsScreen(),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: onDestinationSelected,
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.two_wheeler_outlined),
            selectedIcon: Icon(Icons.two_wheeler),
            label: 'Garage',
          ),
          NavigationDestination(
            icon: Icon(Icons.build_outlined),
            selectedIcon: Icon(Icons.build),
            label: 'Services',
          ),
          NavigationDestination(
            icon: Icon(Icons.play_circle_outlined),
            selectedIcon: Icon(Icons.play_circle),
            label: 'Guides',
          ),
          NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront),
            label: 'Mechanics',
          ),
          NavigationDestination(
            icon: Icon(Icons.tune_outlined),
            selectedIcon: Icon(Icons.tune),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
