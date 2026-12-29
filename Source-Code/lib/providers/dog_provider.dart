import 'package:material_ui/material_ui.dart';

import '../models/dog_model.dart';
import '../services/dog_service.dart';

/// State holder for Firestore dog listings, filters, loading state, and favorites.
class DogProvider extends ChangeNotifier {
  DogProvider({DogService? dogService})
      : _dogService = dogService ?? DogService();

  final DogService _dogService;
  final Set<String> _favoriteIds = {};
  String _searchQuery = '';
  String _selectedSize = 'All';
  bool _onlyAvailable = false;
  bool _isLoading = false;
  String? _errorMessage;

  List<DogModel> get allDogs => _dogService.fetchDogs();

  String get selectedSize => _selectedSize;
  bool get onlyAvailable => _onlyAvailable;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Set<String> get favoriteIds => Set.unmodifiable(_favoriteIds);

  List<DogModel> get filteredDogs {
    return allDogs.where((dog) {
      final matchesSize =
          _selectedSize == 'All' || dog.size == _selectedSize;
      final matchesAvailability = !_onlyAvailable || dog.isAvailable;
      final q = _searchQuery.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          dog.name.toLowerCase().contains(q) ||
          dog.breed.toLowerCase().contains(q) ||
          dog.location.toLowerCase().contains(q);
      return matchesSize && matchesAvailability && matchesQuery;
    }).toList();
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
    } catch (_) {
      _errorMessage = 'Unable to load dog listings. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void toggleFavorite(String dogId) {
    if (_favoriteIds.contains(dogId)) {
      _favoriteIds.remove(dogId);
    } else {
      _favoriteIds.add(dogId);
    }
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSelectedSize(String size) {
    _selectedSize = size;
    notifyListeners();
  }

  void setOnlyAvailable(bool value) {
    _onlyAvailable = value;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _selectedSize = 'All';
    _onlyAvailable = false;
    notifyListeners();
  }

  Future<void> addDog(DogModel dog) async {
    await _dogService.addDog(dog);
    notifyListeners();
  }

  Future<void> removeDog(String dogId) async {
    await _dogService.removeDog(dogId);
    _favoriteIds.remove(dogId);
    notifyListeners();
  }
}
