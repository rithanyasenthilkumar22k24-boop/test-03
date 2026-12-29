import '../models/dog_model.dart';

/// Provides dog catalog data and filtering operations.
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
  ];

  List<DogModel> fetchDogs() => List.unmodifiable(_dogs);

  void addDog(DogModel dog) => _dogs.add(dog);

  void updateDog(DogModel updated) {
    final index = _dogs.indexWhere((d) => d.id == updated.id);
    if (index != -1) {
      _dogs[index] = updated;
    }
  }

  void removeDog(String id) {
    _dogs.removeWhere((d) => d.id == id);
  }
}
