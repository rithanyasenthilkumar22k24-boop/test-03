import 'package:material_ui/material_ui.dart';

import '../models/adoption_request_model.dart';
import '../models/dog_model.dart';
import '../models/user_model.dart';
import '../providers/adoption_provider.dart';
import '../providers/dog_provider.dart';
import '../services/adoption_service.dart';
import '../utilities/validators.dart';

/// Complete adoption application form with full validation and Firestore save.
class AdoptionApplicationScreen extends StatefulWidget {
  const AdoptionApplicationScreen({
    super.key,
    required this.dogProvider,
    required this.adoptionProvider,
    this.initialDog,
    this.currentUser,
  });

  final DogProvider dogProvider;
  final AdoptionProvider adoptionProvider;
  final DogModel? initialDog;
  final UserModel? currentUser;

  @override
  State<AdoptionApplicationScreen> createState() =>
      _AdoptionApplicationScreenState();
}

class _AdoptionApplicationScreenState extends State<AdoptionApplicationScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;
  final _experienceController = TextEditingController();
  final _reasonController = TextEditingController();

  static const _livingEnvironments = [
    'House with Yard',
    'Apartment',
    'Townhouse',
    'Farm / Rural',
  ];

  String? _selectedDogId;
  String? _livingEnvironment;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final user = widget.currentUser;
    _nameController = TextEditingController(text: user?.name ?? '');
    _emailController = TextEditingController(text: user?.email ?? '');
    _phoneController = TextEditingController(text: user?.phone ?? '');
    _addressController = TextEditingController(text: user?.address ?? '');
    _selectedDogId = widget.initialDog?.id ??
        widget.dogProvider.allDogs
            .where((d) => d.isAvailable)
            .map((d) => d.id)
            .firstOrNull;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _experienceController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _errorMessage = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final availableDogs =
        widget.dogProvider.allDogs.where((d) => d.isAvailable).toList();
    final selectedDog = availableDogs.firstWhere(
      (d) => d.id == _selectedDogId,
      orElse: () => widget.initialDog ?? widget.dogProvider.allDogs.first,
    );

    setState(() => _isSubmitting = true);
    try {
      await widget.adoptionProvider.submitRequest(
        AdoptionRequestModel(
          id: widget.adoptionProvider.generateRequestId(),
          dogId: selectedDog.id,
          dogName: selectedDog.name,
          applicantName: _nameController.text.trim(),
          applicantEmail: _emailController.text.trim(),
          applicantPhone: _phoneController.text.trim(),
          applicantAddress: _addressController.text.trim(),
          livingEnvironment: _livingEnvironment!,
          previousPetExperience: _experienceController.text.trim(),
          reasonForAdoption: _reasonController.text.trim(),
          userId: widget.currentUser?.id ?? 'guest',
          notes: _reasonController.text.trim(),
          createdAt: DateTime.now(),
        ),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Adoption application submitted for ${selectedDog.name}',
          ),
        ),
      );
      Navigator.of(context).pop(true);
    } on DuplicateRequestException catch (e) {
      if (mounted) setState(() => _errorMessage = e.message);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final availableDogs =
        widget.dogProvider.allDogs.where((d) => d.isAvailable).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Adoption Application')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_errorMessage != null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.errorContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _errorMessage!,
                        style: TextStyle(
                          color:
                              Theme.of(context).colorScheme.onErrorContainer,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
                  DropdownButtonFormField<String>(
                    initialValue: availableDogs.any((d) => d.id == _selectedDogId)
                        ? _selectedDogId
                        : null,
                    decoration: const InputDecoration(
                      labelText: 'Selected Dog',
                      prefixIcon: Icon(Icons.pets),
                    ),
                    items: availableDogs
                        .map(
                          (dog) => DropdownMenuItem<String>(
                            value: dog.id,
                            child: Text('${dog.name} (${dog.breed})'),
                          ),
                        )
                        .toList(),
                    onChanged: (value) => setState(() => _selectedDogId = value),
                    validator: (v) =>
                        v == null ? 'Please select a dog' : null,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Applicant Name',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: Validators.fullName,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                    validator: Validators.email,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Phone Number',
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                    validator: Validators.phone,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _addressController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Address',
                      prefixIcon: Icon(Icons.home_outlined),
                    ),
                    validator: (v) =>
                        Validators.requiredField(v, label: 'Address'),
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    initialValue: _livingEnvironment,
                    decoration: const InputDecoration(
                      labelText: 'Living Environment',
                      prefixIcon: Icon(Icons.villa_outlined),
                    ),
                    items: _livingEnvironments
                        .map(
                          (env) => DropdownMenuItem<String>(
                            value: env,
                            child: Text(env),
                          ),
                        )
                        .toList(),
                    onChanged: (value) =>
                        setState(() => _livingEnvironment = value),
                    validator: (v) =>
                        v == null ? 'Living environment is required' : null,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _experienceController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Previous Pet Experience',
                      prefixIcon: Icon(Icons.history_edu_outlined),
                    ),
                    validator: (v) => Validators.requiredField(
                      v,
                      label: 'Previous pet experience',
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _reasonController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Reason for Adoption',
                      prefixIcon: Icon(Icons.favorite_outline),
                    ),
                    validator: (v) => Validators.requiredField(
                      v,
                      label: 'Reason for adoption',
                    ),
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: _isSubmitting ? null : _submit,
                    icon: _isSubmitting
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.send_outlined),
                    label: const Text('Submit Application'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
