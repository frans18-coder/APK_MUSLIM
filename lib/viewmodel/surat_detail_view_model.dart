import 'package:flutter/foundation.dart';
import '../model/surat_detail_response.dart';
import '../repository/surat_repository.dart';

class SuratDetailViewModel extends ChangeNotifier {
  final SuratRepository _repo;
  SuratDetailViewModel(this._repo);

  bool _isLoading = false;
  String? _error;
  List<Ayat> _ayatList = [];

  bool get isLoading => _isLoading;
  String? get error => _error;
  List<Ayat> get ayatList => _ayatList;

  get suratDetail => null;

  Future<void> fetchSuratDetail(int nomor) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await _repo.getSuratDetail(nomor);
      _ayatList = res.data.ayat;
    } catch (e) {
      _error = e.toString();
      _ayatList = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
