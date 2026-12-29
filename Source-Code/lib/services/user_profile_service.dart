import 'package:cloud_firestore/cloud_firestore.dart';

import '../firebase/firebase_config.dart';
import '../models/user_model.dart';

/// Persists and retrieves user profile data in Firebase Firestore with a
/// local in-memory fallback when Firebase is not configured.
class UserProfileService {
  final Map<String, UserModel> _localProfiles = {};

  Future<UserModel> fetchProfile(UserModel fallbackUser) async {
    if (FirebaseConfig.isInitialized) {
      final doc = await FirebaseFirestore.instance
          .collection(FirebaseConfig.usersCollection)
          .doc(fallbackUser.id)
          .get();
      if (doc.exists && doc.data() != null) {
        return UserModel.fromMap(doc.data()!, doc.id);
      }
    }
    return _localProfiles[fallbackUser.id] ?? fallbackUser;
  }

  Future<UserModel> saveProfile(UserModel user) async {
    if (FirebaseConfig.isInitialized) {
      await FirebaseFirestore.instance
          .collection(FirebaseConfig.usersCollection)
          .doc(user.id)
          .set(
        {
          ...user.toMap(),
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    }
    _localProfiles[user.id] = user;
    return user;
  }
}
