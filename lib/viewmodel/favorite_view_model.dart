// lib/viewmodel/favorite_view_model.dart
import 'package:flutter/foundation.dart';

import '../repository/favorite_repository.dart';

class FavoriteViewModel extends ChangeNotifier {
  final FavoriteRepository _repository;

  // Cache favorites
  final Map<String, Set<int>> _favorites = {
    'surah': {},
    'doa': {},
    'asmaul_husna': {},
  };

  bool _isLoading = false;
  String? _error;

  FavoriteViewModel(this._repository);

  bool get isLoading => _isLoading;
  String? get error => _error;

  // Getters
  Set<int> get surahFavorites => _favorites['surah']!;
  Set<int> get doaFavorites => _favorites['doa']!;
  Set<int> get asmaulHusnaFavorites => _favorites['asmaul_husna']!;

  int get totalFavorites =>
      _favorites.values.fold(0, (sum, set) => sum + set.length);

  // Cek status favorit
  bool isFavorite(String type, int id) {
    return _favorites[type]?.contains(id) ?? false;
  }

  // Load semua favorit user
  Future<void> loadAllFavorites() async {
    final String userId = 'offline_user';

    _isLoading = true;
    notifyListeners();

    try {
      final allFavorites = await _repository.getAllUserFavorites(userId);

      // Update cache
      _favorites['surah'] = Set.from(allFavorites['surah'] ?? []);
      _favorites['doa'] = Set.from(allFavorites['doa'] ?? []);
      _favorites['asmaul_husna'] = Set.from(allFavorites['asmaul_husna'] ?? []);

      _error = null;
    } catch (e) {
      _error = e.toString();
      print('Error load favorites: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Toggle favorit
  Future<bool> toggleFavorite(String type, int id) async {
    final String userId = 'offline_user';

    final isFav = _favorites[type]?.contains(id) ?? false;

    try {
      if (isFav) {
        final success = await _repository.removeFavorite(userId, type, id);
        if (success) _favorites[type]?.remove(id);
      } else {
        final success = await _repository.addFavorite(userId, type, id);
        if (success) _favorites[type]?.add(id);
      }

      _error = null;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Reset (saat logout)
  void clearAll() {
    _favorites.forEach((key, value) => value.clear());
    notifyListeners();
  }
}
