import 'package:flutter_test/flutter_test.dart';
import 'package:furry_adopt/authentication/auth_service.dart';
import 'package:furry_adopt/providers/adoption_provider.dart';
import 'package:furry_adopt/providers/auth_provider.dart';
import 'package:furry_adopt/providers/dog_provider.dart';
import 'package:furry_adopt/models/adoption_request_model.dart';
import 'package:furry_adopt/models/dog_model.dart';

void main() {
  test('Independent accounts have isolated profiles, favorites, and requests while sharing dog listings',
      () async {
    final authService = AuthService();
    final authProvider = AuthProvider(authService: authService);
    final dogProvider = DogProvider();
    final adoptionProvider = AdoptionProvider();

    // Register User A and customize profile, favorite, and adoption request
    await authProvider.register(
      name: 'User One',
      email: 'user1@example.com',
      phone: '+1 555 111 0001',
      password: 'password123',
    );
    final user1 = authProvider.currentUser!;
    await dogProvider.syncForUser(user1.id);
    adoptionProvider.setActiveUser(user1.id);

    await dogProvider.toggleFavorite('dog-1');
    await adoptionProvider.submitRequest(
      AdoptionRequestModel(
        id: adoptionProvider.generateRequestId(),
        dogId: 'dog-1',
        dogName: 'Buddy',
        applicantName: user1.name,
        applicantEmail: user1.email,
        applicantPhone: user1.phone,
        userId: user1.id,
        createdAt: DateTime.now(),
      ),
    );

    expect(dogProvider.isFavorite('dog-1'), isTrue);
    expect(adoptionProvider.requests.length, 1);

    // Register User B -> should not see User A's favorites or requests,
    // but should share the same dog catalog and be able to apply for the same dog.
    await authProvider.signOut();
    await authProvider.register(
      name: 'User Two',
      email: 'user2@example.com',
      phone: '+1 555 222 0002',
      password: 'password123',
    );
    final user2 = authProvider.currentUser!;
    await dogProvider.syncForUser(user2.id);
    adoptionProvider.setActiveUser(user2.id);

    expect(dogProvider.isFavorite('dog-1'), isFalse);
    expect(adoptionProvider.requests, isEmpty);
    expect(adoptionProvider.hasActiveRequestForDog('dog-1'), isFalse);

    // Shared dog catalog update is visible to all users
    await dogProvider.addDog(
      const DogModel(
        id: 'dog-shared',
        name: 'Charlie',
        breed: 'Poodle',
        ageYears: 2.0,
        gender: 'Male',
        size: 'Small',
        location: 'Boston, MA',
        description: 'Friendly and smart.',
        imageUrl: '',
      ),
    );
    expect(dogProvider.allDogs.any((d) => d.id == 'dog-shared'), isTrue);

    // Switch back to User A -> User A's profile, favorites, and requests remain intact
    await authProvider.signIn('user1@example.com', 'password123');
    await dogProvider.syncForUser(authProvider.currentUser!.id);
    adoptionProvider.setActiveUser(authProvider.currentUser!.id);

    expect(authProvider.currentUser!.name, 'User One');
    expect(dogProvider.isFavorite('dog-1'), isTrue);
    expect(adoptionProvider.requests.length, 1);
    expect(dogProvider.allDogs.any((d) => d.id == 'dog-shared'), isTrue);
  });
}
