import 'dart:async';
import 'dart:math' as math;
import 'package:sensors_plus/sensors_plus.dart';

class CompassService {
  final StreamController<double> _headingController =
      StreamController<double>.broadcast();
  StreamSubscription? _subscription;

  double _lastHeading = 0.0;

  Stream<double> get headingStream => _headingController.stream;

  void startListening() {
    _subscription?.cancel();
    _subscription = magnetometerEvents.listen((event) {
      // Hitung heading sederhana
      double heading = math.atan2(event.y, event.x) * (180 / math.pi);
      heading = (heading + 360) % 360; // Normalisasi 0-360

      // Smoothing sederhana
      _lastHeading = _lastHeading * 0.7 + heading * 0.3;

      if (!_headingController.isClosed) {
        _headingController.add(_lastHeading);
      }
    });
  }

  void stopListening() {
    _subscription?.cancel();
  }

  void dispose() {
    stopListening();
    _headingController.close();
  }
}
