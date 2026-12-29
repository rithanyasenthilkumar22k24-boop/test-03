import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:furry_adopt/main.dart';
import 'package:furry_adopt/models/adoption_request_model.dart';
import 'package:furry_adopt/providers/adoption_provider.dart';
import 'package:furry_adopt/providers/notification_provider.dart';

void main() {
  test('Notifications are created for adoption request submission and status updates',
      () async {
    final notificationProvider = NotificationProvider();
    final adoptionProvider =
        AdoptionProvider(notificationProvider: notificationProvider);

    await notificationProvider.syncForUser('user-1');
    adoptionProvider.setActiveUser('user-1');

    final status = await notificationProvider.requestNotificationPermission();
    expect(status, AuthorizationStatus.authorized);

    final request = AdoptionRequestModel(
      id: adoptionProvider.generateRequestId(),
      dogId: 'dog-1',
      dogName: 'Buddy',
      applicantName: 'Jordan Lee',
      applicantEmail: 'jordan@example.com',
      applicantPhone: '+1 555 222 1111',
      userId: 'user-1',
      createdAt: DateTime.now(),
    );

    await adoptionProvider.submitRequest(request);
    expect(notificationProvider.notifications.length, 1);
    expect(notificationProvider.unreadCount, 1);
    expect(notificationProvider.notifications.first.title, 'Application Submitted');

    await adoptionProvider.updateStatus(request.id, AdoptionStatus.approved);
    expect(notificationProvider.notifications.length, 2);
    expect(notificationProvider.unreadCount, 2);
    expect(
      notificationProvider.notifications.first.title,
      'Adoption Request Approved',
    );

    await notificationProvider.markAllAsRead();
    expect(notificationProvider.unreadCount, 0);
  });

  testWidgets('Notifications screen and Settings permission button work',
      (tester) async {
    await tester.pumpWidget(const FurryAdoptApp());

    await tester.tap(find.text('Explore Dogs'));
    await tester.pumpAndSettle();

    // Open Notifications screen from AppBar
    await tester.tap(find.byTooltip('Notifications'));
    await tester.pumpAndSettle();
    expect(find.text('No notifications yet'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Open Settings and request notification permission
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Notification Permission'), findsOneWidget);
    await tester.tap(find.text('Allow'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Allowed'), findsOneWidget);
  });
}
