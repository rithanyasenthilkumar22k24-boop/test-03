import 'package:material_ui/material_ui.dart';

import '../admin/admin_dashboard_screen.dart';
import '../authentication/login_screen.dart';
import '../providers/adoption_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/dog_provider.dart';
import '../utilities/app_constants.dart';
import 'favorites_screen.dart';
import 'home_screen.dart';
import 'requests_screen.dart';

/// Top-level responsive navigation shell adapting between Android mobile
/// (NavigationBar) and Chrome desktop/tablet (NavigationRail).
class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    required this.dogProvider,
    required this.adoptionProvider,
    required this.authProvider,
  });

  final DogProvider dogProvider;
  final AdoptionProvider adoptionProvider;
  final AuthProvider authProvider;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        dogProvider: widget.dogProvider,
        adoptionProvider: widget.adoptionProvider,
      ),
      FavoritesScreen(
        dogProvider: widget.dogProvider,
        adoptionProvider: widget.adoptionProvider,
      ),
      RequestsScreen(adoptionProvider: widget.adoptionProvider),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final useRail = constraints.maxWidth >= 800;
        return Scaffold(
          appBar: AppBar(
            title: Row(
              children: [
                Icon(
                  Icons.pets,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                const Text(AppConstants.appName),
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'Admin Dashboard',
                icon: const Icon(Icons.admin_panel_settings_outlined),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => AdminDashboardScreen(
                        dogProvider: widget.dogProvider,
                        adoptionProvider: widget.adoptionProvider,
                      ),
                    ),
                  );
                },
              ),
              IconButton(
                tooltip: 'Sign In',
                icon: const Icon(Icons.person_outline),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          LoginScreen(authProvider: widget.authProvider),
                    ),
                  );
                },
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: Row(
            children: [
              if (useRail)
                NavigationRail(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: (index) =>
                      setState(() => _selectedIndex = index),
                  labelType: NavigationRailLabelType.all,
                  destinations: const [
                    NavigationRailDestination(
                      icon: Icon(Icons.pets_outlined),
                      selectedIcon: Icon(Icons.pets),
                      label: Text('Adopt'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.favorite_border),
                      selectedIcon: Icon(Icons.favorite),
                      label: Text('Favorites'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.assignment_outlined),
                      selectedIcon: Icon(Icons.assignment),
                      label: Text('Requests'),
                    ),
                  ],
                ),
              Expanded(child: pages[_selectedIndex]),
            ],
          ),
          bottomNavigationBar: useRail
              ? null
              : NavigationBar(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: (index) =>
                      setState(() => _selectedIndex = index),
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.pets_outlined),
                      selectedIcon: Icon(Icons.pets),
                      label: 'Adopt',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.favorite_border),
                      selectedIcon: Icon(Icons.favorite),
                      label: 'Favorites',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.assignment_outlined),
                      selectedIcon: Icon(Icons.assignment),
                      label: 'Requests',
                    ),
                  ],
                ),
        );
      },
    );
  }
}
