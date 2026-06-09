import '../model/tasbih_model.dart';

class TasbihRepository {
  static List<TasbihModel> get defaultTasbih => [
    TasbihModel(
      id: '1',
      name: 'Subhanallah',
      arabic: 'سُبْحَانَ اللَّهِ',
      translation: 'Maha Suci Allah',
      target: 33,
    ),
    TasbihModel(
      id: '2',
      name: 'Alhamdulillah',
      arabic: 'الْحَمْدُ لِلَّهِ',
      translation: 'Segala Puji Bagi Allah',
      target: 33,
    ),
    TasbihModel(
      id: '3',
      name: 'Allahu Akbar',
      arabic: 'اللَّهُ أَكْبَرُ',
      translation: 'Allah Maha Besar',
      target: 33,
    ),
    TasbihModel(
      id: '4',
      name: 'La Ilaha Illallah',
      arabic: 'لَا إِلٰهَ إِلَّا اللَّهُ',
      translation: 'Tiada Tuhan Selain Allah',
      target: 33,
    ),
    TasbihModel(
      id: '5',
      name: 'Astaghfirullah',
      arabic: 'أَسْتَغْفِرُ اللَّهَ',
      translation: 'Aku Memohon Ampunan Allah',
      target: 33,
    ),
    TasbihModel(
      id: '6',
      name: 'Subhanallah Wa Bihamdihi',
      arabic: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
      translation: 'Maha Suci Allah dan Segala Puji Bagi-Nya',
      target: 33,
    ),
    TasbihModel(
      id: '7',
      name: 'Subhanallahil Adzim',
      arabic: 'سُبْحَانَ اللَّهِ الْعَظِيمِ',
      translation: 'Maha Suci Allah Yang Maha Agung',
      target: 33,
    ),
    TasbihModel(
      id: '8',
      name: 'Laa Hawla Wa Laa Quwwata Illa Billah',
      arabic: 'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
      translation: 'Tiada Daya dan Kekuatan Kecuali dengan Pertolongan Allah',
      target: 33,
    ),
  ];
}
