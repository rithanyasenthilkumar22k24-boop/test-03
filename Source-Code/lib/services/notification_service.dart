import 'package:cloud_firestore/cloud_firestore.dart';

import '../firebase/firebase_config.dart';
import '../models/notification_model.dart';

/// CRUD service for the `notifications` Firestore collection with local fallback.
class NotificationService {
  final List<NotificationModel> _notifications = [];
  int _sequence = 0;

  String generateNotificationId() {
    _sequence += 1;
    return 'NTF-${DateTime.now().microsecondsSinceEpoch}-$_sequence';
  }

  Future<List<NotificationModel>> fetchForUser(String userId) async {
    if (FirebaseConfig.isInitialized) {
      final snapshot = await FirebaseFirestore.instance
          .collection(FirebaseConfig.notificationsCollection)
          .where('userId', isEqualTo: userId)
          .get();
      return snapshot.docs
          .map((doc) => NotificationModel.fromMap(doc.data(), doc.id))
          .toList();
    }
    return _notifications.where((n) => n.userId == userId).toList();
  }

  Future<NotificationModel> createNotification({
    required String userId,
    required String title,
    required String body,
    String type = 'general',
  }) async {
    final notification = NotificationModel(
      id: generateNotificationId(),
      userId: userId,
      title: title,
      body: body,
      type: type,
      createdAt: DateTime.now(),
    );
    if (FirebaseConfig.isInitialized) {
      await FirebaseFirestore.instance
          .collection(FirebaseConfig.notificationsCollection)
          .doc(notification.id)
          .set({
        ...notification.toMap(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
    _notifications.insert(0, notification);
    return notification;
  }

  Future<void> markAsRead(String notificationId) async {
    if (FirebaseConfig.isInitialized) {
      await FirebaseFirestore.instance
          .collection(FirebaseConfig.notificationsCollection)
          .doc(notificationId)
          .set({
        'isRead': true,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
    }
  }

  Future<void> deleteNotification(String notificationId) async {
    if (FirebaseConfig.isInitialized) {
      await FirebaseFirestore.instance
          .collection(FirebaseConfig.notificationsCollection)
          .doc(notificationId)
          .delete();
    }
    _notifications.removeWhere((n) => n.id == notificationId);
  }
}
