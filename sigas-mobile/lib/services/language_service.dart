import 'package:flutter/material.dart';

/// Service Manajemen Bahasa Aplikasi SIGAS (Bilingual: ID & EN)
class LanguageService extends ChangeNotifier {
  static final LanguageService instance = LanguageService._internal();
  LanguageService._internal();

  bool _isEnglish = false;
  bool get isEnglish => _isEnglish;

  void setEnglish(bool value) {
    if (_isEnglish != value) {
      _isEnglish = value;
      notifyListeners();
    }
  }

  void toggle() {
    _isEnglish = !_isEnglish;
    notifyListeners();
  }

  /// Terjemahkan teks dwibahasa (ID -> EN)
  String t(String idText, String enText) => _isEnglish ? enText : idText;
}
