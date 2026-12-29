import 'package:material_ui/material_ui.dart';

import '../models/dog_model.dart';
import '../providers/adoption_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/dog_provider.dart';
import '../widgets/dog_card.dart';
import '../widgets/empty_state_widget.dart';
import 'dog_detail_screen.dart';

/// Searchable and filterable catalog of dog listings supporting search by
/// name, breed, and location, plus age, gender, breed, and availability filters.
class ExploreDogsScreen extends StatefulWidget {
  const ExploreDogsScreen({
    super.key,
    required this.dogProvider,
    required this.adoptionProvider,
    this.authProvider,
  });

  final DogProvider dogProvider;
  final AdoptionProvider adoptionProvider;
  final AuthProvider? authProvider;

  @override
  State<ExploreDogsScreen> createState() => _ExploreDogsScreenState();
}

class _ExploreDogsScreenState extends State<ExploreDogsScreen> {
  late final TextEditingController _searchController;

  static const _ageOptions = ['All', 'Puppy (<1y)', 'Young (1-3y)', 'Adult (3y+)'];
  static const _genderOptions = ['All', 'Male', 'Female'];
  static const _availabilityOptions = ['All', 'Available', 'Adopted'];

  @override
  void initState() {
    super.initState();
    _searchController =
        TextEditingController(text: widget.dogProvider.searchQuery);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearAll() {
    _searchController.clear();
    widget.dogProvider.clearFilters();
  }

  @override
  Widget build(BuildContext context) {
    final dogProvider = widget.dogProvider;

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
                    controller: _searchController,
                    onChanged: dogProvider.setSearchQuery,
                    decoration: InputDecoration(
                      hintText: 'Search by name, breed, or location...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              tooltip: 'Clear search',
                              icon: const Icon(Icons.close),
                              onPressed: () {
                                _searchController.clear();
                                dogProvider.setSearchQuery('');
                              },
                            )
                          : null,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _FilterDropdown(
                          label: 'Age',
                          value: dogProvider.selectedAgeRange,
                          items: _ageOptions,
                          onChanged: dogProvider.setSelectedAgeRange,
                        ),
                        _FilterDropdown(
                          label: 'Gender',
                          value: dogProvider.selectedGender,
                          items: _genderOptions,
                          onChanged: dogProvider.setSelectedGender,
                        ),
                        _FilterDropdown(
                          label: 'Breed',
                          value: dogProvider.selectedBreed,
                          items: dogProvider.availableBreeds,
                          onChanged: dogProvider.setSelectedBreed,
                        ),
                        _FilterDropdown(
                          label: 'Availability',
                          value: dogProvider.selectedAvailability,
                          items: _availabilityOptions,
                          onChanged: dogProvider.setSelectedAvailability,
                        ),
                        if (dogProvider.hasActiveFilters)
                          TextButton.icon(
                            onPressed: _clearAll,
                            icon: const Icon(Icons.filter_alt_off, size: 18),
                            label: const Text('Clear Filters'),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Expanded(
                  child: dogProvider.isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : dogs.isEmpty
                          ? Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const EmptyStateWidget(
                                  icon: Icons.search_off,
                                  title: 'No matching dogs found',
                                  subtitle:
                                      'Try adjusting your search or filter criteria.',
                                ),
                                FilledButton.tonalIcon(
                                  onPressed: _clearAll,
                                  icon: const Icon(Icons.filter_alt_off),
                                  label: const Text('Clear Filters'),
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
                                            adoptionProvider:
                                                widget.adoptionProvider,
                                            authProvider: widget.authProvider,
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

class _FilterDropdown extends StatelessWidget {
  const _FilterDropdown({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String label;
  final String value;
  final List<String> items;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isFiltered = value != 'All';

    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: isFiltered
              ? colorScheme.primaryContainer
              : colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isFiltered
                ? colorScheme.primary
                : colorScheme.outlineVariant.withValues(alpha: 0.7),
          ),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: items.contains(value) ? value : 'All',
            isDense: true,
            borderRadius: BorderRadius.circular(12),
            items: items
                .map(
                  (item) => DropdownMenuItem<String>(
                    value: item,
                    child: Text(item == 'All' ? '$label: All' : item),
                  ),
                )
                .toList(),
            onChanged: (selected) {
              if (selected != null) onChanged(selected);
            },
          ),
        ),
      ),
    );
  }
}
