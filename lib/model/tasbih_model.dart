class TasbihModel {
  final String id;
  final String name;
  final String arabic;
  final String translation;
  final int target;
  int count;

  TasbihModel({
    required this.id,
    required this.name,
    required this.arabic,
    required this.translation,
    required this.target,
    this.count = 0,
  });

  // Copy with new count
  TasbihModel copyWith({int? count}) {
    return TasbihModel(
      id: id,
      name: name,
      arabic: arabic,
      translation: translation,
      target: target,
      count: count ?? this.count,
    );
  }

  // Untuk menyimpan ke shared preferences / database
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'arabic': arabic,
      'translation': translation,
      'target': target,
      'count': count,
    };
  }

  factory TasbihModel.fromJson(Map<String, dynamic> json) {
    return TasbihModel(
      id: json['id'],
      name: json['name'],
      arabic: json['arabic'],
      translation: json['translation'],
      target: json['target'],
      count: json['count'] ?? 0,
    );
  }
}
