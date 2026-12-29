import 'package:material_ui/material_ui.dart';

import 'firebase/firebase_config.dart';
import 'providers/adoption_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/dog_provider.dart';
import 'screens/welcome_screen.dart';
import 'utilities/app_constants.dart';
import 'utilities/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseConfig.initialize();
  runApp(const FurryAdoptApp());
}

/// Root widget for the Furry Adopt application.
class FurryAdoptApp extends StatefulWidget {
  const FurryAdoptApp({super.key});

  @override
  State<FurryAdoptApp> createState() => _FurryAdoptAppState();
}

class _FurryAdoptAppState extends State<FurryAdoptApp> {
  final _dogProvider = DogProvider();
  final _adoptionProvider = AdoptionProvider();
  final _authProvider = AuthProvider();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      home: WelcomeScreen(
        dogProvider: _dogProvider,
        adoptionProvider: _adoptionProvider,
        authProvider: _authProvider,
      ),
    );
  }
}
