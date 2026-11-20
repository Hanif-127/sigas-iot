import '../services/language_service.dart';

/// Pilihan standar profil usaha kuliner SIGAS (dipakai bersama oleh CompleteProfileScreen & EditBusinessProfileDialog)
class BusinessProfileOptions {
  static const List<String> categories = [
    'Warung Nasi / Warteg',
    'Kios Bakso / Mie Ayam',
    'Fast Food / Ayam Goreng',
    'Street Food / Kios Gerobak',
    'Katering / Dapur Sentral',
    'Kafe / Kedai Kopi',
    'Lainnya',
  ];

  static const List<String> lpgTypes = [
    'LPG 3 kg (Melon)',
    'Bright Gas 5.5 kg',
    'Bright Gas 12 kg',
    'LPG Komersial 50 kg',
  ];

  static String categoryLabel(String cat, LanguageService lang) {
    switch (cat.trim()) {
      case 'Warung Nasi / Warteg':
      case 'Food Stall / Eatery':
        return lang.t('Warung Nasi / Warteg', 'Food Stall / Eatery');
      case 'Kios Bakso / Mie Ayam':
      case 'Noodle / Meatball Stall':
        return lang.t('Kios Bakso / Mie Ayam', 'Noodle / Meatball Stall');
      case 'Fast Food / Ayam Goreng':
      case 'Fast Food / Fried Chicken':
        return lang.t('Fast Food / Ayam Goreng', 'Fast Food / Fried Chicken');
      case 'Street Food / Kios Gerobak':
      case 'Street Food / Cart':
        return lang.t('Street Food / Kios Gerobak', 'Street Food / Cart');
      case 'Katering / Dapur Sentral':
      case 'Catering / Central Kitchen':
        return lang.t('Katering / Dapur Sentral', 'Catering / Central Kitchen');
      case 'Kafe / Kedai Kopi':
      case 'Cafe / Coffee Shop':
        return lang.t('Kafe / Kedai Kopi', 'Cafe / Coffee Shop');
      case 'Lainnya':
      case 'Other':
        return lang.t('Lainnya', 'Other');
      default:
        return cat;
    }
  }

  /// Kembalikan kunci kanonik kategori bila profil menyimpan label bahasa Inggris
  static String normalizeCategoryKey(String raw) {
    final trimmed = raw.trim();
    switch (trimmed) {
      case 'Food Stall / Eatery':
        return 'Warung Nasi / Warteg';
      case 'Noodle / Meatball Stall':
        return 'Kios Bakso / Mie Ayam';
      case 'Fast Food / Fried Chicken':
        return 'Fast Food / Ayam Goreng';
      case 'Street Food / Cart':
        return 'Street Food / Kios Gerobak';
      case 'Catering / Central Kitchen':
        return 'Katering / Dapur Sentral';
      case 'Cafe / Coffee Shop':
        return 'Kafe / Kedai Kopi';
      case 'Other':
        return 'Lainnya';
      default:
        return trimmed;
    }
  }

  static String lpgTypeLabel(String type, LanguageService lang) {
    switch (type.trim()) {
      case 'LPG Komersial 50 kg':
      case 'Commercial LPG 50 kg':
        return lang.t('LPG Komersial 50 kg', 'Commercial LPG 50 kg');
      default:
        return type;
    }
  }

  static String normalizeLpgTypeKey(String raw) {
    final trimmed = raw.trim();
    if (trimmed == 'Commercial LPG 50 kg') {
      return 'LPG Komersial 50 kg';
    }
    return trimmed;
  }

  /// Terjemahkan hanya alamat bawaan/placeholder agar alamat ketikan pengguna tetap utuh
  static String locationLabel(String location, LanguageService lang) {
    final trimmed = location.trim();
    switch (trimmed) {
      case '':
      case 'Pusat Kuliner UMKM':
      case 'Pusat Kuliner Sentra UMKM':
      case 'Sentra Kuliner UMKM':
        return lang.t(
          trimmed.isEmpty ? 'Sentra Kuliner UMKM' : trimmed,
          'SME Culinary Center',
        );
      case 'Sentra Kuliner Purwokerto Selatan, Kios No. 03':
        return lang.t(
          'Sentra Kuliner Purwokerto Selatan, Kios No. 03',
          'South Purwokerto SME Culinary Center, Stall No. 03',
        );
      default:
        return location;
    }
  }
}
