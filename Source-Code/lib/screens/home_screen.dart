import 'package:material_ui/material_ui.dart';

import '../models/dog_model.dart';
import '../providers/adoption_provider.dart';
import '../providers/dog_provider.dart';
import '../utilities/app_constants.dart';
import '../widgets/dog_card.dart';
import '../widgets/empty_state_widget.dart';
import 'dog_detail_screen.dart';

/// Responsive browse screen with hero banner, search, size filters, and grid.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.dogProvider,
    required this.adoptionProvider,
  });

  final DogProvider dogProvider;
  final AdoptionProvider adoptionProvider;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: dogProvider,
      builder: (context, _) {
        final dogs = dogProvider.filteredDogs;
        return LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final crossAxisCount = width >= 1050
                ? 3
                : width >= 640
                    ? 2
                    : 1;

            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            colorScheme.primaryContainer,
                            colorScheme.secondaryContainer.withValues(
                              alpha: 0.75,
                            ),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Find Your Loyal Companion',
                                  style: textTheme.titleLarge,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${dogs.length} loving dogs ready for adoption',
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          CircleAvatar(
                            radius: 24,
                            backgroundColor: colorScheme.surface,
                            child: Icon(
                              Icons.pets,
                              color: colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                    child: TextField(
                      onChanged: dogProvider.setSearchQuery,
                      decoration: const InputDecoration(
                        hintText: 'Search by dog name or breed...',
                        prefixIcon: Icon(Icons.search),
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 46,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      scrollDirection: Axis.horizontal,
                      itemCount: AppConstants.dogSizes.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final size = AppConstants.dogSizes[index];
                        return FilterChip(
                          label: Text(size),
                          selected: dogProvider.selectedSize == size,
                          onSelected: (_) => dogProvider.setSelectedSize(size),
                        );
                      },
                    ),
                  ),
                ),
                if (dogs.isEmpty)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: EmptyStateWidget(
                      icon: Icons.pets,
                      title: 'No dogs found',
                      subtitle: 'Try adjusting your search or size filter.',
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.all(16),
                    sliver: SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        mainAxisSpacing: 14,
                        crossAxisSpacing: 14,
                        mainAxisExtent: 236,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final DogModel dog = dogs[index];
                          return DogCard(
                            dog: dog,
                            isFavorite: dogProvider.isFavorite(dog.id),
                            onFavoriteToggle: () =>
                                dogProvider.toggleFavorite(dog.id),
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => DogDetailScreen(
                                    dog: dog,
                                    dogProvider: dogProvider,
                                    adoptionProvider: adoptionProvider,
                                  ),
                                ),
                              );
                            },
                          );
                        },
                        childCount: dogs.length,
                      ),
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}
