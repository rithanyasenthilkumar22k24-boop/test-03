import 'package:cloud_firestore/cloud_firestore.dart';

import '../firebase/firebase_config.dart';

/// Persists and synchronizes per-user favorite dog IDs in Firebase Firestore
/// (`users/{userId}/favorites/{dogId}`) with a per-user local fallback.
class FavoritesService {
  final Map<String, Set<String>> _localFavoritesByUser = {};

  bool usesFirestore(String userId) =>
      FirebaseConfig.isInitialized && userId != 'guest';

  Set<String> getLocalFavorites(String userId) =>
      Set<String>.from(_localFavoritesByUser[userId] ?? const <String>{});

  Future<Set<String>> loadFavorites(String userId) async {
    if (usesFirestore(userId)) {
      final snapshot = await FirebaseFirestore.instance
          .collection(FirebaseConfig.usersCollection)
          .doc(userId)
          .collection(FirebaseConfig.favoritesCollection)
          .get();
      return snapshot.docs.map((doc) => doc.id).toSet();
    }
    return getLocalFavorites(userId);
  }

  Stream<Set<String>> watchFavorites(String userId) {
    if (usesFirestore(userId)) {
      return FirebaseFirestore.instance
          .collection(FirebaseConfig.usersCollection)
          .doc(userId)
          .collection(FirebaseConfig.favoritesCollection)
          .snapshots()
          .map((snapshot) => snapshot.docs.map((doc) => doc.id).toSet());
    }
    return Stream.value(getLocalFavorites(userId));
  }

  Future<void> addFavorite(String userId, String dogId) async {
    _localFavoritesByUser.putIfAbsent(userId, () => <String>{}).add(dogId);
    if (usesFirestore(userId)) {
      await FirebaseFirestore.instance
          .collection(FirebaseConfig.usersCollection)
          .doc(userId)
          .collection(FirebaseConfig.favoritesCollection)
          .doc(dogId)
          .set({
        'dogId': dogId,
        'addedAt': FieldValue.serverTimestamp(),
      });
    }
  }

  Future<void> removeFavorite(String userId, String dogId) async {
    _localFavoritesByUser[userId]?.remove(dogId);
    if (usesFirestore(userId)) {
      await FirebaseFirestore.instance
          .collection(FirebaseConfig.usersCollection)
          .doc(userId)
          .collection(FirebaseConfig.favoritesCollection)
          .doc(dogId)
          .delete();
    }
  }
}
