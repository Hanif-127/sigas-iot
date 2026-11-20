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

  static final RegExp _clockExactRegex = RegExp(r'^([01]?\d|2[0-3]):([0-5]\d)$');
  static final RegExp _clockTokenRegex = RegExp(r'\b([01]?\d|2[0-3]):([0-5]\d)\b');
  static final RegExp _leadingLogClockRegex = RegExp(r'^([01]?\d|2[0-3]):([0-5]\d)(?=\s*-|\s*$)');

  static const Map<String, String> _dayTranslationsEn = {
    'Setiap Hari': 'Every Day',
    'Tanpa hari dipilih': 'No days selected',
    'Senin': 'Monday',
    'Selasa': 'Tuesday',
    'Rabu': 'Wednesday',
    'Kamis': 'Thursday',
    'Jumat': 'Friday',
    'Sabtu': 'Saturday',
    'Minggu': 'Sunday',
    'Sen': 'Mon',
    'Sel': 'Tue',
    'Rab': 'Wed',
    'Kam': 'Thu',
    'Jum': 'Fri',
    'Sab': 'Sat',
    'Min': 'Sun',
  };

  /// Format jam dinding `HH:mm`: tetap 24-jam di Bahasa Indonesia, dan AM/PM di Bahasa Inggris.
  static String formatClockForLanguage(String hhMm, {required bool isEnglish}) {
    if (!isEnglish) return hhMm;
    final match = _clockExactRegex.firstMatch(hhMm.trim());
    if (match == null) return hhMm;

    final hour24 = int.parse(match.group(1)!);
    final minute = match.group(2)!;
    final period = hour24 >= 12 ? 'PM' : 'AM';
    final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
    return '$hour12:$minute $period';
  }

  /// Format timestamp log riwayat (`HH:mm - Hari ini` -> `h:mm AM/PM - Today` saat EN; tetap 24-jam saat ID).
  static String formatLogTimestampForLanguage(String timeStr, {required bool isEnglish}) {
    if (!isEnglish) return timeStr;
    var formatted = timeStr
        .replaceAll('Hari ini', 'Today')
        .replaceAll('Kemarin', 'Yesterday');
    formatted = formatted.replaceFirstMapped(_leadingLogClockRegex, (m) {
      return formatClockForLanguage('${m.group(1)}:${m.group(2)}', isEnglish: true);
    });
    return formatted;
  }

  /// Ubah seluruh token jam `HH:mm` di dalam teks jadwal operasional ke AM/PM saat EN.
  static String formatScheduleClocksInTextForLanguage(String text, {required bool isEnglish}) {
    if (!isEnglish) return text;
    return text.replaceAllMapped(_clockTokenRegex, (m) {
      return formatClockForLanguage('${m.group(1)}:${m.group(2)}', isEnglish: true);
    });
  }

  /// Terjemahkan singkatan/nama hari Indonesia (`Sen, Sel, ...`, `Setiap Hari`) ke Inggris saat EN.
  static String translateDaysForLanguage(String text, {required bool isEnglish}) {
    if (!isEnglish) return text;
    var res = text;
    _dayTranslationsEn.forEach((idWord, enWord) {
      res = res.replaceAll(RegExp('\\b${RegExp.escape(idWord)}\\b'), enWord);
    });
    return res;
  }

  String formatClock(String hhMm) => formatClockForLanguage(hhMm, isEnglish: _isEnglish);
  String formatLogTimestamp(String timeStr) => formatLogTimestampForLanguage(timeStr, isEnglish: _isEnglish);
  String formatScheduleClocksInText(String text) => formatScheduleClocksInTextForLanguage(text, isEnglish: _isEnglish);
  String translateDaysInText(String text) => translateDaysForLanguage(text, isEnglish: _isEnglish);
}
