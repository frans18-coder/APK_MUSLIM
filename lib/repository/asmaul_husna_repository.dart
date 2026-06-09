// lib/repository/asmaul_husna_repository.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:muslim_app/model/asmaul_husna_response.dart';

class AsmaulHusnaRepository {
  static const String _baseUrl = 'https://asmaul-husna-api.vercel.app/api/all';

  static Future<List<AsmaulHusnaModel>> fetchAsmaulHusna() async {
    try {
      final response = await http.get(Uri.parse(_baseUrl));

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);

        if (jsonData['statusCode'] == 200 && jsonData['data'] != null) {
          final List<dynamic> dataList = jsonData['data'];

          return dataList.map((item) {
            return AsmaulHusnaModel.fromApiJson(item);
          }).toList();
        }

        return [];
      } else {
        throw Exception('Gagal memuat data: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetch asmaul husna: $e');
      throw Exception('Terjadi kesalahan: $e');
    }
  }
}
