import 'package:material_ui/material_ui.dart';

import '../providers/notification_provider.dart';
import '../widgets/empty_state_widget.dart';

/// Displays adoption request notifications and status updates for the user.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key, required this.notificationProvider});

  final NotificationProvider notificationProvider;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          ListenableBuilder(
            listenable: notificationProvider,
            builder: (context, _) {
              if (notificationProvider.unreadCount == 0) {
                return const SizedBox.shrink();
              }
              return TextButton(
                onPressed: notificationProvider.markAllAsRead,
                child: const Text('Mark all read'),
              );
            },
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: notificationProvider,
        builder: (context, _) {
          final items = notificationProvider.notifications;
          if (items.isEmpty) {
            return const EmptyStateWidget(
              icon: Icons.notifications_none,
              title: 'No notifications yet',
              subtitle:
                  'Updates on your adoption requests will appear here.',
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final item = items[index];
              return Card(
                color: item.isRead
                    ? null
                    : colorScheme.primaryContainer.withValues(alpha: 0.35),
                child: ListTile(
                  onTap: () => notificationProvider.markAsRead(item.id),
                  leading: Icon(
                    item.isRead
                        ? Icons.notifications_outlined
                        : Icons.notifications_active,
                    color: item.isRead
                        ? colorScheme.onSurfaceVariant
                        : colorScheme.primary,
                  ),
                  title: Text(
                    item.title,
                    style: TextStyle(
                      fontWeight:
                          item.isRead ? FontWeight.w500 : FontWeight.w700,
                    ),
                  ),
                  subtitle: Text(item.body),
                  trailing: IconButton(
                    tooltip: 'Delete notification',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () =>
                        notificationProvider.deleteNotification(item.id),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
