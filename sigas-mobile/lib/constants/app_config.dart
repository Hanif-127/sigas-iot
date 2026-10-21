/// Konfigurasi Global & Batas Parameter Keamanan SIGAS
/// Sesuai dengan spesifikasi proposal STEAMPreneur SMK 2026.
class AppConfig {
  // Informasi Aplikasi
  static const String appName = 'SIGAS Mobile';
  static const String appSubtitle = 'Sistem Integrasi Gas Aman';
  static const String version = '1.0.0 (STEAMPreneur 2026)';

  // Ambang Batas Sensor Gas MQ-6 (PPM)
  static const double gasNormalMax = 200.0;   // < 200 PPM: Kondisi Normal (Aman)
  static const double gasWarningPpm = 200.0;  // 200 - 399 PPM: Waspada Rembesan Ringan
  static const double gasEmergencyPpm = 400.0;// >= 400 PPM: Bahaya Kebocoran (Auto-Cutoff)
  static const double gasActionThreshold = 1000.0; // 1.000 PPM: Ambang Tindakan Kritis (~5% LEL)
  static const double gasGaugeMax = 1200.0;   // Batas atas visual gauge

  // Ambang Batas Suhu (°C)
  static const double tempWarning = 45.0;     // Suhu dapur panas
  static const double tempEmergency = 55.0;   // Indikasi overheat / kobaran api sekitar kompor

  // Latensi Respons Target Rancangan
  static const double targetResponseTimeSec = 15.0; // Maksimal respons sistem keseluruhan
  static const double targetServoSpeedSec = 0.4;    // Gerakan servo 90° (< 1 detik)
  static const int persistenceCheckSec = 5;         // Syarat persistensi 5 detik untuk filter uap dapur

  // Parameter Finansial / Numerasi Bisnis (Proposal 6.2)
  static const int hppMinimumPerUnit = 549780; // HPP komponen & bahan habis pakai
  static const int sellingPriceSimulation = 850000; // Skenario harga jual simulasi
  static const int initialInvestmentCost = 458500; // Investasi alat perakitan & keselamatan
  static const int bepUnits = 2; // Titik impas (1,53 dibulatkan jadi 2 unit)
  static const double avgAssetValue = 12500000.0; // Rata-rata aset terlindungi per UMKM (Rp12,5 jt)

  // Konfigurasi Firebase Realtime Database
  // Ganti URL ini dengan URL Realtime Database Anda di Firebase Console:
  // e.g. "https://sigas-steampreneur-default-rtdb.asia-southeast1.firebasedatabase.app"
  static const String firebaseRtdbBaseUrl = '';
  static const String firebaseAuthSecret = ''; // Opsional jika database rules memerlukan auth token

  // Default Unit ID
  static const String defaultUnitId = 'U-01';
  static const String defaultUnitName = 'Warung Rames';
}
