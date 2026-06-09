import 'package:flutter/foundation.dart';
import '../model/surat_response.dart';
import '../repository/surat_repository.dart';

class SuratViewModel extends ChangeNotifier {
  final SuratRepository _repo;
  SuratViewModel(this._repo);

  bool _isLoading = false;
  String? _error;
  List<Surat> _suratList = [];

  bool get isLoading => _isLoading;
  String? get error => _error;
  List<Surat> get suratList => _suratList;

  Future<void> fetchSuratList() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await _repo.getSuratList();
      _suratList = res.data;
    } catch (e) {
      _error = e.toString();
      _suratList = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

}