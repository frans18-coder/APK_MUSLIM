import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:muslim_app/model/surat_detail_response.dart';
import '../model/surat_response.dart';

class SuratRepository {
  final http.Client _client;
  SuratRepository({http.Client? client}) : _client = client ?? http.Client();

  Future<SuratResponse> getSuratList() async {
    final url = Uri.parse('https://equran.id/api/v2/surat');
    final res = await _client.get(url);

    if (res.statusCode != 200) {
      throw Exception('HTTP ${res.statusCode} : gagal ambil data');
    }

    final Map<String, dynamic> jsonMap = json.decode(res.body);
    return SuratResponse.fromJson(jsonMap);
  }

  Future<SuratDetailResponse> getSuratDetail(int nomor) async {
    final url = Uri.parse('https://equran.id/api/v2/surat/$nomor');
    final res = await _client.get(url);

    if (res.statusCode != 200) {
      throw Exception('HTTP ${res.statusCode} : gagal ambil detail surat');
    }

    final Map<String, dynamic> jsonMap = json.decode(res.body);
    return SuratDetailResponse.fromJson(jsonMap);
  }
}
