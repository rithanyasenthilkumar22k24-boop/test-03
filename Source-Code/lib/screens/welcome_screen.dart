import 'package:material_ui/material_ui.dart';

import '../authentication/login_screen.dart';
import '../providers/adoption_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/dog_provider.dart';
import '../utilities/app_constants.dart';
import 'main_shell.dart';

/// Responsive welcome screen introducing Furry Adopt on Android and Chrome.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({
    super.key,
    required this.dogProvider,
    required this.adoptionProvider,
    required this.authProvider,
  });

  final DogProvider dogProvider;
  final AdoptionProvider adoptionProvider;
  final AuthProvider authProvider;

  void _enterApp(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => MainShell(
          dogProvider: dogProvider,
          adoptionProvider: adoptionProvider,
          authProvider: authProvider,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 720;
                final heroCard = _HeroVisualCard(colorScheme: colorScheme);
                final copySection = _WelcomeCopy(
                  colorScheme: colorScheme,
                  textTheme: textTheme,
                  onExplore: () => _enterApp(context),
                  onSignIn: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => LoginScreen(authProvider: authProvider),
                      ),
                    );
                  },
                );

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: isWide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(child: heroCard),
                            const SizedBox(width: 40),
                            Expanded(child: copySection),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            heroCard,
                            const SizedBox(height: 28),
                            copySection,
                          ],
                        ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroVisualCard extends StatelessWidget {
  const _HeroVisualCard({required this.colorScheme});

  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colorScheme.primaryContainer,
            colorScheme.secondaryContainer,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: colorScheme.surface.withValues(alpha: 0.9),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.pets,
              size: 72,
              color: colorScheme.primary,
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: const [
              _FeaturePill(icon: Icons.verified_user, label: 'Health Checked'),
              _FeaturePill(icon: Icons.favorite, label: 'Save Favorites'),
              _FeaturePill(icon: Icons.flash_on, label: 'Quick Apply'),
            ],
          ),
        ],
      ),
    );
  }
}

class _FeaturePill extends StatelessWidget {
  const _FeaturePill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: colorScheme.surface.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: colorScheme.primary),
          const SizedBox(width: 6),
          Text(label, style: Theme.of(context).textTheme.labelMedium),
        ],
      ),
    );
  }
}

class _WelcomeCopy extends StatelessWidget {
  const _WelcomeCopy({
    required this.colorScheme,
    required this.textTheme,
    required this.onExplore,
    required this.onSignIn,
  });

  final ColorScheme colorScheme;
  final TextTheme textTheme;
  final VoidCallback onExplore;
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: colorScheme.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            AppConstants.appName.toUpperCase(),
            style: textTheme.labelMedium?.copyWith(
              color: colorScheme.primary,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Find Your New\nBest Friend Today',
          style: textTheme.headlineMedium,
        ),
        const SizedBox(height: 12),
        Text(
          'Browse vaccinated, loving dogs waiting for a forever home. '
          'Filter by size, save your favorites, and submit an adoption '
          'request in seconds.',
          style: textTheme.bodyLarge?.copyWith(
            color: colorScheme.onSurfaceVariant,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 28),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            FilledButton.icon(
              onPressed: onExplore,
              icon: const Icon(Icons.explore),
              label: const Text('Explore Dogs'),
            ),
            OutlinedButton.icon(
              onPressed: onSignIn,
              icon: const Icon(Icons.person_outline),
              label: const Text('Sign In'),
            ),
          ],
        ),
      ],
    );
  }
}
