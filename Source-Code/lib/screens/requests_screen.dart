import 'package:material_ui/material_ui.dart';

import '../models/adoption_request_model.dart';
import '../providers/adoption_provider.dart';
import '../widgets/empty_state_widget.dart';

/// Displays adoption request history with status filtering and detail view.
class RequestsScreen extends StatefulWidget {
  const RequestsScreen({super.key, required this.adoptionProvider});

  final AdoptionProvider adoptionProvider;

  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen> {
  AdoptionStatus? _selectedStatus;

  @override
  void initState() {
    super.initState();
    widget.adoptionProvider.loadRequests();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: widget.adoptionProvider,
      builder: (context, _) {
        final requests = widget.adoptionProvider.filteredRequests(
          status: _selectedStatus,
        );

        return Column(
          children: [
            SizedBox(
              height: 50,
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                scrollDirection: Axis.horizontal,
                children: [
                  FilterChip(
                    label: Text(
                      'All (${widget.adoptionProvider.requests.length})',
                    ),
                    selected: _selectedStatus == null,
                    onSelected: (_) => setState(() => _selectedStatus = null),
                  ),
                  const SizedBox(width: 8),
                  ...AdoptionStatus.values.map(
                    (status) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(_statusLabel(status)),
                        selected: _selectedStatus == status,
                        onSelected: (_) =>
                            setState(() => _selectedStatus = status),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: requests.isEmpty
                  ? const EmptyStateWidget(
                      icon: Icons.assignment_outlined,
                      title: 'No adoption requests',
                      subtitle:
                          'Submitted adoption applications will appear here.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: requests.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final req = requests[index];
                        final badge = _statusStyle(req.status, colorScheme);
                        return Card(
                          child: ListTile(
                            onTap: () => _showRequestDetails(context, req),
                            leading: CircleAvatar(
                              backgroundColor: badge.background,
                              child: Icon(badge.icon, color: badge.foreground),
                            ),
                            title: Text('${req.dogName} • ${req.id}'),
                            subtitle: Text(
                              'Applicant: ${req.applicantName} • ${req.livingEnvironment}',
                            ),
                            trailing: Chip(
                              label: Text(_statusLabel(req.status)),
                              backgroundColor: badge.background,
                              labelStyle: TextStyle(color: badge.foreground),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  String _statusLabel(AdoptionStatus status) {
    switch (status) {
      case AdoptionStatus.pending:
        return 'Pending';
      case AdoptionStatus.approved:
        return 'Approved';
      case AdoptionStatus.rejected:
        return 'Rejected';
    }
  }

  ({Color background, Color foreground, IconData icon}) _statusStyle(
    AdoptionStatus status,
    ColorScheme colorScheme,
  ) {
    switch (status) {
      case AdoptionStatus.pending:
        return (
          background: colorScheme.primaryContainer,
          foreground: colorScheme.onPrimaryContainer,
          icon: Icons.hourglass_top,
        );
      case AdoptionStatus.approved:
        return (
          background: colorScheme.secondaryContainer,
          foreground: colorScheme.onSecondaryContainer,
          icon: Icons.check_circle_outline,
        );
      case AdoptionStatus.rejected:
        return (
          background: colorScheme.errorContainer,
          foreground: colorScheme.onErrorContainer,
          icon: Icons.cancel_outlined,
        );
    }
  }

  void _showRequestDetails(BuildContext context, AdoptionRequestModel req) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('${req.dogName} Application'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Request ID: ${req.id}'),
            Text('Status: ${_statusLabel(req.status)}'),
            const SizedBox(height: 8),
            Text('Applicant: ${req.applicantName}'),
            Text('Email: ${req.applicantEmail}'),
            Text('Phone: ${req.applicantPhone}'),
            if (req.applicantAddress.isNotEmpty)
              Text('Address: ${req.applicantAddress}'),
            Text('Living Environment: ${req.livingEnvironment}'),
            if (req.previousPetExperience.isNotEmpty)
              Text('Experience: ${req.previousPetExperience}'),
            if (req.reasonForAdoption.isNotEmpty)
              Text('Reason: ${req.reasonForAdoption}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
