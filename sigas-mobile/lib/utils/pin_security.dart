import 'dart:convert';
import 'package:crypto/crypto.dart';

/// Utilitas keamanan PIN Pairing SIGAS menggunakan hashing SHA-256 (sesuai firmware ESP32).
class PinSecurity {
  /// Validasi format PIN tepat 6 digit angka.
  static bool isValidPinFormat(String pin) {
    return RegExp(r'^\d{6}$').hasMatch(pin.trim());
  }

  /// Hitung hash SHA-256 deterministik dari `<UNIT_ID>:<PIN>`.
  static String hashPin(String unitId, String pin) {
    final normalizedId = unitId.trim().toUpperCase();
    final normalizedPin = pin.trim();
    final bytes = utf8.encode('$normalizedId:$normalizedPin');
    return sha256.convert(bytes).toString().toLowerCase();
  }

  /// Verifikasi PIN pengguna terhadap pin_hash di Cloud (dengan fallback kompatibilitas plaintext lama).
  static bool verifyPin({
    required String unitId,
    required String inputPin,
    String? storedPinHash,
    String? legacyPlainPin,
  }) {
    final cleanInput = inputPin.trim();
    if (cleanInput.isEmpty) return false;

    final cleanHash = storedPinHash?.trim().toLowerCase() ?? '';
    if (cleanHash.isNotEmpty) {
      return hashPin(unitId, cleanInput) == cleanHash;
    }

    final fallbackPlain = (legacyPlainPin?.trim().isNotEmpty ?? false)
        ? legacyPlainPin!.trim()
        : '123456';
    return cleanInput == fallbackPlain;
  }
}
