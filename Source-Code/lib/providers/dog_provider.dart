import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../firebase/firebase_config.dart';
import '../models/dog_model.dart';
import '../services/dog_service.dart';
import '../services/favorites_service.dart';

/// State holder for Firestore dog listings, search, multi-criteria filters,
/// loading state, and per-user synced favorites.
class DogProvider extends ChangeNotifier {
  DogProvider({
    DogService? dogService,
    FavoritesService? favoritesService,
  })  : _dogService = dogService ?? DogService(),
        _favoritesService = favoritesService ?? FavoritesService();

  final DogService _dogService;
  final FavoritesService _favoritesService;
  Set<String> _favoriteIds = {};
  String _activeUserId = 'guest';
  StreamSubscription<Set<String>>? _favoritesSub;
  StreamSubscription<List<DogModel>>? _dogsSub;
  String _searchQuery = '';
  String _selectedSize = 'All';
  String _selectedAgeRange = 'All';
  String _selectedGender = 'All';
  String _selectedBreed = 'All';
  String _selectedAvailability = 'All';
  bool _isLoading = false;
  String? _errorMessage;

  List<DogModel> get allDogs => _dogService.fetchDogs();

  String get searchQuery => _searchQuery;
  String get selectedSize => _selectedSize;
  String get selectedAgeRange => _selectedAgeRange;
  String get selectedGender => _selectedGender;
  String get selectedBreed => _selectedBreed;
  String get selectedAvailability => _selectedAvailability;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  bool get hasActiveFilters =>
      _searchQuery.trim().isNotEmpty ||
      _selectedSize != 'All' ||
      _selectedAgeRange != 'All' ||
      _selectedGender != 'All' ||
      _selectedBreed != 'All' ||
      _selectedAvailability != 'All';

  List<String> get availableBreeds {
    final breeds = allDogs.map((d) => d.breed).toSet().toList()..sort();
    return ['All', ...breeds];
  }

  Set<String> get favoriteIds => Set.unmodifiable(_favoriteIds);

  List<DogModel> get filteredDogs {
    return allDogs.where((dog) {
      final matchesSize =
          _selectedSize == 'All' || dog.size == _selectedSize;
      final matchesGender =
          _selectedGender == 'All' || dog.gender == _selectedGender;
      final matchesBreed =
          _selectedBreed == 'All' || dog.breed == _selectedBreed;
      final matchesAvailability = _selectedAvailability == 'All' ||
          (_selectedAvailability == 'Available' && dog.isAvailable) ||
          (_selectedAvailability == 'Adopted' && dog.isAdopted);
      final matchesAge = _matchesAgeRange(dog.ageYears);

      final q = _searchQuery.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          dog.name.toLowerCase().contains(q) ||
          dog.breed.toLowerCase().contains(q) ||
          dog.location.toLowerCase().contains(q);

      return matchesSize &&
          matchesGender &&
          matchesBreed &&
          matchesAvailability &&
          matchesAge &&
          matchesQuery;
    }).toList();
  }

  bool _matchesAgeRange(double ageYears) {
    switch (_selectedAgeRange) {
      case 'Puppy (<1y)':
        return ageYears < 1.0;
      case 'Young (1-3y)':
        return ageYears >= 1.0 && ageYears <= 3.0;
      case 'Adult (3y+)':
        return ageYears > 3.0;
      default:
        return true;
    }
  }

  List<DogModel> get favoriteDogs =>
      allDogs.where((d) => _favoriteIds.contains(d.id)).toList();

  bool isFavorite(String dogId) => _favoriteIds.contains(dogId);

  Future<void> loadDogs() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _dogService.loadDogs();
      await _dogsSub?.cancel();
      if (FirebaseConfig.isInitialized) {
        _dogsSub = _dogService.watchDogs().listen((_) {
          notifyListeners();
        });
      }
    } catch (_) {
      _errorMessage = 'Unable to load dog listings. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> syncForUser(String? userId) async {
    final nextUserId =
        (userId != null && userId.isNotEmpty) ? userId : 'guest';
    if (nextUserId == _activeUserId && _favoritesSub != null) return;

    _activeUserId = nextUserId;
    if (!_favoritesService.usesFirestore(_activeUserId)) {
      _favoriteIds = _favoritesService.getLocalFavorites(_activeUserId);
      notifyListeners();
      await _favoritesSub?.cancel();
      _favoritesSub = null;
      return;
    }

    _favoriteIds = {};
    notifyListeners();

    await _favoritesSub?.cancel();
    _favoriteIds = await _favoritesService.loadFavorites(_activeUserId);
    notifyListeners();

    _favoritesSub = _favoritesService
        .watchFavorites(_activeUserId)
        .listen((syncedIds) {
      _favoriteIds = syncedIds;
      notifyListeners();
    });
  }

  Future<void> toggleFavorite(String dogId) async {
    final wasFavorite = _favoriteIds.contains(dogId);
    if (wasFavorite) {
      _favoriteIds.remove(dogId);
    } else {
      _favoriteIds.add(dogId);
    }
    notifyListeners();

    if (wasFavorite) {
      await _favoritesService.removeFavorite(_activeUserId, dogId);
    } else {
      await _favoritesService.addFavorite(_activeUserId, dogId);
    }
  }

  @override
  void dispose() {
    _favoritesSub?.cancel();
    _dogsSub?.cancel();
    super.dispose();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSelectedSize(String size) {
    _selectedSize = size;
    notifyListeners();
  }

  void setSelectedAgeRange(String ageRange) {
    _selectedAgeRange = ageRange;
    notifyListeners();
  }

  void setSelectedGender(String gender) {
    _selectedGender = gender;
    notifyListeners();
  }

  void setSelectedBreed(String breed) {
    _selectedBreed = breed;
    notifyListeners();
  }

  void setSelectedAvailability(String availability) {
    _selectedAvailability = availability;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _selectedSize = 'All';
    _selectedAgeRange = 'All';
    _selectedGender = 'All';
    _selectedBreed = 'All';
    _selectedAvailability = 'All';
    notifyListeners();
  }

  Future<void> addDog(DogModel dog) async {
    await _dogService.addDog(dog);
    notifyListeners();
  }

  Future<void> updateDog(DogModel dog) async {
    await _dogService.updateDog(dog);
    notifyListeners();
  }

  Future<void> removeDog(String dogId) async {
    await _dogService.removeDog(dogId);
    _favoriteIds.remove(dogId);
    notifyListeners();
  }
}
