import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

/// Centralizes Firebase initialization, collection names, and Cloud Messaging.
///
/// Attempts to initialize `Firebase` at startup and falls back gracefully
/// when platform Firebase options (`google-services.json` / `firebase_options`)
/// are not yet configured so offline/test runs continue to work.
class FirebaseConfig {
  static const String dogsCollection = 'dogs';
  static const String adoptionRequestsCollection = 'adoption_requests';
  static const String usersCollection = 'users';
  static const String favoritesCollection = 'favorites';
  static const String notificationsCollection = 'notifications';

  static bool isInitialized = false;
  static String? fcmToken;

  /// Generates a unique Firestore-friendly document ID with a collection prefix.
  static String generateDocumentId(String prefix) {
    final micros = DateTime.now().microsecondsSinceEpoch;
    return '$prefix-$micros';
  }

  /// Verifies Cloud Firestore connectivity when Firebase is initialized.
  static Future<bool> checkFirestoreConnectivity() async {
    if (!isInitialized) return false;
    try {
      await FirebaseFirestore.instance
          .collection(dogsCollection)
          .limit(1)
          .get();
      return true;
    } catch (_) {
      return false;
    }
  }

  static String get currentPlatformLabel => kIsWeb ? 'web' : 'android';

  static Future<void> initialize({FirebaseOptions? webOptions}) async {
    if (isInitialized || Firebase.apps.isNotEmpty) {
      isInitialized = true;
      return;
    }
    try {
      if (kIsWeb) {
        if (webOptions == null) {
          isInitialized = false;
          return;
        }
        await Firebase.initializeApp(options: webOptions);
      } else {
        await Firebase.initializeApp();
      }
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
