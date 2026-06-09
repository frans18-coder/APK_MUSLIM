import 'dart:async';
import 'package:flutter/foundation.dart';
import '../model/shalat_schedule_response.dart';
import '../repository/shalat_repository.dart';

class ShalatViewModel extends ChangeNotifier {
  final ShalatRepository _repo;
  ShalatViewModel(this._repo);

  bool _isLoading = false;
  String? _error;
  List<ShalatDaySchedule> _schedules = [];

  bool get isLoading => _isLoading;
  String? get error => _error;
  List<ShalatDaySchedule> get schedules => _schedules;

  Future<void> fetchMonthlySchedule({
    required int cityId,
    required int year,
    required int month,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await _repo.getMonthlySchedule(
        cityId: cityId,
        year: year,
        month: month,
      );

      // DEBUG: Cetak data pertama untuk melihat struktur
      if (kDebugMode && res.schedules.isNotEmpty) {
        print('========== DEBUG SHALAT DATA ==========');
        print('Total schedules: ${res.schedules.length}');
        print('First schedule:');
        print('  tanggal: ${res.schedules[0].tanggal}');
        print('  subuh: ${res.schedules[0].subuh}');
        print('  dzuhur: ${res.schedules[0].dzuhur}');
        print('  ashar: ${res.schedules[0].ashar}');
        print('  maghrib: ${res.schedules[0].maghrib}');
        print('  isya: ${res.schedules[0].isya}');
        print('=======================================');
      }

      _schedules = res.schedules;
    } catch (e) {
      _error = e.toString();
      _schedules = [];
      if (kDebugMode) {
        print('Error fetching schedule: $e');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  FutureOr<dynamic> fetchJadwalShalat() {}
}
