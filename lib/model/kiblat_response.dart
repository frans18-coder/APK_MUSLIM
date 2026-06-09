class QiblaModel {
  final double latitude;
  final double longitude;
  final double direction;

  QiblaModel({
    required this.latitude,
    required this.longitude,
    required this.direction,
  });

  factory QiblaModel.fromJson(Map<String, dynamic> json) {
    return QiblaModel(
      latitude: json['data']['latitude']?.toDouble() ?? 0.0,
      longitude: json['data']['longitude']?.toDouble() ?? 0.0,
      direction: json['data']['direction']?.toDouble() ?? 0.0,
    );
  }
}
