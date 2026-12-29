/// Centralizes Firebase initialization and collection names.
///
/// Kept decoupled so the app works offline-first and can be connected to
/// `firebase_core` / `cloud_firestore` / `firebase_auth` when configured.
class FirebaseConfig {
  static const String dogsCollection = 'dogs';
  static const String adoptionRequestsCollection = 'adoption_requests';
  static const String usersCollection = 'users';

  static Future<void> initialize() async {
    // Hook for Firebase.initializeApp() once firebase_core is added.
  }
}
