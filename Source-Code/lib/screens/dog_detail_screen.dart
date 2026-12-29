import 'package:material_ui/material_ui.dart';

import '../models/dog_model.dart';
import '../providers/adoption_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/dog_provider.dart';
import 'adoption_application_screen.dart';

/// Detailed dog profile page with multi-image carousel, vaccination and health
/// cards, location, description, Adopt Now, and Add to Favorites buttons.
class DogDetailScreen extends StatefulWidget {
  const DogDetailScreen({
    super.key,
    required this.dog,
    required this.dogProvider,
    required this.adoptionProvider,
    this.authProvider,
  });

  final DogModel dog;
  final DogProvider dogProvider;
  final AdoptionProvider adoptionProvider;
  final AuthProvider? authProvider;

  @override
  State<DogDetailScreen> createState() => _DogDetailScreenState();
}

class _DogDetailScreenState extends State<DogDetailScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _adoptNow(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AdoptionApplicationScreen(
          dogProvider: widget.dogProvider,
          adoptionProvider: widget.adoptionProvider,
          initialDog: widget.dog,
          currentUser: widget.authProvider?.currentUser,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dog = widget.dog;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final imageUrls = dog.images;
    final slideCount = imageUrls.length >= 2 ? imageUrls.length : 3;

    return Scaffold(
      appBar: AppBar(
        title: Text(dog.name),
        actions: [
          ListenableBuilder(
            listenable: widget.dogProvider,
            builder: (context, _) {
              final fav = widget.dogProvider.isFavorite(dog.id);
              return IconButton(
                tooltip: fav ? 'Remove from Favorites' : 'Add to Favorites',
                onPressed: () => widget.dogProvider.toggleFavorite(dog.id),
                icon: Icon(
                  fav ? Icons.favorite : Icons.favorite_border,
                  color: fav ? colorScheme.error : null,
                ),
              );
            },
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 230,
                  child: Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: PageView.builder(
                          controller: _pageController,
                          itemCount: slideCount,
                          onPageChanged: (index) =>
                              setState(() => _currentPage = index),
                          itemBuilder: (context, index) {
                            final url =
                                index < imageUrls.length ? imageUrls[index] : '';
                            return _GallerySlide(
                              imageUrl: url,
                              slideIndex: index,
                              dogName: dog.name,
                              colorScheme: colorScheme,
                            );
                          },
                        ),
                      ),
                      Positioned(
                        bottom: 12,
                        left: 0,
                        right: 0,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(
                            slideCount,
                            (index) => Container(
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              width: _currentPage == index ? 20 : 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: _currentPage == index
                                    ? colorScheme.primary
                                    : colorScheme.surface.withValues(alpha: 0.7),
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(dog.name, style: textTheme.headlineSmall),
                          const SizedBox(height: 4),
                          Text(
                            dog.breed,
                            style: textTheme.titleMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Chip(
                      label: Text(dog.isAvailable ? 'Available' : 'Adopted'),
                      backgroundColor: dog.isAvailable
                          ? colorScheme.secondaryContainer
                          : colorScheme.surfaceContainerHighest,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 18,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      dog.location,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _InfoTile(label: 'Age', value: '${dog.ageYears} yrs'),
                    const SizedBox(width: 10),
                    _InfoTile(label: 'Gender', value: dog.gender),
                    const SizedBox(width: 10),
                    _InfoTile(label: 'Size', value: dog.size),
                  ],
                ),
                const SizedBox(height: 16),
                Card(
                  child: ListTile(
                    leading: Icon(
                      Icons.vaccines_outlined,
                      color: colorScheme.secondary,
                    ),
                    title: Text(
                      dog.isVaccinated
                          ? 'Vaccination Information (Up to Date)'
                          : 'Vaccination Information (Pending)',
                    ),
                    subtitle: Text(dog.vaccinationInfo),
                  ),
                ),
                const SizedBox(height: 10),
                Card(
                  child: ListTile(
                    leading: Icon(
                      Icons.health_and_safety_outlined,
                      color: colorScheme.primary,
                    ),
                    title: Text(
                      dog.isNeutered
                          ? 'Health Information (Neutered / Spayed)'
                          : 'Health Information',
                    ),
                    subtitle: Text(dog.healthInfo),
                  ),
                ),
                const SizedBox(height: 20),
                Text('About ${dog.name}', style: textTheme.titleMedium),
                const SizedBox(height: 8),
                Text(
                  dog.description,
                  style: textTheme.bodyLarge?.copyWith(height: 1.5),
                ),
                const SizedBox(height: 24),
                ListenableBuilder(
                  listenable: Listenable.merge([
                    widget.dogProvider,
                    widget.adoptionProvider,
                  ]),
                  builder: (context, _) {
                    final fav = widget.dogProvider.isFavorite(dog.id);
                    final hasActiveRequest = widget.adoptionProvider
                        .hasActiveRequestForDog(dog.id);
                    return Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () =>
                                widget.dogProvider.toggleFavorite(dog.id),
                            icon: Icon(
                              fav ? Icons.favorite : Icons.favorite_border,
                              color: fav ? colorScheme.error : null,
                            ),
                            label: Text(
                              fav ? 'Favorited' : 'Add to Favorites',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: dog.isAvailable && !hasActiveRequest
                                ? () => _adoptNow(context)
                                : null,
                            icon: const Icon(Icons.volunteer_activism),
                            label: Text(
                              !dog.isAvailable
                                  ? 'Adopted'
                                  : hasActiveRequest
                                      ? 'Request Active'
                                      : 'Adopt Now',
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GallerySlide extends StatelessWidget {
  const _GallerySlide({
    required this.imageUrl,
    required this.slideIndex,
    required this.dogName,
    required this.colorScheme,
  });

  final String imageUrl;
  final int slideIndex;
  final String dogName;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    final labels = ['Profile Photo', 'Playtime', 'Health Check'];
    final icons = [Icons.pets, Icons.sports_baseball_outlined, Icons.favorite];

    final fallback = Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: slideIndex.isEven
              ? [colorScheme.primaryContainer, colorScheme.secondaryContainer]
              : [colorScheme.secondaryContainer, colorScheme.tertiaryContainer],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icons[slideIndex % icons.length],
            size: 72,
            color: colorScheme.onPrimaryContainer,
          ),
          const SizedBox(height: 8),
          Text(
            '$dogName • ${labels[slideIndex % labels.length]}',
            style: Theme.of(context).textTheme.labelLarge,
          ),
        ],
      ),
    );

    if (imageUrl.isEmpty) return fallback;

    return Image.network(
      imageUrl,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => fallback,
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: colorScheme.outlineVariant.withValues(alpha: 0.6),
          ),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: textTheme.labelSmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Text(value, style: textTheme.titleSmall),
          ],
        ),
      ),
    );
  }
}
