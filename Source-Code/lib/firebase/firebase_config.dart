import 'package:firebase_core/firebase_core.dart';

/// Centralizes Firebase initialization and collection names.
///
/// Attempts to initialize `Firebase` at startup and falls back gracefully
/// when platform Firebase options (`google-services.json` / `firebase_options`)
/// are not yet configured so offline/test runs continue to work.
class FirebaseConfig {
  static const String dogsCollection = 'dogs';
  static const String adoptionRequestsCollection = 'adoption_requests';
  static const String usersCollection = 'users';

  static bool isInitialized = false;

  static Future<void> initialize() async {
    if (isInitialized || Firebase.apps.isNotEmpty) {
      isInitialized = true;
      return;
    }
    try {
      await Firebase.initializeApp();
      isInitialized = true;
    } catch (_) {
      // Platform Firebase configuration not present; run with local fallback.
      isInitialized = false;
    }
  }
}
