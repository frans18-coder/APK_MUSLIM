import 'dart:convert';
import 'package:http/http.dart' as http;
import '../model/doa_response.dart';

class DoaRepository {
  final http.Client _client;
  DoaRepository({http.Client? client}) : _client = client ?? http.Client();

  Future<List<Doa>> getDoaList() async {
    final url = Uri.parse('https://doa-doa-api-ahmadramadhan.fly.dev/api');
    final res = await _client.get(url);

    if (res.statusCode != 200) {
      throw Exception('Gagal ambil data doa');
    }

    final List<dynamic> jsonList = json.decode(res.body);
    return jsonList.map((e) => Doa.fromJson(e)).toList();
  }
}
