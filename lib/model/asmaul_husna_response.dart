// lib/model/asmaul_husna_model.dart
class AsmaulHusnaModel {
  final int index;
  final String latin;
  final String arabic;
  final String translationId; // Akan diisi dari field 'arti'

  AsmaulHusnaModel({
    required this.index,
    required this.latin,
    required this.arabic,
    required this.translationId,
  });

  // Untuk API yang sudah benar (dengan field 'arti')
  factory AsmaulHusnaModel.fromApiJson(Map<String, dynamic> json) {
    return AsmaulHusnaModel(
      index: json['urutan'] ?? 0,
      latin: json['latin'] ?? '',
      arabic: json['arab'] ?? '',
      translationId: json['arti'] ?? '', // LANGSUNG ambil 'arti'
    );
  }

  // Untuk API Aladhan (jika masih digunakan)
  factory AsmaulHusnaModel.fromAladhanJson(Map<String, dynamic> json) {
    return AsmaulHusnaModel(
      index: json['number'] ?? 0,
      latin: json['transliteration'] ?? '',
      arabic: json['name'] ?? '',
      translationId: json['en']?['meaning'] ?? '',
    );
  }

  // Untuk fallback
  factory AsmaulHusnaModel.fromJson(Map<String, dynamic> json) {
    return AsmaulHusnaModel(
      index: json['index'] ?? json['number'] ?? json['urutan'] ?? 0,
      latin: json['latin'] ?? json['transliteration'] ?? '',
      arabic: json['arab'] ?? json['name'] ?? json['arabic'] ?? '',
      translationId:
          json['arti'] ?? json['meaning'] ?? json['translation_id'] ?? '',
    );
  }
}
