class SuratResponse {
  final List<Surat> data;

  SuratResponse({required this.data});

  factory SuratResponse.fromJson(Map<String, dynamic> json) {
    final list = (json['data'] as List?) ?? [];
    return SuratResponse(
      data: list.map((e) => Surat.fromJson(e as Map<String, dynamic>)).toList(),
    );
  }
}

class Surat {
  final int nomor;
  final String nama;
  final String namaLatin;
  final int jumlahAyat;
  final String tempatTurun;
  final String arti;

  Surat({
    required this.nomor,
    required this.nama,
    required this.namaLatin,
    required this.jumlahAyat,
    required this.tempatTurun,
    required this.arti,
  });

  factory Surat.fromJson(Map<String, dynamic> json) {
    return Surat(
      nomor: json['nomor'] ?? 0,
      nama: json['nama'] ?? '',
      namaLatin: json['namaLatin'] ?? '',
      jumlahAyat: json['jumlahAyat'] ?? 0,
      tempatTurun: json['tempatTurun'] ?? '',
      arti: json['arti'] ?? '',
    );
  }
}
