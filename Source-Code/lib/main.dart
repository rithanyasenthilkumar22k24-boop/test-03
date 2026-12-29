import 'package:material_ui/material_ui.dart';

import 'admin/admin_dashboard_screen.dart';
import 'authentication/login_screen.dart';
import 'authentication/register_screen.dart';
import 'firebase/firebase_config.dart';
import 'providers/adoption_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/dog_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/main_shell.dart';
import 'screens/notifications_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/welcome_screen.dart';
import 'utilities/app_constants.dart';
import 'utilities/app_routes.dart';
import 'utilities/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseConfig.initialize();
  runApp(const FurryAdoptApp());
}

/// Root widget for the Furry Adopt application with centralized named routes.
class FurryAdoptApp extends StatefulWidget {
  const FurryAdoptApp({super.key});

  @override
  State<FurryAdoptApp> createState() => _FurryAdoptAppState();
}

class _FurryAdoptAppState extends State<FurryAdoptApp> {
  final _dogProvider = DogProvider();
  final _adoptionProvider = AdoptionProvider();
  final _authProvider = AuthProvider();
  final _themeProvider = ThemeProvider();
  final _notificationProvider = NotificationProvider();

  @override
  void initState() {
    super.initState();
    _adoptionProvider.attachNotificationProvider(_notificationProvider);
    _authProvider.addListener(_onAuthChanged);
    _authProvider.restoreSession().then((_) => _onAuthChanged());
    _dogProvider.loadDogs();
    _adoptionProvider.loadRequests();
    _notificationProvider.syncForUser(_authProvider.currentUser?.id);
  }

  void _onAuthChanged() {
    final userId = _authProvider.currentUser?.id;
    _dogProvider.syncForUser(userId);
    _adoptionProvider.setActiveUser(userId);
    _adoptionProvider.loadRequests();
    _notificationProvider.syncForUser(userId);
  }

  @override
  void dispose() {
    _authProvider.removeListener(_onAuthChanged);
    _dogProvider.dispose();
    _notificationProvider.dispose();
    super.dispose();
  }

  MainShell _buildShell(int initialIndex) => MainShell(
        dogProvider: _dogProvider,
        adoptionProvider: _adoptionProvider,
        authProvider: _authProvider,
        notificationProvider: _notificationProvider,
        initialIndex: initialIndex,
      );

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _themeProvider,
      builder: (context, _) {
        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: _themeProvider.themeMode,
          initialRoute: AppRoutes.welcome,
          routes: {
            AppRoutes.welcome: (_) => const WelcomeScreen(),
            AppRoutes.login: (_) => LoginScreen(authProvider: _authProvider),
            AppRoutes.register: (_) =>
                RegisterScreen(authProvider: _authProvider),
            AppRoutes.home: (_) => _buildShell(0),
            AppRoutes.explore: (_) => _buildShell(1),
            AppRoutes.favorites: (_) => _buildShell(2),
            AppRoutes.requests: (_) => _buildShell(3),
            AppRoutes.profile: (_) => _buildShell(4),
            AppRoutes.settings: (_) => SettingsScreen(
                  themeProvider: _themeProvider,
                  notificationProvider: _notificationProvider,
                ),
            AppRoutes.notifications: (_) => NotificationsScreen(
                  notificationProvider: _notificationProvider,
                ),
            AppRoutes.admin: (_) => AdminDashboardScreen(
                  dogProvider: _dogProvider,
                  adoptionProvider: _adoptionProvider,
                  authProvider: _authProvider,
                ),
          },
        );
      },
    );
  }
}
