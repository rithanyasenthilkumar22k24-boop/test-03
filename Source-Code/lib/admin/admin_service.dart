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

  Future<void> addDog(DogModel dog) => dogProvider.addDog(dog);

  Future<void> updateDog(DogModel dog) => dogProvider.updateDog(dog);

  Future<void> removeDog(String dogId) => dogProvider.removeDog(dogId);

  Future<void> approveRequest(String requestId) async {
    await adoptionProvider.updateStatus(
      requestId,
      AdoptionStatus.approved,
    );
    final request = adoptionProvider.allRequests
        .where((item) => item.id == requestId)
        .firstOrNull;
    if (request == null) return;
    final dog = dogProvider.allDogs
        .where((item) => item.id == request.dogId)
        .firstOrNull;
    if (dog != null) {
      await dogProvider.updateDog(dog.copyWith(isAdopted: true));
    }
  }

  Future<void> rejectRequest(String requestId) =>
      adoptionProvider.updateStatus(requestId, AdoptionStatus.rejected);
}
