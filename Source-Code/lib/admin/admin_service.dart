import '../models/adoption_request_model.dart';
import '../models/dog_model.dart';
import '../providers/adoption_provider.dart';
import '../providers/dog_provider.dart';

/// Coordinates administrative operations on dogs and adoption requests.
class AdminService {
  const AdminService({
    required this.dogProvider,
    required this.adoptionProvider,
  });

  final DogProvider dogProvider;
  final AdoptionProvider adoptionProvider;

  void addDog(DogModel dog) => dogProvider.addDog(dog);

  void removeDog(String dogId) => dogProvider.removeDog(dogId);

  Future<void> approveRequest(String requestId) =>
      adoptionProvider.updateStatus(requestId, AdoptionStatus.approved);

  Future<void> rejectRequest(String requestId) =>
      adoptionProvider.updateStatus(requestId, AdoptionStatus.rejected);
}
