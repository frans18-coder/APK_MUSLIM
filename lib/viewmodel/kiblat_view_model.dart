import 'package:flutter/material.dart';
import 'package:muslim_app/model/kiblat_response.dart';
import 'package:muslim_app/repository/kiblat_repository.dart';

class QiblaViewModel extends ChangeNotifier {
  final QiblaRepository _apiService;

  QiblaModel? _qiblaData;
  bool _isLoading = false;
  String? _errorMessage;
  double _lastLat = 0.0;
  double _lastLng = 0.0;

  // Perbaikan konstruktor
  QiblaViewModel({QiblaRepository? apiService})
    : _apiService = apiService ?? QiblaRepository();

  QiblaModel? get qiblaData => _qiblaData;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  double get lastLat => _lastLat;
  double get lastLng => _lastLng;

  Future<void> fetchQiblaDirection(double lat, double lng) async {
    _isLoading = true;
    _errorMessage = null;
    _lastLat = lat;
    _lastLng = lng;
    notifyListeners();

    try {
      _qiblaData = await _apiService.fetchQiblaDirection(lat, lng);
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
      _qiblaData = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Method untuk refresh data
  Future<void> refreshQiblaDirection() async {
    if (_lastLat != 0.0 && _lastLng != 0.0) {
      await fetchQiblaDirection(_lastLat, _lastLng);
    }
  }
}
