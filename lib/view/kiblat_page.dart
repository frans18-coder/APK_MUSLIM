import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:muslim_app/repository/kiblat_repository.dart';
import 'dart:math' as math;
import 'dart:async';

import 'package:muslim_app/viewmodel/kiblat_view_model.dart';

class QiblaView extends StatefulWidget {
  const QiblaView({Key? key}) : super(key: key);

  @override
  State<QiblaView> createState() => _QiblaViewState();
}

class _QiblaViewState extends State<QiblaView> {
  // ── Tema biru (sama seperti SuratPage, ShalatPage, DoaPage, AsmaulHusna) ──
  static const Color _primary   = Color(0xFF1A4A6E);
  static const Color _secondary = Color(0xFF2166A0);
  static const Color _bg        = Color(0xFFF0F4F8);

  late final QiblaViewModel _viewModel;
  double _heading       = 0.0;
  double _qiblaOffset   = 0.0;
  double _targetHeading = 0.0;
  bool _isLoading        = false;
  bool _compassAvailable = true;
  StreamSubscription<CompassEvent>? _compassSubscription;
  final _smoothFactor = 0.1;

  @override
  void initState() {
    super.initState();
    _viewModel = QiblaViewModel(apiService: QiblaRepository());
    _checkCompassAvailability();
    _getCurrentLocation();
  }

  @override
  void dispose() {
    _compassSubscription?.cancel();
    super.dispose();
  }

  Future<void> _checkCompassAvailability() async {
    try {
      await FlutterCompass.events?.first;
      if (mounted) {
        setState(() => _compassAvailable = true);
        _listenToCompass();
      }
    } catch (e) {
      if (mounted) setState(() => _compassAvailable = false);
    }
  }

  void _listenToCompass() {
    _compassSubscription = FlutterCompass.events?.listen((CompassEvent event) {
      if (mounted && event.heading != null) {
        setState(() {
          _targetHeading = event.heading!;
          double diff = _targetHeading - _heading;
          if (diff > 180) diff -= 360;
          else if (diff < -180) diff += 360;
          _heading += diff * _smoothFactor;
          _heading = _heading % 360;
          if (_heading < 0) _heading += 360;

          if (_viewModel.qiblaData != null) {
            _qiblaOffset = _heading - _viewModel.qiblaData!.direction;
            while (_qiblaOffset > 180) _qiblaOffset -= 360;
            while (_qiblaOffset < -180) _qiblaOffset += 360;
          }
        });
      }
    });
  }

  Future<void> _getCurrentLocation() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      LocationPermission permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {
        Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
        );
        await _viewModel.fetchQiblaDirection(
            position.latitude, position.longitude);
        if (mounted && _viewModel.qiblaData != null) {
          setState(() {
            _qiblaOffset = _heading - _viewModel.qiblaData!.direction;
            while (_qiblaOffset > 180) _qiblaOffset -= 360;
            while (_qiblaOffset < -180) _qiblaOffset += 360;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Gagal mendapatkan lokasi: $e'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10)),
        ));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _getQiblaDirectionText() {
    if (_viewModel.qiblaData == null) return '';
    final d = _viewModel.qiblaData!.direction;
    if (d >= 337.5 || d < 22.5)   return 'Utara';
    if (d >= 22.5  && d < 67.5)   return 'Timur Laut';
    if (d >= 67.5  && d < 112.5)  return 'Timur';
    if (d >= 112.5 && d < 157.5)  return 'Tenggara';
    if (d >= 157.5 && d < 202.5)  return 'Selatan';
    if (d >= 202.5 && d < 247.5)  return 'Barat Daya';
    if (d >= 247.5 && d < 292.5)  return 'Barat';
    if (d >= 292.5 && d < 337.5)  return 'Barat Laut';
    return '';
  }

  String _getOffsetDirection() {
    if (_qiblaOffset.abs() < 5) return '✔️ Tepat menghadap Kiblat';
    if (_qiblaOffset > 0) {
      return '← Putar ke kiri ${_qiblaOffset.abs().toStringAsFixed(0)}°';
    }
    return '→ Putar ke kanan ${_qiblaOffset.abs().toStringAsFixed(0)}°';
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: AnimatedBuilder(
              animation: _viewModel,
              builder: (context, _) {
                if (_viewModel.isLoading || _isLoading) {
                  return _buildLoadingScreen();
                }
                if (_viewModel.errorMessage != null) {
                  return _buildErrorScreen();
                }
                if (_viewModel.qiblaData != null) {
                  return _buildMainScreen();
                }
                return _buildInitialScreen();
              },
            ),
          ),
        ],
      ),
    );
  }

  // ── Header ─────────────────────────────────────────────────────────────────

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 12,
        left: 20,
        right: 20,
        bottom: 20,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [_primary, _secondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Back + title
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
              const Expanded(
                child: Text(
                  'Arah Kiblat',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),

          // Koordinat pill (muncul setelah data tersedia)
          if (_viewModel.qiblaData != null) ...[
            const SizedBox(height: 14),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
                border:
                    Border.all(color: Colors.white.withOpacity(0.2)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.location_on_rounded,
                      size: 13, color: Colors.amber.shade300),
                  const SizedBox(width: 8),
                  Text(
                    '${_viewModel.qiblaData!.latitude.toStringAsFixed(2)}°, '
                    '${_viewModel.qiblaData!.longitude.toStringAsFixed(2)}°',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ── Loading ────────────────────────────────────────────────────────────────

  Widget _buildLoadingScreen() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: _primary, strokeWidth: 3),
          const SizedBox(height: 16),
          Text('Mendeteksi lokasi...',
              style: TextStyle(color: _primary.withOpacity(0.8), fontSize: 15)),
        ],
      ),
    );
  }

  // ── Error ──────────────────────────────────────────────────────────────────

  Widget _buildErrorScreen() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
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
            Text(
              _viewModel.errorMessage ?? 'Terjadi kesalahan',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red, fontSize: 14),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _getCurrentLocation,
              style: ElevatedButton.styleFrom(
                backgroundColor: _primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(
                    horizontal: 28, vertical: 12),
              ),
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  // ── Initial (minta izin lokasi) ────────────────────────────────────────────

  Widget _buildInitialScreen() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: const Color(0xFFE6F1FB),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFDDE8F3), width: 2),
              ),
              child: const Icon(Icons.location_on_rounded,
                  size: 52, color: _primary),
            ),
            const SizedBox(height: 24),
            const Text(
              'Aktifkan Lokasi',
              style: TextStyle(
                  color: _primary,
                  fontSize: 20,
                  fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            Text(
              'Aktifkan lokasi untuk mengetahui arah kiblat yang tepat',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Colors.grey.shade600, fontSize: 14, height: 1.5),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: _getCurrentLocation,
              icon: const Icon(Icons.my_location_rounded, size: 18),
              label: const Text('Aktifkan Lokasi'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                    horizontal: 32, vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Main (kompas + info) ───────────────────────────────────────────────────

  Widget _buildMainScreen() {
    final isAligned = _qiblaOffset.abs() < 5;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Card lokasi
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFDDE8F3)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE6F1FB),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.location_on_rounded,
                      color: _primary, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Lokasi Anda',
                          style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: _primary)),
                      const SizedBox(height: 3),
                      Text(
                        '${_viewModel.qiblaData!.latitude.toStringAsFixed(4)}°, '
                        '${_viewModel.qiblaData!.longitude.toStringAsFixed(4)}°',
                        style: TextStyle(
                            fontSize: 13, color: Colors.grey.shade500),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: _getCurrentLocation,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE6F1FB),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.refresh_rounded,
                        color: _primary, size: 18),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Kompas
          Center(
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Lingkaran luar
                Container(
                  width: 280,
                  height: 280,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    border:
                        Border.all(color: const Color(0xFFDDE8F3), width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 20,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                ),

                // Arah mata angin
                ..._buildCompassLabels(),

                // Jarum kiblat
                Transform.rotate(
                  angle: (_viewModel.qiblaData!.direction - _heading) *
                      math.pi /
                      180,
                  child: SizedBox(
                    width: 220,
                    height: 220,
                    child: CustomPaint(painter: QiblaMarkerPainter()),
                  ),
                ),

                // Ka'bah di tengah
                Container(
                  width: 50,
                  height: 50,
                  decoration: const BoxDecoration(
                      color: _primary, shape: BoxShape.circle),
                  child: const Center(
                      child: Text('🕋', style: TextStyle(fontSize: 24))),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Info card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFDDE8F3)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                // Derajat + arah
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Arah Kiblat',
                            style: TextStyle(
                                fontSize: 12, color: Colors.grey.shade500)),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Text(
                              '${_viewModel.qiblaData!.direction.toStringAsFixed(1)}°',
                              style: const TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.w800,
                                color: _primary,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE6F1FB),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                _getQiblaDirectionText(),
                                style: const TextStyle(
                                    color: _primary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE6F1FB),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.explore_rounded,
                          color: _primary, size: 26),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Petunjuk arah
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isAligned
                        ? Colors.green.withOpacity(0.06)
                        : const Color(0xFFE6F1FB),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isAligned
                          ? Colors.green.withOpacity(0.3)
                          : const Color(0xFFDDE8F3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: isAligned
                              ? Colors.green.withOpacity(0.1)
                              : const Color(0xFFDDE8F3),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          isAligned
                              ? Icons.check_circle_rounded
                              : Icons.navigation_rounded,
                          color: isAligned ? Colors.green : _primary,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Petunjuk Arah',
                                style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey.shade500)),
                            const SizedBox(height: 4),
                            Text(
                              _getOffsetDirection(),
                              style: TextStyle(
                                color: isAligned ? Colors.green : _primary,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Peringatan kompas tidak tersedia
                if (!_compassAvailable) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: Colors.red.withOpacity(0.2)),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.warning_rounded,
                            color: Colors.red, size: 18),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Kompas tidak tersedia di perangkat ini',
                            style:
                                TextStyle(color: Colors.red, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),

          Text(
            'Sejajarkan arah (N) dengan atas ponsel',
            style:
                TextStyle(fontSize: 12, color: Colors.grey.shade500),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  List<Widget> _buildCompassLabels() {
    const style = TextStyle(
        fontSize: 16, fontWeight: FontWeight.w700, color: _primary);
    return [
      const Positioned(top: 48,   child: Text('N', style: style)),
      const Positioned(bottom: 48, child: Text('S', style: style)),
      const Positioned(left: 48,  child: Text('W', style: style)),
      const Positioned(right: 48, child: Text('E', style: style)),
    ];
  }
}

// ── Painter ────────────────────────────────────────────────────────────────

class QiblaMarkerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final linePaint = Paint()
      ..color = const Color(0xFF1A4A6E)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    canvas.drawLine(
        center, Offset(center.dx, center.dy - radius + 20), linePaint);

    canvas.drawCircle(
      Offset(center.dx, center.dy - radius + 20),
      6,
      Paint()..color = const Color(0xFF1A4A6E),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}