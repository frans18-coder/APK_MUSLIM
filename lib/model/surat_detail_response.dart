class SuratDetailResponse {
  final SuratDetail data;

  SuratDetailResponse({required this.data});

  factory SuratDetailResponse.fromJson(Map<String, dynamic> json) {
    return SuratDetailResponse(data: SuratDetail.fromJson(json['data']));
  }
}

class SuratDetail {
  final int nomor;
  final String namaLatin;
  final List<Ayat> ayat;

  SuratDetail({
    required this.nomor,
    required this.namaLatin,
    required this.ayat,
  });

  factory SuratDetail.fromJson(Map<String, dynamic> json) {
    final list = (json['ayat'] as List?) ?? [];
    return SuratDetail(
      nomor: json['nomor'] ?? 0,
      namaLatin: json['nama_latin'] ?? '',
      ayat: list.map((e) => Ayat.fromJson(e)).toList(),
    );
  }
}

class Ayat {
  final int nomorAyat;
  final String teksArab;
  final String teksLatin;
  final String teksIndonesia;

  Ayat({
    required this.nomorAyat,
    required this.teksArab,
    required this.teksLatin,
    required this.teksIndonesia,
  });

  factory Ayat.fromJson(Map<String, dynamic> json) {
    return Ayat(
      nomorAyat: json['nomorAyat'] ?? 0,
      teksArab: json['teksArab'] ?? '',
      teksLatin: json['teksLatin'] ?? '',
      teksIndonesia: json['teksIndonesia'] ?? '',
    );
  }
}
