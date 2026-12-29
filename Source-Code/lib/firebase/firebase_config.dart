import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

/// Centralizes Firebase initialization, collection names, and Cloud Messaging.
///
/// Attempts to initialize `Firebase` at startup and falls back gracefully
/// when platform Firebase options (`google-services.json` / `firebase_options`)
/// are not yet configured so offline/test runs continue to work.
class FirebaseConfig {
  static const String dogsCollection = 'dogs';
  static const String adoptionRequestsCollection = 'adoption_requests';
  static const String usersCollection = 'users';

  static bool isInitialized = false;
  static String? fcmToken;

  static Future<void> initialize() async {
    if (isInitialized || Firebase.apps.isNotEmpty) {
      isInitialized = true;
      return;
    }
    try {
      await Firebase.initializeApp();
      isInitialized = true;
      await _initializeMessaging();
    } catch (_) {
      // Platform Firebase configuration not present; run with local fallback.
      isInitialized = false;
    }
  }

  static Future<void> _initializeMessaging() async {
    try {
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission();
      await messaging.register();
    } catch (_) {
      // Messaging unavailable on unsupported platforms or missing VAPID key.
    }
  }
}
