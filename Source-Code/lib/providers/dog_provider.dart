import 'package:material_ui/material_ui.dart';

import '../models/dog_model.dart';
import '../services/dog_service.dart';

/// State holder for available dogs, search/size filters, and favorites.
class DogProvider extends ChangeNotifier {
  DogProvider({DogService? dogService})
      : _dogService = dogService ?? DogService();

  final DogService _dogService;
  final Set<String> _favoriteIds = {};
  String _searchQuery = '';
  String _selectedSize = 'All';

  List<DogModel> get allDogs => _dogService.fetchDogs();

  String get selectedSize => _selectedSize;

  Set<String> get favoriteIds => Set.unmodifiable(_favoriteIds);

  List<DogModel> get filteredDogs {
    return allDogs.where((dog) {
      final matchesSize =
          _selectedSize == 'All' || dog.size == _selectedSize;
      final q = _searchQuery.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          dog.name.toLowerCase().contains(q) ||
          dog.breed.toLowerCase().contains(q);
      return matchesSize && matchesQuery;
    }).toList();
  }

  List<DogModel> get favoriteDogs =>
      allDogs.where((d) => _favoriteIds.contains(d.id)).toList();

  bool isFavorite(String dogId) => _favoriteIds.contains(dogId);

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

  void addDog(DogModel dog) {
    _dogService.addDog(dog);
    notifyListeners();
  }

  void removeDog(String dogId) {
    _dogService.removeDog(dogId);
    _favoriteIds.remove(dogId);
    notifyListeners();
  }
}
