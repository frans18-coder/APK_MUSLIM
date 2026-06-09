// lib/viewmodel/asmaul_husna_viewmodel.dart
import 'package:flutter/material.dart';
import 'package:muslim_app/repository/asmaul_husna_repository.dart';
import '../model/asmaul_husna_response.dart';

class AsmaulHusnaViewModel extends ChangeNotifier {
  List<AsmaulHusnaModel> _asmaulHusnaList = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<AsmaulHusnaModel> get asmaulHusnaList => _asmaulHusnaList;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  AsmaulHusnaViewModel() {
    fetchAsmaulHusna();
  }

  Future<void> fetchAsmaulHusna() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final data = await AsmaulHusnaRepository.fetchAsmaulHusna();
      _asmaulHusnaList = data;
      print('✅ Berhasil memuat ${data.length} data');
    } catch (e) {
      _errorMessage = e.toString();
      print('❌ Error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
