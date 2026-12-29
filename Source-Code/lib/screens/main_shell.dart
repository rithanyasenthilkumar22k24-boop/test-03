import 'package:material_ui/material_ui.dart';

import '../providers/adoption_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/dog_provider.dart';
import '../providers/notification_provider.dart';
import '../utilities/app_constants.dart';
import '../utilities/app_routes.dart';
import 'explore_dogs_screen.dart';
import 'favorites_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'requests_screen.dart';

/// Top-level responsive navigation shell adapting between Android mobile
/// (NavigationBar) and Chrome desktop/tablet (NavigationRail).
class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    required this.dogProvider,
    required this.adoptionProvider,
    required this.authProvider,
    this.notificationProvider,
    this.initialIndex = 0,
  });

  final DogProvider dogProvider;
  final AdoptionProvider adoptionProvider;
  final AuthProvider authProvider;
  final NotificationProvider? notificationProvider;
  final int initialIndex;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
  }

  void _selectTab(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        dogProvider: widget.dogProvider,
        adoptionProvider: widget.adoptionProvider,
        onSelectTab: _selectTab,
        authProvider: widget.authProvider,
      ),
      ExploreDogsScreen(
        dogProvider: widget.dogProvider,
        adoptionProvider: widget.adoptionProvider,
        authProvider: widget.authProvider,
      ),
      FavoritesScreen(
        dogProvider: widget.dogProvider,
        adoptionProvider: widget.adoptionProvider,
        authProvider: widget.authProvider,
      ),
      RequestsScreen(adoptionProvider: widget.adoptionProvider),
      ProfileScreen(authProvider: widget.authProvider),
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
                const Flexible(
                  child: Text(
                    AppConstants.appName,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            actions: [
              if (widget.notificationProvider != null)
                ListenableBuilder(
                  listenable: widget.notificationProvider!,
                  builder: (context, _) {
                    final unread = widget.notificationProvider!.unreadCount;
                    return IconButton(
                      tooltip: 'Notifications',
                      onPressed: () => Navigator.of(context)
                          .pushNamed(AppRoutes.notifications),
                      icon: Badge(
                        isLabelVisible: unread > 0,
                        label: Text('$unread'),
                        child: const Icon(Icons.notifications_outlined),
                      ),
                    );
                  },
                ),
              IconButton(
                tooltip: 'Settings',
                icon: const Icon(Icons.settings_outlined),
                onPressed: () =>
                    Navigator.of(context).pushNamed(AppRoutes.settings),
              ),
              IconButton(
                tooltip: 'Admin Dashboard',
                icon: const Icon(Icons.admin_panel_settings_outlined),
                onPressed: widget.authProvider.isAdmin
                    ? () => Navigator.of(context).pushNamed(AppRoutes.admin)
                    : () => ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Administrator access required.',
                            ),
                          ),
                        ),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: Row(
            children: [
              if (useRail)
                NavigationRail(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: _selectTab,
                  labelType: NavigationRailLabelType.all,
                  destinations: const [
                    NavigationRailDestination(
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(Icons.home),
                      label: Text('Home'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.explore_outlined),
                      selectedIcon: Icon(Icons.explore),
                      label: Text('Explore'),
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
                    NavigationRailDestination(
                      icon: Icon(Icons.person_outline),
                      selectedIcon: Icon(Icons.person),
                      label: Text('Profile'),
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
                  onDestinationSelected: _selectTab,
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(Icons.home),
                      label: 'Home',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.explore_outlined),
                      selectedIcon: Icon(Icons.explore),
                      label: 'Explore',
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
                    NavigationDestination(
                      icon: Icon(Icons.person_outline),
                      selectedIcon: Icon(Icons.person),
                      label: 'Profile',
                    ),
                  ],
                ),
        );
      },
    );
  }
}
