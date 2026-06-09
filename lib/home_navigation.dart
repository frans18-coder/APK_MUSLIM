import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:muslim_app/view/asmaul_husna_page.dart';
import 'package:muslim_app/view/doa_page.dart';
import 'package:muslim_app/view/kiblat_page.dart';
import 'package:muslim_app/view/shalat_page.dart';
import 'package:muslim_app/view/surat_page.dart';
import 'package:muslim_app/view/chat_page.dart';
import 'package:muslim_app/view/tasbih_page.dart';
import 'package:provider/provider.dart';

import 'package:muslim_app/viewmodel/shalat_view_model.dart';

// ==================== PAGE ROUTES ====================
class SlidePageRoute extends PageRouteBuilder {
  final Widget page;
  SlidePageRoute({required this.page})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            var tween = Tween(begin: const Offset(1.0, 0.0), end: Offset.zero)
                .chain(CurveTween(curve: Curves.easeInOutCubic));
            return SlideTransition(
                position: animation.drive(tween), child: child);
          },
          transitionDuration: const Duration(milliseconds: 400),
        );
}

class BottomSlidePageRoute extends PageRouteBuilder {
  final Widget page;
  BottomSlidePageRoute({required this.page})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            var tween = Tween(begin: const Offset(0.0, 1.0), end: Offset.zero)
                .chain(CurveTween(curve: Curves.easeInOutCubic));
            return SlideTransition(
                position: animation.drive(tween), child: child);
          },
          transitionDuration: const Duration(milliseconds: 400),
        );
}

// ==================== HELPER ====================
String formatTanggalIndonesia(DateTime date) {
  const months = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];
  return '${date.day} ${months[date.month - 1]} ${date.year}';
}

// ==================== HOME NAVIGATION ====================
class HomeNavigation extends StatefulWidget {
  const HomeNavigation({super.key});

  @override
  State<HomeNavigation> createState() => _HomeNavigationState();
}

class _HomeNavigationState extends State<HomeNavigation>
    with TickerProviderStateMixin {
  int _currentTab = 0;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  Timer? _countdownTimer;

  // FIX: inisialisasi dengan Duration.zero agar tidak null
  Duration _remainingTime = Duration.zero;

  final List<Map<String, String>> _dailyQuotes = [
    {'quote': 'Sebaik-baik kalian adalah yang belajar Al-Quran dan mengajarkannya.', 'source': 'HR. Bukhari'},
    {'quote': 'Barangsiapa menempuh jalan untuk mencari ilmu, Allah akan mudahkan baginya jalan menuju surga.', 'source': 'HR. Muslim'},
    {'quote': 'Senyummu di hadapan saudaramu adalah sedekah.', 'source': 'HR. Tirmidzi'},
    {'quote': 'Sabar adalah cahaya.', 'source': 'HR. Muslim'},
    {'quote': 'Sebaik-baik manusia adalah yang paling bermanfaat bagi manusia lainnya.', 'source': 'HR. Ahmad'},
  ];
  late Map<String, String> _selectedQuote;

  // Untuk menyimpan nama sholat berikutnya supaya bisa ditampilkan sebelum schedules load
  String _nextPrayerName = '';
  String _nextPrayerRaw = '';

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeIn),
    );
    _fadeController.forward();
    _selectedQuote = _dailyQuotes[Random().nextInt(_dailyQuotes.length)];

    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  Future<void> _loadData() async {
    final shalatVM = context.read<ShalatViewModel>();
    final now = DateTime.now();
    await Future.wait([
      shalatVM.fetchMonthlySchedule(
          cityId: 1206, year: now.year, month: now.month),
    ]);
    if (mounted) _startCountdown(shalatVM);
  }

  void _startCountdown(ShalatViewModel vm) {
    _countdownTimer?.cancel();
    if (vm.schedules.isEmpty) return;

    final today = _getTodaySchedule(vm.schedules);
    if (today == null) return;

    final next = _getNextPrayer(today);
    final nextTime = next['time'] as DateTime?;
    if (nextTime == null) return;

    final diff = nextTime.difference(DateTime.now());
    if (mounted) {
      setState(() {
        _remainingTime = diff.isNegative ? Duration.zero : diff;
        _nextPrayerName = next['name'] ?? '';
        _nextPrayerRaw = next['raw'] ?? '';
      });
    }

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        if (_remainingTime.inSeconds > 0) {
          _remainingTime = _remainingTime - const Duration(seconds: 1);
        }
      });
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _countdownTimer?.cancel();
    super.dispose();
  }

  // ==================== BUILD ====================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: _buildHomePage(),
      ),
      bottomNavigationBar: _buildTaskbar(),
    );
  }

  // ==================== TASKBAR (semua menu) ====================
  Widget _buildTaskbar() {
    // Semua menu tersedia di taskbar
    final tabs = [
      {'icon': Icons.home_rounded, 'label': 'Beranda', 'page': null},
      {'icon': Icons.menu_book_rounded, 'label': 'Al-Quran', 'page': const SuratPage()},
      {'icon': Icons.access_time_rounded, 'label': 'Shalat', 'page': const ShalatPage()},
      {'icon': Icons.auto_stories_rounded, 'label': 'Doa', 'page': const DoaPage()},
      {'icon': Icons.star_rounded, 'label': 'Asmaul', 'page': const AsmaulHusnaPage()},
      {'icon': Icons.explore_rounded, 'label': 'Kiblat', 'page': const QiblaView()},
      {'icon': Icons.refresh_rounded, 'label': 'Tasbih', 'page': const TasbihPage()},
      {'icon': Icons.auto_awesome_rounded, 'label': 'AI Chat', 'page': ChatScreen()},
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(top: BorderSide(color: Color(0xFFDDE8F3), width: 1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 62,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              children: List.generate(tabs.length, (i) {
                final isActive = _currentTab == i;
                final page = tabs[i]['page'] as Widget?;

                return GestureDetector(
                  onTap: () {
                    setState(() => _currentTab = i);
                    if (page != null) {
                      if (page is ChatScreen) {
                        Navigator.push(context,
                            BottomSlidePageRoute(page: page));
                      } else {
                        Navigator.push(
                            context, SlidePageRoute(page: page));
                      }
                    }
                  },
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          tabs[i]['icon'] as IconData,
                          size: 22,
                          color: isActive
                              ? const Color(0xFF1A4A6E)
                              : const Color(0xFF94A9BE),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          tabs[i]['label'] as String,
                          style: TextStyle(
                            fontSize: 10,
                            color: isActive
                                ? const Color(0xFF1A4A6E)
                                : const Color(0xFF94A9BE),
                            fontWeight: isActive
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                        ),
                        if (isActive) ...[
                          const SizedBox(height: 2),
                          Container(
                            width: 4,
                            height: 4,
                            decoration: const BoxDecoration(
                              color: Color(0xFF1A4A6E),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }

  // ==================== HOME PAGE ====================
  Widget _buildHomePage() {
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(child: _buildHeader()),
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              _buildSectionLabel('Kategori'),
              const SizedBox(height: 12),
              _buildMenuGrid(),
              const SizedBox(height: 16),
              _buildAIChatCard(),
              const SizedBox(height: 16),
              _buildQuoteCard(),
              const SizedBox(height: 24),
            ]),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1A4A6E), Color(0xFF2166A0)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: const Color(0xFF4A9FD4),
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: Colors.white.withOpacity(0.3), width: 2),
                    ),
                    child: const Icon(Icons.person_rounded,
                        color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Assalamu'alaikum",
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w500),
                      ),
                      Text(
                        formatTanggalIndonesia(DateTime.now()),
                        style: TextStyle(
                            color: Colors.white.withOpacity(0.6),
                            fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildPrayerCard(),
            ],
          ),
        ),
      ),
    );
  }

  // ==================== PRAYER CARD (FIX) ====================
  Widget _buildPrayerCard() {
    return Builder(builder: (context) {
      final vm = context.watch<ShalatViewModel>();

      if (vm.isLoading) {
        return Container(
          height: 130,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Center(
            child: CircularProgressIndicator(
                color: Colors.white, strokeWidth: 2),
          ),
        );
      }

      if (vm.schedules.isEmpty) {
        return GestureDetector(
          onTap: () {
            final now = DateTime.now();
            vm.fetchMonthlySchedule(
                cityId: 1206, year: now.year, month: now.month);
          },
          child: Container(
            height: 80,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Center(
              child: Text('Ketuk untuk memuat jadwal shalat',
                  style: TextStyle(color: Colors.white70, fontSize: 13)),
            ),
          ),
        );
      }

      final today = _getTodaySchedule(vm.schedules);
      if (today == null) return const SizedBox.shrink();

      // FIX: ambil next prayer fresh dari schedule, bukan dari state lama
      final next = _getNextPrayer(today);
      final String nextName = next['name'] as String? ?? _nextPrayerName;
      final String nextRaw = next['raw'] as String? ?? _nextPrayerRaw;

      // FIX: hitung countdown aman
      final hours = _remainingTime.inHours.abs().toString().padLeft(2, '0');
      final mins = (_remainingTime.inMinutes.remainder(60)).abs().toString().padLeft(2, '0');
      final secs = (_remainingTime.inSeconds.remainder(60)).abs().toString().padLeft(2, '0');

      final prayers = [
        {'name': 'Subuh', 'time': today.subuh as String? ?? ''},
        {'name': 'Dzuhur', 'time': today.dzuhur as String? ?? ''},
        {'name': 'Ashar', 'time': today.ashar as String? ?? ''},
        {'name': 'Maghrib', 'time': today.maghrib as String? ?? ''},
        {'name': 'Isya', 'time': today.isya as String? ?? ''},
      ];

      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.12),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Shalat berikutnya',
                      style: TextStyle(
                          color: Colors.white.withOpacity(0.65),
                          fontSize: 11),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      nextName,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      nextRaw.length >= 5 ? nextRaw.substring(0, 5) : nextRaw,
                      style: const TextStyle(
                          color: Color(0xFF7DD3F8),
                          fontSize: 26,
                          fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '$hours:$mins:$secs lagi',
                        style: const TextStyle(
                            color: Color(0xFFFCD34D),
                            fontSize: 11,
                            fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(height: 1, color: Colors.white.withOpacity(0.15)),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: prayers.map((p) {
                final isNext = p['name'] == nextName;
                final timeStr = p['time']!;
                final displayTime =
                    timeStr.length >= 5 ? timeStr.substring(0, 5) : timeStr;
                return Column(
                  children: [
                    Text(
                      p['name']!,
                      style: TextStyle(
                        color: isNext
                            ? const Color(0xFFFCD34D)
                            : Colors.white.withOpacity(0.55),
                        fontSize: 10,
                        fontWeight:
                            isNext ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      width: 4,
                      height: 4,
                      decoration: BoxDecoration(
                        color: isNext
                            ? const Color(0xFFFCD34D)
                            : Colors.transparent,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      displayTime,
                      style: TextStyle(
                        color: isNext
                            ? const Color(0xFFFCD34D)
                            : Colors.white,
                        fontSize: 11,
                        fontWeight:
                            isNext ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ],
        ),
      );
    });
  }

  // ==================== UI WIDGETS ====================
  Widget _buildSectionLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
          color: Color(0xFF2166A0),
          fontSize: 14,
          fontWeight: FontWeight.w600),
    );
  }

  Widget _buildMenuGrid() {
    final menus = [
      {
        'title': 'Al-Quran',
        'sub': 'Baca Al-Quran\nJuz 30',
        'icon': Icons.menu_book_rounded,
        'color': const Color(0xFF1A4A6E),
        'page': const SuratPage(),
      },
      {
        'title': 'Doa Harian',
        'sub': 'Kumpulan doa\nsehari-hari',
        'icon': Icons.auto_stories_rounded,
        'color': const Color(0xFF0E7490),
        'page': const DoaPage(),
      },
      {
        'title': 'Asmaul Husna',
        'sub': '99 nama\nAllah SWT',
        'icon': Icons.star_rounded,
        'color': const Color(0xFF2D7FC4),
        'page': const AsmaulHusnaPage(),
      },
      {
        'title': 'Arah Kiblat',
        'sub': 'Temukan arah\nkiblat',
        'icon': Icons.explore_rounded,
        'color': const Color(0xFF2166A0),
        'page': const QiblaView(),
      },
      {
        'title': 'Tasbih',
        'sub': 'Dzikir digital',
        'icon': Icons.refresh_rounded,
        'color': const Color(0xFF185FA5),
        'page': const TasbihPage(),
      },
      {
        'title': 'Jadwal Shalat',
        'sub': 'Waktu shalat\nharian',
        'icon': Icons.access_time_rounded,
        'color': const Color(0xFF0E7490),
        'page': const ShalatPage(),
      },
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.1,
      ),
      itemCount: menus.length,
      itemBuilder: (context, i) {
        final m = menus[i];
        return GestureDetector(
          onTap: () => Navigator.push(
              context, SlidePageRoute(page: m['page'] as Widget)),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: m['color'] as Color,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: Icon(m['icon'] as IconData,
                        color: Colors.white.withOpacity(0.9), size: 22),
                  ),
                ),
                const Spacer(),
                Text(
                  m['title'] as String,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 3),
                Text(
                  m['sub'] as String,
                  style: TextStyle(
                      color: Colors.white.withOpacity(0.6),
                      fontSize: 11,
                      height: 1.4),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAIChatCard() {
    return GestureDetector(
      onTap: () =>
          Navigator.push(context, BottomSlidePageRoute(page: ChatScreen())),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1A4A6E),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFF2166A0),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.auto_awesome_rounded,
                  color: Color(0xFF7DD3F8), size: 22),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('AI Muslim Assistant',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600)),
                  SizedBox(height: 2),
                  Text('Tanya apapun tentang Islam',
                      style:
                          TextStyle(color: Colors.white60, fontSize: 11)),
                ],
              ),
            ),
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.arrow_forward_rounded,
                  color: Colors.white70, size: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuoteCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDDE8F3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFFE6F1FB),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.format_quote_rounded,
                color: Color(0xFF2166A0), size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'KUTIPAN HARI INI',
                  style: TextStyle(
                      color: Color(0xFF2166A0),
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5),
                ),
                const SizedBox(height: 5),
                Text(
                  _selectedQuote['quote']!,
                  style: const TextStyle(
                      color: Color(0xFF1A4A6E), fontSize: 12, height: 1.6),
                ),
                const SizedBox(height: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE6F1FB),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _selectedQuote['source']!,
                    style: const TextStyle(
                        color: Color(0xFF185FA5), fontSize: 10),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==================== HELPERS ====================
  dynamic _getTodaySchedule(List<dynamic> schedules) {
    final todayStr = DateFormat('dd/MM/yyyy').format(DateTime.now());
    for (var s in schedules) {
      if ((s.tanggal as String).contains(todayStr)) return s;
    }
    return schedules.isNotEmpty ? schedules.first : null;
  }

  Map<String, dynamic> _getNextPrayer(dynamic today) {
    final now = DateTime.now();
    final Map<String, String> prayers = {
      'Subuh': today.subuh as String? ?? '00:00',
      'Dzuhur': today.dzuhur as String? ?? '00:00',
      'Ashar': today.ashar as String? ?? '00:00',
      'Maghrib': today.maghrib as String? ?? '00:00',
      'Isya': today.isya as String? ?? '00:00',
    };

    for (var entry in prayers.entries) {
      try {
        final dt = _parseTimeSafe(today.tanggal as String, entry.value);
        final nowT = DateTime(now.year, now.month, now.day, now.hour, now.minute);
        final pT = DateTime(dt.year, dt.month, dt.day, dt.hour, dt.minute);
        if (!pT.isBefore(nowT)) {
          return {'name': entry.key, 'time': dt, 'raw': entry.value};
        }
      } catch (_) {}
    }

    // Subuh esok hari
    try {
      final dtSubuh = _parseTimeSafe(
          today.tanggal as String, prayers['Subuh']!);
      final tomorrow = DateTime(dtSubuh.year, dtSubuh.month, dtSubuh.day + 1,
          dtSubuh.hour, dtSubuh.minute);
      return {'name': 'Subuh', 'time': tomorrow, 'raw': prayers['Subuh']};
    } catch (_) {
      return {
        'name': 'Subuh',
        'time': DateTime.now().add(const Duration(hours: 1)),
        'raw': '04:30'
      };
    }
  }

  DateTime _parseTimeSafe(String tanggal, String jam) {
    try {
      final clean = tanggal.contains(',')
          ? tanggal.split(',').last.trim()
          : tanggal.trim();
      DateTime date;
      try {
        date = DateFormat("dd/MM/yyyy").parse(clean);
      } catch (_) {
        final n = DateTime.now();
        date = DateTime(n.year, n.month, n.day);
      }
      if (jam.isEmpty || !jam.contains(':')) {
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