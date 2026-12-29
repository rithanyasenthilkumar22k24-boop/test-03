import 'package:material_ui/material_ui.dart';

import '../models/adoption_request_model.dart';
import '../providers/adoption_provider.dart';
import '../providers/dog_provider.dart';
import 'admin_service.dart';

/// Administrative dashboard for reviewing dogs and adoption requests.
class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({
    super.key,
    required this.dogProvider,
    required this.adoptionProvider,
  });

  final DogProvider dogProvider;
  final AdoptionProvider adoptionProvider;

  @override
  Widget build(BuildContext context) {
    final adminService = AdminService(
      dogProvider: dogProvider,
      adoptionProvider: adoptionProvider,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Admin Dashboard')),
      body: ListenableBuilder(
        listenable: Listenable.merge([dogProvider, adoptionProvider]),
        builder: (context, _) {
          final requests = adoptionProvider.allRequests;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Catalog: ${dogProvider.allDogs.length} dogs',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              Text(
                'Pending & Reviewed Requests (${requests.length})',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              if (requests.isEmpty)
                const Text('No adoption requests submitted yet.')
              else
                ...requests.map(
                  (req) => Card(
                    child: ListTile(
                      title: Text('${req.dogName} — ${req.applicantName}'),
                      subtitle: Text('Status: ${req.status.name}'),
                      trailing: req.status == AdoptionStatus.pending
                          ? Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.check),
                                  onPressed: () =>
                                      adminService.approveRequest(req.id),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.close),
                                  onPressed: () =>
                                      adminService.rejectRequest(req.id),
                                ),
                              ],
                            )
                          : null,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
