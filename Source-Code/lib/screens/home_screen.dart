import 'package:material_ui/material_ui.dart';

import '../models/dog_model.dart';
import '../providers/adoption_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/dog_provider.dart';
import '../utilities/app_routes.dart';
import '../widgets/dog_card.dart';
import 'dog_detail_screen.dart';

/// Home overview dashboard with featured dogs and quick navigation actions.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.dogProvider,
    required this.adoptionProvider,
    required this.onSelectTab,
    this.authProvider,
  });

  final DogProvider dogProvider;
  final AdoptionProvider adoptionProvider;
  final ValueChanged<int> onSelectTab;
  final AuthProvider? authProvider;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: Listenable.merge([dogProvider, adoptionProvider]),
      builder: (context, _) {
        final featured = dogProvider.allDogs.take(2).toList();
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    colorScheme.primaryContainer,
                    colorScheme.secondaryContainer.withValues(alpha: 0.8),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Find Your Loyal Companion',
                    style: textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${dogProvider.allDogs.length} dogs available • '
                    '${dogProvider.favoriteIds.length} favorites • '
                    '${adoptionProvider.requests.length} requests',
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    onPressed: () => onSelectTab(1),
                    icon: const Icon(Icons.explore),
                    label: const Text('Explore Dogs'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text('Quick Navigation', style: textTheme.titleMedium),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                ActionChip(
                  avatar: const Icon(Icons.explore, size: 18),
                  label: const Text('Explore Dogs'),
                  onPressed: () => onSelectTab(1),
                ),
                ActionChip(
                  avatar: const Icon(Icons.favorite_outline, size: 18),
                  label: const Text('Favorites'),
                  onPressed: () => onSelectTab(2),
                ),
                ActionChip(
                  avatar: const Icon(Icons.assignment_outlined, size: 18),
                  label: const Text('Adoption Requests'),
                  onPressed: () => onSelectTab(3),
                ),
                ActionChip(
                  avatar: const Icon(Icons.person_outline, size: 18),
                  label: const Text('Profile'),
                  onPressed: () => onSelectTab(4),
                ),
                ActionChip(
                  avatar: const Icon(Icons.settings_outlined, size: 18),
                  label: const Text('Settings'),
                  onPressed: () =>
                      Navigator.of(context).pushNamed(AppRoutes.settings),
                ),
                ActionChip(
                  avatar: const Icon(Icons.admin_panel_settings_outlined, size: 18),
                  label: const Text('Admin Dashboard'),
                  onPressed: () =>
                      Navigator.of(context).pushNamed(AppRoutes.admin),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Featured Dogs', style: textTheme.titleMedium),
                TextButton(
                  onPressed: () => onSelectTab(1),
                  child: const Text('See All'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...featured.map(
              (DogModel dog) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: DogCard(
                  dog: dog,
                  isFavorite: dogProvider.isFavorite(dog.id),
                  onFavoriteToggle: () => dogProvider.toggleFavorite(dog.id),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => DogDetailScreen(
                          dog: dog,
                          dogProvider: dogProvider,
                          adoptionProvider: adoptionProvider,
                          authProvider: authProvider,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
