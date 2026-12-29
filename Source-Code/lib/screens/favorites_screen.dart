import 'package:material_ui/material_ui.dart';

import '../providers/adoption_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/dog_provider.dart';
import '../widgets/dog_card.dart';
import '../widgets/empty_state_widget.dart';
import 'dog_detail_screen.dart';

/// Displays dogs saved to the user's favorites list.
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({
    super.key,
    required this.dogProvider,
    required this.adoptionProvider,
    this.authProvider,
  });

  final DogProvider dogProvider;
  final AdoptionProvider adoptionProvider;
  final AuthProvider? authProvider;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: dogProvider,
      builder: (context, _) {
        final favorites = dogProvider.favoriteDogs;
        if (favorites.isEmpty) {
          return const EmptyStateWidget(
            icon: Icons.favorite_border,
            title: 'No favorites yet',
            subtitle: 'Tap the heart icon on any dog to save them here.',
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: favorites.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final dog = favorites[index];
            return DogCard(
              dog: dog,
              isFavorite: true,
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
            );
          },
        );
      },
    );
  }
}
