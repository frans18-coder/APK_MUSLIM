import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../viewmodel/shalat_view_model.dart';

class ShalatPage extends StatefulWidget {
  static const routeName = '/shalat';
  const ShalatPage({super.key});

  @override
  State<ShalatPage> createState() => _ShalatPageState();
}

class _ShalatPageState extends State<ShalatPage> {
  // ── Tema biru (sama seperti SuratPage) ──
  static const Color _primary   = Color(0xFF1A4A6E);
  static const Color _secondary = Color(0xFF2166A0);
  static const Color _accent    = Color(0xFF2D7FC4);
  static const Color _bg        = Color(0xFFF0F4F8);

  // Warna per waktu shalat
  static const _prayerColors = {
    'Subuh'  : Color(0xFF2196F3),
    'Dzuhur' : Color(0xFFFF9800),
    'Ashar'  : Color(0xFF9C27B0),
    'Maghrib': Color(0xFFF44336),
    'Isya'   : Color(0xFF607D8B),
  };

  static const _prayerIcons = {
    'Subuh'  : Icons.wb_twilight,
    'Dzuhur' : Icons.sunny,
    'Ashar'  : Icons.cloud,
    'Maghrib': Icons.nightlight_round,
    'Isya'   : Icons.nights_stay,
  };

  final int cityId = 1206;
  final int year   = 2026;
  final int month  = DateTime.now().month;

  Timer? _timer;
  String _currentDate = '';

  @override
  void initState() {
    super.initState();
    _updateCurrentDate();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ShalatViewModel>().fetchMonthlySchedule(
        cityId: cityId,
        year: year,
        month: month,
      );
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  void _updateCurrentDate() {
    final now = DateTime.now();
    const days   = ['Senin','Selasa','Rabu','Kamis','Jumat','Sabtu','Minggu'];
    const months = ['Januari','Februari','Maret','April','Mei','Juni',
                    'Juli','Agustus','September','Oktober','November','Desember'];
    _currentDate =
        '${days[now.weekday - 1]}, ${now.day} ${months[now.month - 1]} ${now.year}';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ShalatViewModel>();

    return Scaffold(
      backgroundColor: _bg,
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: _buildBody(vm),
            ),
          ),
        ],
      ),
    );
  }

  // ── Header (biru, mirip SuratPage) ────────────────────────────────────────

  Widget _buildHeader() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [_primary, _secondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Back button + title row
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.arrow_back_ios_new_rounded,
                          color: Colors.white, size: 18),
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Text(
                    'Jadwal Shalat',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Tanggal pill
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withOpacity(0.2)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.calendar_today_rounded,
                        size: 13, color: Colors.amber.shade300),
                    const SizedBox(width: 8),
                    Text(
                      _currentDate,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Body ──────────────────────────────────────────────────────────────────

  Widget _buildBody(ShalatViewModel vm) {
    if (vm.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: _primary, strokeWidth: 3),
      );
    }

    if (vm.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                  color: Color(0xFFFFEBEE), shape: BoxShape.circle),
              child: const Icon(Icons.error_outline_rounded,
                  color: Colors.red, size: 46),
            ),
            const SizedBox(height: 16),
            Text(vm.error!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, color: Colors.red)),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => context.read<ShalatViewModel>().fetchMonthlySchedule(
                    cityId: cityId, year: year, month: month),
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Coba Lagi'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      );
    }

    if (vm.schedules.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                  color: Color(0xFFE6F1FB), shape: BoxShape.circle),
              child: const Icon(Icons.calendar_today_rounded,
                  color: _primary, size: 46),
            ),
            const SizedBox(height: 16),
            const Text('Belum ada jadwal',
                style: TextStyle(fontSize: 14, color: _primary)),
          ],
        ),
      );
    }

    final today = _getTodaySchedule(vm.schedules);
    if (today == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                  color: Color(0xFFE6F1FB), shape: BoxShape.circle),
              child: const Icon(Icons.search_off_rounded,
                  color: _primary, size: 46),
            ),
            const SizedBox(height: 16),
            const Text('Jadwal hari ini tidak ditemukan',
                style: TextStyle(fontSize: 14, color: _primary)),
          ],
        ),
      );
    }

    final nextPrayer = _getNextPrayer(today);

    return Column(
      children: [
        _buildNextPrayerCard(nextPrayer),
        const SizedBox(height: 20),

        // Section label
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.schedule_rounded,
                  color: _primary, size: 18),
            ),
            const SizedBox(width: 12),
            const Text(
              'Jadwal Lengkap',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: _primary),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Prayer list card
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: ListView(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 12),
                children: [
                  _buildPrayerRow('Subuh',   today.subuh,   nextPrayer),
                  _divider(),
                  _buildPrayerRow('Dzuhur',  today.dzuhur,  nextPrayer),
                  _divider(),
                  _buildPrayerRow('Ashar',   today.ashar,   nextPrayer),
                  _divider(),
                  _buildPrayerRow('Maghrib', today.maghrib, nextPrayer),
                  _divider(),
                  _buildPrayerRow('Isya',    today.isya,    nextPrayer),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _divider() => Divider(height: 1, color: const Color(0xFFDDE8F3));

  // ── Next prayer countdown card ─────────────────────────────────────────────

  Widget _buildNextPrayerCard(Map<String, dynamic> nextPrayer) {
    final now = DateTime.now();
    final prayerTime = nextPrayer['time'] as DateTime;
    Duration diff = prayerTime.difference(now);
    if (diff.isNegative) diff = Duration.zero;

    String two(int n) => n.toString().padLeft(2, '0');
    final h = two(diff.inSeconds ~/ 3600);
    final m = two((diff.inSeconds % 3600) ~/ 60);
    final s = two(diff.inSeconds % 60);

    final name  = nextPrayer['name'] as String;
    final color = _prayerColors[name] ?? _accent;

    // Progress: proporsi waktu yang sudah berlalu sejak shalat sebelumnya
    final progress =
        1 - (diff.inSeconds / (24 * 3600)).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [_primary, _secondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: _primary.withOpacity(0.3),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Label
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(_prayerIcons[name] ?? Icons.access_time,
                    color: Colors.white, size: 18),
              ),
              const SizedBox(width: 10),
              Text(
                'MENJELANG ${name.toUpperCase()}',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Waktu & countdown
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    nextPrayer['raw'] as String,
                    style: const TextStyle(
                      fontSize: 38,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      fontFamily: 'monospace',
                    ),
                  ),
                  Text(
                    'Waktu shalat',
                    style: TextStyle(
                        fontSize: 11,
                        color: Colors.white.withOpacity(0.7)),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '$h:$m:$s',
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      fontFamily: 'monospace',
                    ),
                  ),
                  Text(
                    'Tersisa',
                    style: TextStyle(
                        fontSize: 11,
                        color: Colors.white.withOpacity(0.7)),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.white.withOpacity(0.2),
              color: Colors.amber.shade300,
              minHeight: 5,
            ),
          ),
        ],
      ),
    );
  }

  // ── Prayer row ─────────────────────────────────────────────────────────────

  Widget _buildPrayerRow(
      String name, String time, Map<String, dynamic> nextPrayer) {
    final isNext = nextPrayer['name'] == name;
    final color  = _prayerColors[name] ?? _accent;
    final icon   = _prayerIcons[name]  ?? Icons.access_time;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: isNext ? _primary.withOpacity(0.06) : Colors.transparent,
        border: isNext
            ? Border.all(color: _primary.withOpacity(0.2), width: 1.5)
            : null,
      ),
      child: Row(
        children: [
          // Accent bar
          Container(
            width: 4,
            height: 42,
            decoration: BoxDecoration(
              color: isNext ? _primary : color,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 14),

          // Icon bubble
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: isNext
                  ? _primary.withOpacity(0.12)
                  : color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon,
                color: isNext ? _primary : color, size: 22),
          ),
          const SizedBox(width: 14),

          // Name + subtitle
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: isNext ? _primary : const Color(0xFF2D3748),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  isNext ? 'Shalat berikutnya' : 'Waktu shalat',
                  style: TextStyle(
                      fontSize: 11, color: Colors.grey.shade500),
                ),
              ],
            ),
          ),

          // Time chip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: isNext ? _primary : const Color(0xFFE6F1FB),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isNext
                    ? _primary
                    : const Color(0xFFDDE8F3),
                width: 1,
              ),
            ),
            child: Text(
              time,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: isNext ? Colors.white : _primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  dynamic _getTodaySchedule(List<dynamic> schedules) {
    final todayStr = DateFormat('dd/MM/yyyy').format(DateTime.now());
    for (var s in schedules) {
      if (s.tanggal.contains(todayStr)) return s;
    }
    return schedules.isNotEmpty ? schedules.first : null;
  }

  Map<String, dynamic> _getNextPrayer(dynamic today) {
    final now = DateTime.now();
    if (today == null) return _fallbackPrayer(now);

    final prayers = {
      'Subuh'  : today.subuh   ?? '00:00',
      'Dzuhur' : today.dzuhur  ?? '00:00',
      'Ashar'  : today.ashar   ?? '00:00',
      'Maghrib': today.maghrib ?? '00:00',
      'Isya'   : today.isya    ?? '00:00',
    };

    for (var entry in prayers.entries) {
      try {
        final dt = _parseTime(today.tanggal, entry.value);
        if (dt.isAfter(now)) {
          return {'name': entry.key, 'time': dt, 'raw': entry.value};
        }
      } catch (_) {}
    }

    try {
      final subuhDt = _parseTime(today.tanggal, prayers['Subuh']!);
      final tomorrowSubuh = DateTime(
          subuhDt.year, subuhDt.month, subuhDt.day + 1,
          subuhDt.hour, subuhDt.minute);
      return {'name': 'Subuh', 'time': tomorrowSubuh, 'raw': prayers['Subuh']};
    } catch (_) {
      return _fallbackPrayer(now);
    }
  }

  Map<String, dynamic> _fallbackPrayer(DateTime now) {
    final t = DateTime(now.year, now.month, now.day + 1, 4, 30);
    return {'name': 'Subuh', 'time': t, 'raw': '04:30'};
  }

  DateTime _parseTime(String tanggal, String jam) {
    try {
      String clean = tanggal.contains(',')
          ? tanggal.split(',').last.trim()
          : tanggal.trim();

      DateTime date;
      try {
        date = DateFormat('dd/MM/yyyy').parse(clean);
      } catch (_) {
        final n = DateTime.now();
        date = DateTime(n.year, n.month, n.day);
      }

      if (jam.isEmpty || jam == '--:--' || !jam.contains(':')) {
        return DateTime(date.year, date.month, date.day);
      }

      final parts = jam.trim().split(':');
      final h = (int.tryParse(parts[0]) ?? 0).clamp(0, 23);
      final m = (int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0)
          .clamp(0, 59);
      return DateTime(date.year, date.month, date.day, h, m);
    } catch (_) {
      final n = DateTime.now();
      return DateTime(n.year, n.month, n.day);
    }
  }
}