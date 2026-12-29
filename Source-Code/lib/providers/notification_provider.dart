import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../firebase/firebase_config.dart';
import '../models/adoption_request_model.dart';
import '../models/notification_model.dart';
import '../services/notification_service.dart';

/// State holder for adoption request notifications, FCM permission status,
/// and real-time foreground message handling on Android and Web.
class NotificationProvider extends ChangeNotifier {
  NotificationProvider({NotificationService? notificationService})
      : _notificationService = notificationService ?? NotificationService();

  final NotificationService _notificationService;
  List<NotificationModel> _notifications = [];
  String _activeUserId = 'guest';
  bool _notificationsEnabled = true;
  AuthorizationStatus _permissionStatus = AuthorizationStatus.notDetermined;
  StreamSubscription<RemoteMessage>? _fcmSubscription;

  List<NotificationModel> get notifications =>
      List.unmodifiable(_notifications);

  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  bool get notificationsEnabled => _notificationsEnabled;

  AuthorizationStatus get permissionStatus => _permissionStatus;

  String get permissionLabel {
    switch (_permissionStatus) {
      case AuthorizationStatus.authorized:
        return kIsWeb ? 'Browser Allowed' : 'Android Allowed';
      case AuthorizationStatus.provisional:
        return 'Provisional';
      case AuthorizationStatus.denied:
        return 'Denied';
      case AuthorizationStatus.deniedPermanently:
        return 'Denied Permanently';
      case AuthorizationStatus.notDetermined:
        return 'Not Requested';
    }
  }

  void setEnabled(bool enabled) {
    _notificationsEnabled = enabled;
    notifyListeners();
  }

  Future<void> syncForUser(String? userId) async {
    _activeUserId =
        (userId != null && userId.isNotEmpty) ? userId : 'guest';
    _notifications = await _notificationService.fetchForUser(_activeUserId);
    notifyListeners();
  }

  Future<AuthorizationStatus> requestNotificationPermission() async {
    if (FirebaseConfig.isInitialized) {
      try {
        final settings = await FirebaseMessaging.instance.requestPermission(
          alert: true,
          badge: true,
          sound: true,
        );
        _permissionStatus = settings.authorizationStatus;
        await FirebaseMessaging.instance.register();
        _listenForegroundMessages();
      } catch (_) {
        _permissionStatus = AuthorizationStatus.denied;
      }
    } else {
      // Offline / local fallback simulates granted permission for testing.
      _permissionStatus = AuthorizationStatus.authorized;
    }
    notifyListeners();
    return _permissionStatus;
  }

  void _listenForegroundMessages() {
    _fcmSubscription?.cancel();
    _fcmSubscription = FirebaseMessaging.onMessage.listen((message) async {
      if (!_notificationsEnabled) return;
      final title = message.notification?.title ?? 'Furry Adopt Update';
      final body =
          message.notification?.body ?? 'You have a new adoption update.';
      final created = await _notificationService.createNotification(
        userId: _activeUserId,
        title: title,
        body: body,
        type: 'fcm',
      );
      _notifications = [created, ..._notifications];
      notifyListeners();
    });
  }

  Future<void> notifyRequestSubmitted(AdoptionRequestModel request) async {
    if (!_notificationsEnabled) return;
    final created = await _notificationService.createNotification(
      userId: request.userId,
      title: 'Application Submitted',
      body:
          'Your adoption request (${request.id}) for ${request.dogName} is pending review.',
      type: 'adoption_submitted',
    );
    if (request.userId == _activeUserId) {
      _notifications = [created, ..._notifications];
      notifyListeners();
    }
  }

  Future<void> notifyStatusChanged(AdoptionRequestModel request) async {
    if (!_notificationsEnabled) return;
    final statusWord =
        request.status == AdoptionStatus.approved ? 'Approved' : 'Rejected';
    final created = await _notificationService.createNotification(
      userId: request.userId,
      title: 'Adoption Request $statusWord',
      body:
          'Your request (${request.id}) for ${request.dogName} has been ${statusWord.toLowerCase()}.',
      type: 'adoption_status',
    );
    if (request.userId == _activeUserId) {
      _notifications = [created, ..._notifications];
      notifyListeners();
    }
  }

  Future<void> markAsRead(String notificationId) async {
    await _notificationService.markAsRead(notificationId);
    _notifications = _notifications
        .map((n) => n.id == notificationId ? n.copyWith(isRead: true) : n)
        .toList();
    notifyListeners();
  }

  Future<void> markAllAsRead() async {
    for (final item in _notifications.where((n) => !n.isRead)) {
      await _notificationService.markAsRead(item.id);
    }
    _notifications =
        _notifications.map((n) => n.copyWith(isRead: true)).toList();
    notifyListeners();
  }

  Future<void> deleteNotification(String notificationId) async {
    await _notificationService.deleteNotification(notificationId);
    _notifications =
        _notifications.where((n) => n.id != notificationId).toList();
    notifyListeners();
  }

  @override
  void dispose() {
    _fcmSubscription?.cancel();
    super.dispose();
  }
}
