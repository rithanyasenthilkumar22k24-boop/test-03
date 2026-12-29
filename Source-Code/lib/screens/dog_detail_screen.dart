import 'package:material_ui/material_ui.dart';

import '../models/adoption_request_model.dart';
import '../models/dog_model.dart';
import '../providers/adoption_provider.dart';
import '../providers/dog_provider.dart';

/// Responsive dog profile screen with attributes, health badges, and CTA.
class DogDetailScreen extends StatelessWidget {
  const DogDetailScreen({
    super.key,
    required this.dog,
    required this.dogProvider,
    required this.adoptionProvider,
  });

  final DogModel dog;
  final DogProvider dogProvider;
  final AdoptionProvider adoptionProvider;

  void _submitQuickRequest(BuildContext context) {
    adoptionProvider.submitRequest(
      AdoptionRequestModel(
        id: 'req-${DateTime.now().millisecondsSinceEpoch}',
        dogId: dog.id,
        dogName: dog.name,
        applicantName: 'Guest Adopter',
        applicantEmail: 'adopter@example.com',
        applicantPhone: '555-0100',
        notes: 'Interested in adopting ${dog.name}.',
        createdAt: DateTime.now(),
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Adoption request submitted for ${dog.name}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(dog.name),
        actions: [
          ListenableBuilder(
            listenable: dogProvider,
            builder: (context, _) {
              final fav = dogProvider.isFavorite(dog.id);
              return IconButton(
                onPressed: () => dogProvider.toggleFavorite(dog.id),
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
          constraints: const BoxConstraints(maxWidth: 720),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        colorScheme.primaryContainer,
                        colorScheme.secondaryContainer,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Icon(
                    Icons.pets,
                    size: 84,
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 20),
                Text(dog.name, style: textTheme.headlineSmall),
                const SizedBox(height: 4),
                Text(
                  '${dog.breed} • ${dog.location}',
                  style: textTheme.bodyLarge?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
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
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (dog.isVaccinated)
                      const Chip(
                        avatar: Icon(Icons.verified, size: 18),
                        label: Text('Vaccinated'),
                      ),
                    if (dog.isNeutered)
                      const Chip(
                        avatar: Icon(Icons.health_and_safety, size: 18),
                        label: Text('Neutered'),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                Text('About ${dog.name}', style: textTheme.titleMedium),
                const SizedBox(height: 8),
                Text(
                  dog.description,
                  style: textTheme.bodyLarge?.copyWith(height: 1.5),
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => _submitQuickRequest(context),
                    icon: const Icon(Icons.volunteer_activism),
                    label: const Text('Request Adoption'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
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
