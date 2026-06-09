import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:muslim_app/model/kiblat_response.dart';

class QiblaRepository {
  static const String baseUrl = "https://api.aladhan.com/v1/qibla";

  Future<QiblaModel> fetchQiblaDirection(double lat, double lng) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/$lat/$lng'));

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return QiblaModel.fromJson(jsonData);
      } else {
        throw Exception('Failed to load Qibla direction');
      }
    } catch (e) {
      throw Exception('Error fetching data: $e');
    }
  }
}
