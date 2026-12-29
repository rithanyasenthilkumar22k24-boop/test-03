import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../firebase/firebase_config.dart';
import '../models/adoption_request_model.dart';
import '../models/dog_model.dart';
import '../providers/adoption_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/dog_provider.dart';
import 'admin_service.dart';

/// Secure administrative dashboard for catalog, request, and adoption management.
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({
    super.key,
    required this.dogProvider,
    required this.adoptionProvider,
    required this.authProvider,
  });

  final DogProvider dogProvider;
  final AdoptionProvider adoptionProvider;
  final AuthProvider authProvider;

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    widget.adoptionProvider.loadAllRequests();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.authProvider.isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Admin Dashboard')),
        body: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.lock_outline, size: 48),
              SizedBox(height: 12),
              Text('Administrator access required'),
            ],
          ),
        ),
      );
    }

    final adminService = AdminService(
      dogProvider: widget.dogProvider,
      adoptionProvider: widget.adoptionProvider,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Statistics', icon: Icon(Icons.analytics_outlined)),
            Tab(text: 'Dogs', icon: Icon(Icons.pets_outlined)),
            Tab(text: 'Requests', icon: Icon(Icons.assignment_outlined)),
          ],
        ),
      ),
      floatingActionButton: ListenableBuilder(
        listenable: _tabController,
        builder: (context, _) {
          if (_tabController.index != 1) return const SizedBox.shrink();
          return FloatingActionButton.extended(
            onPressed: () => _showDogEditor(context, adminService),
            icon: const Icon(Icons.add),
            label: const Text('Add Dog'),
          );
        },
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _StatisticsView(
            dogProvider: widget.dogProvider,
            adoptionProvider: widget.adoptionProvider,
          ),
          _DogManagementView(
            dogProvider: widget.dogProvider,
            adminService: adminService,
            onEdit: (dog) =>
                _showDogEditor(context, adminService, existing: dog),
          ),
          _RequestManagementView(
            adoptionProvider: widget.adoptionProvider,
            adminService: adminService,
          ),
        ],
      ),
    );
  }

  Future<void> _showDogEditor(
    BuildContext context,
    AdminService adminService, {
    DogModel? existing,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) =>
          _DogEditorDialog(adminService: adminService, existing: existing),
    );
  }
}

class _StatisticsView extends StatelessWidget {
  const _StatisticsView({
    required this.dogProvider,
    required this.adoptionProvider,
  });

  final DogProvider dogProvider;
  final AdoptionProvider adoptionProvider;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([dogProvider, adoptionProvider]),
      builder: (context, _) {
        final dogs = dogProvider.allDogs;
        final requests = adoptionProvider.allRequests;
        final pending =
            requests.where((r) => r.status == AdoptionStatus.pending).length;
        final approved =
            requests.where((r) => r.status == AdoptionStatus.approved).length;
        final rejected =
            requests.where((r) => r.status == AdoptionStatus.rejected).length;
        final available = dogs.where((d) => d.isAvailable).length;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _StatCard('Dogs', '${dogs.length}', Icons.pets),
                _StatCard('Available', '$available', Icons.favorite_outline),
                _StatCard('Adopted', '${dogs.length - available}', Icons.home),
                _StatCard('Requests', '${requests.length}', Icons.assignment),
                _StatCard('Pending', '$pending', Icons.hourglass_top),
                _StatCard('Approved', '$approved', Icons.check_circle),
                _StatCard('Rejected', '$rejected', Icons.cancel),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard(this.title, this.value, this.icon);

  final String title;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(icon, size: 28),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value, style: Theme.of(context).textTheme.headlineSmall),
                  Text(title),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DogManagementView extends StatelessWidget {
  const _DogManagementView({
    required this.dogProvider,
    required this.adminService,
    required this.onEdit,
  });

  final DogProvider dogProvider;
  final AdminService adminService;
  final ValueChanged<DogModel> onEdit;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: dogProvider,
      builder: (context, _) {
        final dogs = dogProvider.allDogs;
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          itemCount: dogs.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final dog = dogs[index];
            return Card(
              child: ListTile(
                leading: CircleAvatar(
                  child: dog.imageUrl.isEmpty
                      ? const Icon(Icons.pets)
                      : ClipOval(
                          child: Image.network(
                            dog.imageUrl,
                            width: 40,
                            height: 40,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const Icon(Icons.pets),
                          ),
                        ),
                ),
                title: Text(dog.name),
                subtitle: Text('${dog.breed} • ${dog.isAvailable ? "Available" : "Adopted"}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Switch(
                      value: dog.isAvailable,
                      onChanged: (available) => adminService.updateDog(
                        dog.copyWith(isAdopted: !available),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Edit',
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () => onEdit(dog),
                    ),
                    IconButton(
                      tooltip: 'Remove',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _confirmRemove(context, dog),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _confirmRemove(BuildContext context, DogModel dog) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remove dog'),
        content: Text('Remove ${dog.name} from the adoption catalog?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await adminService.removeDog(dog.id);
    }
  }
}

class _RequestManagementView extends StatelessWidget {
  const _RequestManagementView({
    required this.adoptionProvider,
    required this.adminService,
  });

  final AdoptionProvider adoptionProvider;
  final AdminService adminService;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: adoptionProvider,
      builder: (context, _) {
        final requests = adoptionProvider.allRequests;
        if (requests.isEmpty) {
          return const Center(child: Text('No adoption requests submitted yet.'));
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: requests.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final request = requests[index];
            return Card(
              child: ListTile(
                title: Text('${request.dogName} — ${request.applicantName}'),
                subtitle: Text(
                  '${request.id} • ${request.applicantEmail}\n'
                  'Status: ${request.status.name}',
                ),
                isThreeLine: true,
                trailing: request.status == AdoptionStatus.pending
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Approve',
                            icon: const Icon(Icons.check_circle_outline),
                            onPressed: () =>
                                adminService.approveRequest(request.id),
                          ),
                          IconButton(
                            tooltip: 'Reject',
                            icon: const Icon(Icons.cancel_outlined),
                            onPressed: () =>
                                adminService.rejectRequest(request.id),
                          ),
                        ],
                      )
                    : null,
              ),
            );
          },
        );
      },
    );
  }
}

class _DogEditorDialog extends StatefulWidget {
  const _DogEditorDialog({required this.adminService, this.existing});

  final AdminService adminService;
  final DogModel? existing;

  @override
  State<_DogEditorDialog> createState() => _DogEditorDialogState();
}

class _DogEditorDialogState extends State<_DogEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _breed;
  late final TextEditingController _age;
  late final TextEditingController _gender;
  late final TextEditingController _size;
  late final TextEditingController _location;
  late final TextEditingController _description;
  late final TextEditingController _imageUrl;
  late bool _isAdopted;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final dog = widget.existing;
    _name = TextEditingController(text: dog?.name ?? '');
    _breed = TextEditingController(text: dog?.breed ?? '');
    _age = TextEditingController(text: dog?.ageYears.toString() ?? '');
    _gender = TextEditingController(text: dog?.gender ?? 'Male');
    _size = TextEditingController(text: dog?.size ?? 'Medium');
    _location = TextEditingController(text: dog?.location ?? '');
    _description = TextEditingController(text: dog?.description ?? '');
    _imageUrl = TextEditingController(text: dog?.imageUrl ?? '');
    _isAdopted = dog?.isAdopted ?? false;
  }

  @override
  void dispose() {
    _name.dispose();
    _breed.dispose();
    _age.dispose();
    _gender.dispose();
    _size.dispose();
    _location.dispose();
    _description.dispose();
    _imageUrl.dispose();
    super.dispose();
  }

  Future<void> _pickAndUploadImage() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (file == null) return;
    if (!FirebaseConfig.isInitialized) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Firebase Storage is unavailable. Enter an image URL instead.',
            ),
          ),
        );
      }
      return;
    }

    try {
      final bytes = await file.readAsBytes();
      final id = widget.existing?.id ??
          'dog-${DateTime.now().millisecondsSinceEpoch}';
      final ref = FirebaseStorage.instance
          .ref()
          .child('dog_images')
          .child('$id-${DateTime.now().millisecondsSinceEpoch}.jpg');
      await ref.putData(
        bytes,
        SettableMetadata(contentType: 'image/jpeg'),
      );
      final url = await ref.getDownloadURL();
      if (mounted) {
        setState(() => _imageUrl.text = url);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to upload the dog image.')),
        );
      }
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final age = double.tryParse(_age.text.trim());
    if (age == null) return;

    setState(() => _isSaving = true);
    try {
      final existing = widget.existing;
      final dog = DogModel(
        id: existing?.id ??
            'dog-${DateTime.now().millisecondsSinceEpoch}',
        name: _name.text.trim(),
        breed: _breed.text.trim(),
        ageYears: age,
        gender: _gender.text.trim(),
        size: _size.text.trim(),
        location: _location.text.trim(),
        description: _description.text.trim(),
        imageUrl: _imageUrl.text.trim(),
        galleryImages: existing?.galleryImages ?? const [],
        vaccinationInfo: existing?.vaccinationInfo ??
            'Rabies, DHPP, and Bordetella vaccines up to date.',
        healthInfo: existing?.healthInfo ??
            'Microchipped, dewormed, and cleared by shelter vet.',
        isVaccinated: existing?.isVaccinated ?? true,
        isNeutered: existing?.isNeutered ?? true,
        isAdopted: _isAdopted,
      );

      if (existing == null) {
        await widget.adminService.addDog(dog);
      } else {
        await widget.adminService.updateDog(dog);
      }
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.existing == null ? 'Add Dog' : 'Edit Dog'),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _name,
                  decoration: const InputDecoration(labelText: 'Name'),
                  validator: (value) =>
                      value == null || value.trim().isEmpty ? 'Required' : null,
                ),
                TextFormField(
                  controller: _breed,
                  decoration: const InputDecoration(labelText: 'Breed'),
                  validator: (value) =>
                      value == null || value.trim().isEmpty ? 'Required' : null,
                ),
                TextFormField(
                  controller: _age,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Age in years'),
                  validator: (value) {
                    final age = double.tryParse(value?.trim() ?? '');
                    return age == null || age < 0 ? 'Enter a valid age' : null;
                  },
                ),
                TextFormField(
                  controller: _gender,
                  decoration: const InputDecoration(labelText: 'Gender'),
                ),
                TextFormField(
                  controller: _size,
                  decoration: const InputDecoration(labelText: 'Size'),
                ),
                TextFormField(
                  controller: _location,
                  decoration: const InputDecoration(labelText: 'Location'),
                ),
                TextFormField(
                  controller: _description,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Description'),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _pickAndUploadImage,
                  icon: const Icon(Icons.upload_outlined),
                  label: const Text('Upload dog image'),
                ),
                TextFormField(
                  controller: _imageUrl,
                  decoration: const InputDecoration(
                    labelText: 'Image URL',
                    hintText: 'Or paste an image URL',
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Adopted'),
                  value: _isAdopted,
                  onChanged: (value) => setState(() => _isAdopted = value),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _isSaving ? null : _save,
          child: Text(_isSaving ? 'Saving...' : 'Save'),
        ),
      ],
    );
  }
}
