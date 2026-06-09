import 'package:flutter/material.dart';

class RamadhanViewModel extends ChangeNotifier {
  int _totalPoint = 0;
  int _infaqCount = 0;
  int get totalPoint => _totalPoint;
  int get infaqCount => _infaqCount;
  int _totalInfaqNominal = 0;
  int get totalInfaqNominal => _totalInfaqNominal;

  int _ceramahCount = 0;
  int get ceramahCount => _ceramahCount;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  List<Map<String, dynamic>> _leaderboard = [];
  List<Map<String, dynamic>> get leaderboard => _leaderboard;

  List<Map<String, dynamic>> _infaqHistory = [];
  List<Map<String, dynamic>> get infaqHistory => _infaqHistory;

  List<Map<String, dynamic>> _ceramahHistory = [];
  List<Map<String, dynamic>> get ceramahHistory => _ceramahHistory;

  // Menyimpan history shalat per hari
  Map<String, List<bool>> _shalatHistory = {};
  Map<String, int> _shalatPointsHistory = {};

  // --- FUNGSI AUTH ---

  Future<bool> signUp(String email, String password, String username) async {
    return true;
  }

  Future<bool> signIn(String email, String password) async {
    return true;
  }

  // --- FUNGSI POIN & DATABASE ---

  Future<void> fetchUserPoint() async {
    // Offline bypass
    notifyListeners();
  }

  Future<void> submitInfaq(int nominal) async {
    try {
      if (nominal > 100000) {
        throw Exception('Maksimal infaq Rp 100.000 per hari');
      }

      final today = DateTime.now().toIso8601String().split('T')[0];

      _totalPoint += 5;

      _infaqHistory.add({
        'id': DateTime.now().millisecondsSinceEpoch,
        'user_id': 'offline_user',
        'nominal': nominal,
        'points': 5,
        'created_at': DateTime.now().toIso8601String(),
      });

      _totalInfaqNominal += nominal;
      _infaqCount++;

      notifyListeners();
    } catch (e) {
      debugPrint("Error submit infaq: $e");
      rethrow;
    }
  }

  Future<void> fetchInfaqHistory() async {
    // Offline bypass
    notifyListeners();
  }

  Future<void> fetchInfaqCount() async {
    // Offline bypass
    notifyListeners();
  }

  Future<void> fetchTotalInfaqNominal() async {
    // Offline bypass
    notifyListeners();
  }

  // --- FUNGSI CERAMAH (5x per hari, 5 poin) ---

  Future<void> fetchCeramahCount() async {
    // Offline bypass
    notifyListeners();
  }

  Future<bool> submitCeramah(Map<String, dynamic> data) async {
    try {
      final today = DateTime.now().toIso8601String().split('T')[0];

      if (_ceramahCount >= 5) {
        throw Exception('Kamu hanya bisa mencatat maksimal 5 ceramah per hari');
      }

      _totalPoint += 5;

      final now = DateTime.now();

      final Map<String, dynamic> insertData = {
        'user_id': 'offline_user',
        'content': data['content'] ?? '',
        'penceramah': data['penceramah'] ?? '',
        'kategori': data['kategori'] ?? '',
        'char_count': data['char_count'] ?? 0,
        'points': 5,
        'date': today,
        'created_at': now.toIso8601String(),
      };

      if (data['lokasi'] != null) insertData['lokasi'] = data['lokasi'];
      if (data['durasi_menit'] != null) insertData['durasi_menit'] = data['durasi_menit'];

      _ceramahHistory.add(insertData);
      _ceramahCount++;

      notifyListeners();
      return true;
    } catch (e) {
      debugPrint("Error submit ceramah: $e");
      rethrow;
    }
  }

  Future<void> fetchCeramahHistory() async {
    // Offline bypass
    notifyListeners();
  }

  // --- FUNGSI SHALAT ---

  Future<void> submitShalat(List<bool> checklist) async {
    try {
      final today = DateTime.now().toIso8601String().split('T')[0];

      int newPointsTotal = _calculatePoints(checklist);
      int oldPoints = _shalatPointsHistory[today] ?? 0;
      int difference = newPointsTotal - oldPoints;

      _totalPoint += difference;
      _shalatHistory[today] = checklist;
      _shalatPointsHistory[today] = newPointsTotal;

      notifyListeners();
    } catch (e) {
      debugPrint("Error submit shalat: $e");
      rethrow;
    }
  }

  int _calculatePoints(List<bool> checklist) {
    int completedCount = checklist.where((element) => element).length;
    if (completedCount == 0) return 0;
    if (completedCount == 5) return 20;
    return completedCount * 4;
  }

  Future<bool> isShalatAlreadyRecordedToday() async {
    final today = DateTime.now().toIso8601String().split('T')[0];
    return _shalatHistory.containsKey(today);
  }

  int calculateShalatPoints(List<bool> checklist) {
    return _calculatePoints(checklist);
  }

  Future<List<bool>?> getTodayShalat() async {
    final today = DateTime.now().toIso8601String().split('T')[0];
    return _shalatHistory[today];
  }

  Future<void> signOut() async {
    _totalPoint = 0;
    _infaqCount = 0;
    _ceramahCount = 0;
    _infaqHistory = [];
    _ceramahHistory = [];
    _shalatHistory.clear();
    _shalatPointsHistory.clear();
    notifyListeners();
  }
}
