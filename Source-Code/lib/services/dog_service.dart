import 'package:cloud_firestore/cloud_firestore.dart';

import '../firebase/firebase_config.dart';
import '../models/dog_model.dart';

/// Provides dog catalog data from Firebase Firestore with a local fallback
/// when Firebase is unconfigured or offline.
class DogService {
  final List<DogModel> _dogs = [
    const DogModel(
      id: 'dog-1',
      name: 'Buddy',
      breed: 'Golden Retriever',
      ageYears: 2.5,
      gender: 'Male',
      size: 'Large',
      location: 'Austin, TX',
      description:
          'Friendly, energetic, and great with families and other pets.',
      imageUrl: '',
    ),
    const DogModel(
      id: 'dog-2',
      name: 'Luna',
      breed: 'Beagle',
      ageYears: 1.5,
      gender: 'Female',
      size: 'Medium',
      location: 'Seattle, WA',
      description:
          'Curious and affectionate companion who loves morning walks.',
      imageUrl: '',
    ),
    const DogModel(
      id: 'dog-3',
      name: 'Milo',
      breed: 'Pembroke Welsh Corgi',
      ageYears: 3.0,
      gender: 'Male',
      size: 'Small',
      location: 'Denver, CO',
      description: 'Playful, smart, and already house-trained.',
      imageUrl: '',
    ),
    const DogModel(
      id: 'dog-4',
      name: 'Daisy',
      breed: 'Labrador Mix',
      ageYears: 4.0,
      gender: 'Female',
      size: 'Large',
      location: 'Portland, OR',
      description: 'Gentle and calm sweetheart who enjoys sunny naps.',
      imageUrl: '',
      isAdopted: true,
    ),
  ];

  List<DogModel> fetchDogs() => List.unmodifiable(_dogs);

  Future<List<DogModel>> loadDogs() async {
    if (FirebaseConfig.isInitialized) {
      final snapshot = await FirebaseFirestore.instance
          .collection(FirebaseConfig.dogsCollection)
          .get();
      if (snapshot.docs.isNotEmpty) {
        _dogs
          ..clear()
          ..addAll(
            snapshot.docs.map((doc) => DogModel.fromMap(doc.data(), doc.id)),
          );
      }
    }
    return List.unmodifiable(_dogs);
  }

  /// Streams shared dog listings from Firestore for cross-device sync.
  Stream<List<DogModel>> watchDogs() {
    if (FirebaseConfig.isInitialized) {
      return FirebaseFirestore.instance
          .collection(FirebaseConfig.dogsCollection)
          .snapshots()
          .map((snapshot) {
        if (snapshot.docs.isNotEmpty) {
          _dogs
            ..clear()
            ..addAll(
              snapshot.docs
                  .map((doc) => DogModel.fromMap(doc.data(), doc.id)),
            );
        }
        return List.unmodifiable(_dogs);
      });
    }
    return Stream.value(List.unmodifiable(_dogs));
  }

  Future<void> addDog(DogModel dog) async {
    final stored = dog.id.isEmpty
        ? dog.copyWith(id: FirebaseConfig.generateDocumentId('dog'))
        : dog;
    if (FirebaseConfig.isInitialized) {
      await FirebaseFirestore.instance
          .collection(FirebaseConfig.dogsCollection)
          .doc(stored.id)
          .set({
        ...stored.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
    _dogs.add(stored);
  }

  Future<void> updateDog(DogModel updated) async {
    if (FirebaseConfig.isInitialized) {
      await FirebaseFirestore.instance
          .collection(FirebaseConfig.dogsCollection)
          .doc(updated.id)
          .set({
        ...updated.toMap(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
    final index = _dogs.indexWhere((d) => d.id == updated.id);
    if (index != -1) {
      _dogs[index] = updated;
    }
  }

  Future<void> removeDog(String id) async {
    if (FirebaseConfig.isInitialized) {
      await FirebaseFirestore.instance
          .collection(FirebaseConfig.dogsCollection)
          .doc(id)
          .delete();
    }
    _dogs.removeWhere((d) => d.id == id);
  }
}
