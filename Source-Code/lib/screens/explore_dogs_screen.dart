import 'package:material_ui/material_ui.dart';

import '../models/dog_model.dart';
import '../providers/adoption_provider.dart';
import '../providers/dog_provider.dart';
import '../utilities/app_constants.dart';
import '../widgets/dog_card.dart';
import '../widgets/empty_state_widget.dart';
import 'dog_detail_screen.dart';

/// Searchable and filterable catalog of Firestore dog listings with loading
/// indicators and empty states.
class ExploreDogsScreen extends StatelessWidget {
  const ExploreDogsScreen({
    super.key,
    required this.dogProvider,
    required this.adoptionProvider,
  });

  final DogProvider dogProvider;
  final AdoptionProvider adoptionProvider;

  @override
  Widget build(BuildContext context) {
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

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: TextField(
                    onChanged: dogProvider.setSearchQuery,
                    decoration: const InputDecoration(
                      hintText: 'Search by dog name, breed, or location...',
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                ),
                SizedBox(
                  height: 46,
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    children: [
                      ...AppConstants.dogSizes.map(
                        (size) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(size),
                            selected: dogProvider.selectedSize == size,
                            onSelected: (_) =>
                                dogProvider.setSelectedSize(size),
                          ),
                        ),
                      ),
                      FilterChip(
                        label: const Text('Available Only'),
                        selected: dogProvider.onlyAvailable,
                        onSelected: dogProvider.setOnlyAvailable,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: dogProvider.isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : dogs.isEmpty
                          ? Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const EmptyStateWidget(
                                  icon: Icons.pets,
                                  title: 'No dogs found',
                                  subtitle:
                                      'Try adjusting your search or filters.',
                                ),
                                TextButton(
                                  onPressed: dogProvider.clearFilters,
                                  child: const Text('Clear Filters'),
                                ),
                              ],
                            )
                          : RefreshIndicator(
                              onRefresh: dogProvider.loadDogs,
                              child: GridView.builder(
                                padding: const EdgeInsets.all(16),
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: crossAxisCount,
                                  mainAxisSpacing: 14,
                                  crossAxisSpacing: 14,
                                  mainAxisExtent: 236,
                                ),
                                itemCount: dogs.length,
                                itemBuilder: (context, index) {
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
