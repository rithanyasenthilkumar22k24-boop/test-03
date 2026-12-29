import 'package:flutter_test/flutter_test.dart';
import 'package:furry_adopt/firebase/firebase_config.dart';
import 'package:furry_adopt/models/adoption_request_model.dart';
import 'package:furry_adopt/models/dog_model.dart';
import 'package:furry_adopt/models/notification_model.dart';
import 'package:furry_adopt/models/user_model.dart';
import 'package:furry_adopt/services/adoption_service.dart';
import 'package:furry_adopt/services/dog_service.dart';
import 'package:furry_adopt/services/favorites_service.dart';
import 'package:furry_adopt/services/notification_service.dart';
import 'package:furry_adopt/services/user_profile_service.dart';

void main() {
  test('Firestore collection names and connectivity check work safely', () async {
    expect(FirebaseConfig.usersCollection, 'users');
    expect(FirebaseConfig.dogsCollection, 'dogs');
    expect(FirebaseConfig.favoritesCollection, 'favorites');
    expect(FirebaseConfig.adoptionRequestsCollection, 'adoption_requests');
    expect(FirebaseConfig.notificationsCollection, 'notifications');

    final connected = await FirebaseConfig.checkFirestoreConnectivity();
    expect(connected, isFalse);
  });

  test('Users and Dogs CRUD operations serialize models and generate unique IDs',
      () async {
    final userService = UserProfileService();
    const user = UserModel(
      id: 'user-1',
      name: 'Jordan Lee',
      email: 'jordan@example.com',
      phone: '+1 555 222 1111',
      address: '101 Oak St',
    );
    await userService.saveProfile(user);
    final loadedUser = await userService.fetchProfile(user);
    expect(loadedUser.name, 'Jordan Lee');
    expect(UserModel.fromMap(user.toMap(), user.id).address, '101 Oak St');

    final dogService = DogService();
    final initialCount = dogService.fetchDogs().length;
    const newDog = DogModel(
      id: '',
      name: 'Rocky',
      breed: 'Boxer',
      ageYears: 2.0,
      gender: 'Male',
      size: 'Large',
      location: 'Miami, FL',
      description: 'Energetic and loyal.',
      imageUrl: '',
    );
    await dogService.addDog(newDog);
    final dogs = dogService.fetchDogs();
    expect(dogs.length, initialCount + 1);
    final added = dogs.last;
    expect(added.id, startsWith('dog-'));

    await dogService.updateDog(added.copyWith(isAdopted: true));
    expect(dogService.fetchDogs().last.isAdopted, isTrue);

    await dogService.removeDog(added.id);
    expect(dogService.fetchDogs().length, initialCount);
  });

  test('Favorites, Adoption Requests, and Notifications CRUD with timestamps',
      () async {
    final favService = FavoritesService();
    await favService.addFavorite('user-1', 'dog-1');
    expect(await favService.loadFavorites('user-1'), contains('dog-1'));
    await favService.removeFavorite('user-1', 'dog-1');
    expect(await favService.loadFavorites('user-1'), isEmpty);

    final adoptionService = AdoptionService();
    final req = AdoptionRequestModel(
      id: '',
      dogId: 'dog-1',
      dogName: 'Buddy',
      applicantName: 'Jordan Lee',
      applicantEmail: 'jordan@example.com',
      applicantPhone: '+1 555 222 1111',
      createdAt: DateTime.now(),
    );
    await adoptionService.submitRequest(req);
    final savedReq = adoptionService.fetchRequests().first;
    expect(savedReq.id, startsWith('REQ-'));
    expect(savedReq.createdAt, isA<DateTime>());

    final notificationService = NotificationService();
    final n1 = await notificationService.createNotification(
      userId: 'user-1',
      title: 'Application Submitted',
      body: 'Your request for Buddy is pending review.',
      type: 'adoption_request',
    );
    final n2 = await notificationService.createNotification(
      userId: 'user-1',
      title: 'Application Approved',
      body: 'Your request for Buddy was approved!',
      type: 'adoption_request',
    );
    expect(n1.id, isNot(n2.id));
    expect(n1.id, startsWith('NTF-'));
    expect(NotificationModel.fromMap(n1.toMap(), n1.id).title,
        'Application Submitted');

    await notificationService.markAsRead(n1.id);
    final list = await notificationService.fetchForUser('user-1');
    expect(list.firstWhere((n) => n.id == n1.id).isRead, isTrue);

    await notificationService.deleteNotification(n1.id);
    final remaining = await notificationService.fetchForUser('user-1');
    expect(remaining.any((n) => n.id == n1.id), isFalse);
  });
}
