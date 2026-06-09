import 'package:flutter/foundation.dart';
import '../model/doa_response.dart';
import '../repository/doa_repository.dart';

class DoaViewModel extends ChangeNotifier {
  final DoaRepository _repo;
  DoaViewModel(this._repo);

  bool _isLoading = false;
  String? _error;
  List<Doa> _doaList = [];

  bool get isLoading => _isLoading;
  String? get error => _error;
  List<Doa> get doaList => _doaList;

  Future<void> fetchDoaList() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _doaList = await _repo.getDoaList();
    } catch (e) {
      _error = e.toString();
      _doaList = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
