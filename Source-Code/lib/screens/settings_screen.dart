import 'package:material_ui/material_ui.dart';

import '../providers/notification_provider.dart';
import '../providers/theme_provider.dart';

/// Application settings screen for theme mode and notification preferences.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.themeProvider,
    this.notificationProvider,
  });

  final ThemeProvider themeProvider;
  final NotificationProvider? notificationProvider;

  @override
  Widget build(BuildContext context) {
    final listenables = <Listenable>[
      themeProvider,
      ?notificationProvider,
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListenableBuilder(
        listenable: Listenable.merge(listenables),
        builder: (context, _) {
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text(
                    'Appearance',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: SegmentedButton<ThemeMode>(
                        segments: const [
                          ButtonSegment(
                            value: ThemeMode.system,
                            label: Text('System'),
                            icon: Icon(Icons.brightness_auto),
                          ),
                          ButtonSegment(
                            value: ThemeMode.light,
                            label: Text('Light'),
                            icon: Icon(Icons.light_mode),
                          ),
                          ButtonSegment(
                            value: ThemeMode.dark,
                            label: Text('Dark'),
                            icon: Icon(Icons.dark_mode),
                          ),
                        ],
                        selected: {themeProvider.themeMode},
                        onSelectionChanged: (selection) {
                          themeProvider.setThemeMode(selection.first);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Column(
                      children: [
                        SwitchListTile(
                          title: const Text('Adoption Status Notifications'),
                          subtitle: const Text(
                            'Receive updates when request statuses change',
                          ),
                          value: themeProvider.notificationsEnabled,
                          onChanged: (enabled) {
                            themeProvider.setNotificationsEnabled(enabled);
                            notificationProvider?.setEnabled(enabled);
                          },
                        ),
                        if (notificationProvider != null) ...[
                          const Divider(height: 1),
                          ListTile(
                            leading: const Icon(Icons.notifications_active_outlined),
                            title: const Text('Notification Permission'),
                            subtitle: Text(
                              'Status: ${notificationProvider!.permissionLabel}',
                            ),
                            trailing: OutlinedButton(
                              onPressed: () async {
                                await notificationProvider!
                                    .requestNotificationPermission();
                              },
                              child: const Text('Allow'),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
