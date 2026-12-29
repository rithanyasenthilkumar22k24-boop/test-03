import 'package:material_ui/material_ui.dart';

import '../providers/auth_provider.dart';
import '../utilities/app_routes.dart';
import 'edit_profile_screen.dart';

/// User profile screen with photo, name, email, phone, address, and edit action.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.authProvider});

  final AuthProvider authProvider;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: authProvider,
      builder: (context, _) {
        final user = authProvider.currentUser;
        final photoUrl = user?.photoUrl ?? '';
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 32,
                          backgroundColor: colorScheme.primaryContainer,
                          backgroundImage: photoUrl.isNotEmpty
                              ? NetworkImage(photoUrl)
                              : null,
                          onBackgroundImageError:
                              photoUrl.isNotEmpty ? (_, _) {} : null,
                          child: photoUrl.isEmpty
                              ? Icon(
                                  Icons.person,
                                  size: 32,
                                  color: colorScheme.onPrimaryContainer,
                                )
                              : null,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user?.name ?? 'Guest Adopter',
                                style: textTheme.titleLarge,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                user?.email ?? 'Sign in to sync your profile',
                                style: textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                              if (user != null && user.phone.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Text(
                                  user.phone,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                              if (user != null && user.address.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Text(
                                  user.address,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (user == null) ...[
                  FilledButton.icon(
                    onPressed: () =>
                        Navigator.of(context).pushNamed(AppRoutes.login),
                    icon: const Icon(Icons.login),
                    label: const Text('Sign In'),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: () =>
                        Navigator.of(context).pushNamed(AppRoutes.register),
                    icon: const Icon(Icons.person_add_outlined),
                    label: const Text('Create Account'),
                  ),
                ] else ...[
                  FilledButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => EditProfileScreen(
                            authProvider: authProvider,
                            user: user,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Edit Profile'),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: () async {
                      await authProvider.signOut();
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Signed out')),
                      );
                    },
                    icon: const Icon(Icons.logout),
                    label: const Text('Sign Out'),
                  ),
                ],
                const SizedBox(height: 20),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.settings_outlined),
                        title: const Text('Settings'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () =>
                            Navigator.of(context).pushNamed(AppRoutes.settings),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.admin_panel_settings_outlined),
                        title: const Text('Admin Dashboard'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () =>
                            Navigator.of(context).pushNamed(AppRoutes.admin),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.waving_hand_outlined),
                        title: const Text('Welcome Screen'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () =>
                            Navigator.of(context).pushNamedAndRemoveUntil(
                          AppRoutes.welcome,
                          (route) => false,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
