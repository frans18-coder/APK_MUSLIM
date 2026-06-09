import 'package:flutter/material.dart';
import 'package:muslim_app/repository/tasbih_repository.dart';
import '../model/tasbih_model.dart';

class TasbihViewModel extends ChangeNotifier {
  List<TasbihModel> _tasbihList = [];
  int _selectedIndex = 0;
  bool _vibrationEnabled = true;
  bool _soundEnabled = false;

  // Getters
  List<TasbihModel> get tasbihList => _tasbihList;
  TasbihModel get selectedTasbih => _tasbihList[_selectedIndex];
  int get selectedIndex => _selectedIndex;
  bool get vibrationEnabled => _vibrationEnabled;
  bool get soundEnabled => _soundEnabled;

  // Progress
  double get progress {
    if (_tasbihList.isEmpty) return 0;
    final current = selectedTasbih.count;
    final target = selectedTasbih.target;
    return current / target;
  }

  String get progressText {
    if (_tasbihList.isEmpty) return '0/0';
    final current = selectedTasbih.count;
    final target = selectedTasbih.target;
    return '$current/$target';
  }

  bool get isCompleted {
    if (_tasbihList.isEmpty) return false;
    return selectedTasbih.count >= selectedTasbih.target;
  }

  // Constructor
  TasbihViewModel() {
    _loadTasbih();
  }

  void _loadTasbih() {
    _tasbihList = TasbihRepository.defaultTasbih.map((t) => t.copyWith()).toList();
    notifyListeners();
  }

  // Increment counter
  void increment() {
    if (_tasbihList.isEmpty) return;

    final current = _tasbihList[_selectedIndex];
    if (current.count < current.target) {
      _tasbihList[_selectedIndex] = current.copyWith(count: current.count + 1);
      notifyListeners();

      // Cek apakah sudah mencapai target
      if (_tasbihList[_selectedIndex].count >= current.target) {
        _showCompletionMessage();
      }
    }
  }

  // Decrement counter
  void decrement() {
    if (_tasbihList.isEmpty) return;

    final current = _tasbihList[_selectedIndex];
    if (current.count > 0) {
      _tasbihList[_selectedIndex] = current.copyWith(count: current.count - 1);
      notifyListeners();
    }
  }

  // Reset counter untuk tasbih yang dipilih
  void resetCurrent() {
    if (_tasbihList.isEmpty) return;

    final current = _tasbihList[_selectedIndex];
    _tasbihList[_selectedIndex] = current.copyWith(count: 0);
    notifyListeners();
  }

  // Reset semua counter
  void resetAll() {
    for (int i = 0; i < _tasbihList.length; i++) {
      _tasbihList[i] = _tasbihList[i].copyWith(count: 0);
    }
    notifyListeners();
  }

  // Ganti tasbih yang dipilih
  void selectTasbih(int index) {
    if (index >= 0 && index < _tasbihList.length) {
      _selectedIndex = index;
      notifyListeners();
    }
  }

  // Toggle vibration
  void toggleVibration() {
    _vibrationEnabled = !_vibrationEnabled;
    notifyListeners();
  }

  // Toggle sound
  void toggleSound() {
    _soundEnabled = !_soundEnabled;
    notifyListeners();
  }

  // Show completion message
  void _showCompletionMessage() {
    // Akan di-handle di View
  }

  // Set target untuk tasbih tertentu
  void setTarget(int index, int newTarget) {
    if (index >= 0 && index < _tasbihList.length && newTarget > 0) {
      final current = _tasbihList[index];
      _tasbihList[index] = TasbihModel(
        id: current.id,
        name: current.name,
        arabic: current.arabic,
        translation: current.translation,
        target: newTarget,
        count: current.count,
      );
      notifyListeners();
    }
  }

  // Get total keseluruhan
  int get totalCount {
    return _tasbihList.fold(0, (sum, item) => sum + item.count);
  }

  int get totalTarget {
    return _tasbihList.fold(0, (sum, item) => sum + item.target);
  }

  double get totalProgress {
    if (totalTarget == 0) return 0;
    return totalCount / totalTarget;
  }
}
