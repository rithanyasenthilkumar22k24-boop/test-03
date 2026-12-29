import 'package:material_ui/material_ui.dart';

import '../providers/adoption_provider.dart';
import '../widgets/empty_state_widget.dart';

/// Displays the user's submitted adoption requests and their status.
class RequestsScreen extends StatelessWidget {
  const RequestsScreen({super.key, required this.adoptionProvider});

  final AdoptionProvider adoptionProvider;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: adoptionProvider,
      builder: (context, _) {
        final requests = adoptionProvider.requests;
        if (requests.isEmpty) {
          return const EmptyStateWidget(
            icon: Icons.assignment_outlined,
            title: 'No adoption requests',
            subtitle: 'Submitted adoption applications will appear here.',
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: requests.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final req = requests[index];
            return Card(
              child: ListTile(
                leading: const Icon(Icons.pets),
                title: Text(req.dogName),
                subtitle: Text(
                  'Applicant: ${req.applicantName} • ${req.livingEnvironment}',
                ),
                trailing: Chip(label: Text(req.status.name)),
              ),
            );
          },
        );
      },
    );
  }
}
