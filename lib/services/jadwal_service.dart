import 'package:flutter/material.dart';
import 'package:muslim_app/model/shalat_schedule_response.dart';
import 'package:intl/intl.dart';

class JadwalService {
  static final JadwalService _instance = JadwalService._internal();
  factory JadwalService() => _instance;
  JadwalService._internal();

  ShalatScheduleResponse? _cachedResponse;
  DateTime? _cacheDate;

  ShalatScheduleResponse? get cachedResponse => _cachedResponse;

  Future<ShalatScheduleResponse?> loadJadwal() async {
    final today = DateTime.now();
    if (_cachedResponse != null &&
        _cacheDate != null &&
        _cacheDate!.day == today.day &&
        _cacheDate!.month == today.month &&
        _cacheDate!.year == today.year) {
      return _cachedResponse;
    }

    try {
      // TODO: GANTI DENGAN PANGGILAN API ANDA
      await Future.delayed(const Duration(milliseconds: 500));

      _cachedResponse = ShalatScheduleResponse(
        status: true,
        message: 'Success',
        schedules: [
          ShalatDaySchedule(
            tanggal: DateFormat('yyyy-MM-dd').format(today),
            imsak: '04:30',
            subuh: '04:40',
            terbit: '06:00',
            dhuha: '06:30',
            dzuhur: '12:00',
            ashar: '15:15',
            maghrib: '18:00',
            isya: '19:30',
          ),
        ],
      );

      _cacheDate = today;
      return _cachedResponse;
    } catch (e) {
      debugPrint('Error load jadwal: $e');
      return null;
    }
  }

  ShalatDaySchedule? getJadwalHariIni() {
    if (_cachedResponse == null || _cachedResponse!.schedules.isEmpty) {
      return null;
    }

    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    try {
      return _cachedResponse!.schedules.firstWhere(
        (schedule) => schedule.tanggal == today,
      );
    } catch (e) {
      return _cachedResponse!.schedules.isNotEmpty
          ? _cachedResponse!.schedules.first
          : null;
    }
  }

  DateTime? _parseWaktu(String waktu, DateTime tanggal, {int addDays = 0}) {
    if (waktu.isEmpty) return null;

    try {
      final parts = waktu.split(':');
      if (parts.length != 2) return null;

      return DateTime(
        tanggal.year,
        tanggal.month,
        tanggal.day + addDays,
        int.parse(parts[0]),
        int.parse(parts[1]),
      );
    } catch (e) {
      debugPrint('Error parse waktu $waktu: $e');
      return null;
    }
  }

  // PERBAIKAN: return bool dengan null safety
  bool canCheckNow(String namaShalat) {
    final jadwal = getJadwalHariIni();
    if (jadwal == null) return false;

    final now = DateTime.now();

    try {
      switch (namaShalat) {
        case 'Subuh':
          final start = _parseWaktu(jadwal.subuh, now);
          final end = _parseWaktu(jadwal.dzuhur, now);
          if (start == null || end == null) return false;
          return now.isAfter(start) && now.isBefore(end);

        case 'Dzuhur':
          final start = _parseWaktu(jadwal.dzuhur, now);
          final end = _parseWaktu(jadwal.ashar, now);
          if (start == null || end == null) return false;
          return now.isAfter(start) && now.isBefore(end);

        case 'Ashar':
          final start = _parseWaktu(jadwal.ashar, now);
          final end = _parseWaktu(jadwal.maghrib, now);
          if (start == null || end == null) return false;
          return now.isAfter(start) && now.isBefore(end);

        case 'Maghrib':
          final start = _parseWaktu(jadwal.maghrib, now);
          final end = _parseWaktu(jadwal.isya, now);
          if (start == null || end == null) return false;
          return now.isAfter(start) && now.isBefore(end);

        case 'Isya':
          final start = _parseWaktu(jadwal.isya, now);
          final end = _parseWaktu(jadwal.subuh, now, addDays: 1);
          if (start == null || end == null) return false;
          return now.isAfter(start) && now.isBefore(end);

        default:
          return false;
      }
    } catch (e) {
      debugPrint('Error cek waktu $namaShalat: $e');
      return false;
    }
  }

  // PERBAIKAN: return String dengan null safety
  String getDisabledReason(String namaShalat) {
    final jadwal = getJadwalHariIni();
    if (jadwal == null) return 'Jadwal tidak tersedia';

    final now = DateTime.now();

    try {
      switch (namaShalat) {
        case 'Subuh':
          final start = _parseWaktu(jadwal.subuh, now);
          if (start == null) return 'Jadwal Subuh error';
          if (now.isBefore(start)) {
            return 'Subuh jam ${jadwal.subuh}';
          } else {
            return 'Waktu Subuh habis';
          }
        case 'Dzuhur':
          final start = _parseWaktu(jadwal.dzuhur, now);
          if (start == null) return 'Jadwal Dzuhur error';
          if (now.isBefore(start)) {
            return 'Dzuhur jam ${jadwal.dzuhur}';
          } else {
            return 'Waktu Dzuhur habis';
          }
        case 'Ashar':
          final start = _parseWaktu(jadwal.ashar, now);
          if (start == null) return 'Jadwal Ashar error';
          if (now.isBefore(start)) {
            return 'Ashar jam ${jadwal.ashar}';
          } else {
            return 'Waktu Ashar habis';
          }
        case 'Maghrib':
          final start = _parseWaktu(jadwal.maghrib, now);
          if (start == null) return 'Jadwal Maghrib error';
          if (now.isBefore(start)) {
            return 'Maghrib jam ${jadwal.maghrib}';
          } else {
            return 'Waktu Maghrib habis';
          }
        case 'Isya':
          final start = _parseWaktu(jadwal.isya, now);
          final end = _parseWaktu(jadwal.subuh, now, addDays: 1);
          if (start == null || end == null) return 'Jadwal Isya error';

          if (now.isBefore(start)) {
            return 'Isya jam ${jadwal.isya}';
          } else if (now.isAfter(end)) {
            return 'Waktu Isya habis';
          } else {
            return 'Masuk waktu Isya';
          }
        default:
          return 'Tidak bisa sekarang';
      }
    } catch (e) {
      return 'Cek waktu error';
    }
  }

  // PERBAIKAN: return Map dengan nilai bool pasti (tidak null)
  Map<String, bool> getAllStatus() {
    return {
      'Subuh': canCheckNow('Subuh'),
      'Dzuhur': canCheckNow('Dzuhur'),
      'Ashar': canCheckNow('Ashar'),
      'Maghrib': canCheckNow('Maghrib'),
      'Isya': canCheckNow('Isya'),
    };
  }
}
