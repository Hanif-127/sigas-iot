/// Konfigurasi Global & Batas Parameter Keamanan SIGAS
class AppConfig {
  // Informasi Aplikasi
  static const String appName = 'SIGAS Mobile';
  static const String appSubtitle = 'Sistem Proteksi Gas UMKM';
  static const String version = '1.0.0';

  // Ambang Batas Sensor Gas MQ-6 (PPM)
  static const double gasNormalMax = 200.0;   // < 200 PPM: Kondisi Normal (Aman)
  static const double gasWarningPpm = 200.0;  // 200 - 399 PPM: Waspada Rembesan Ringan
  static const double gasEmergencyPpm = 400.0;// >= 400 PPM: Bahaya Kebocoran (Auto-Cutoff)
  static const double gasActionThreshold = 1000.0; // 1.000 PPM: Ambang Tindakan Kritis (~5% LEL)
  static const double gasGaugeMax = 1200.0;   // Batas atas visual gauge

  // Ambang Batas Suhu (°C)
  static const double tempWarning = 45.0;     // Suhu dapur panas
  static const double tempEmergency = 55.0;   // Indikasi overheat / kobaran api sekitar kompor

  // Latensi Respons Target
  static const double targetResponseTimeSec = 15.0; // Maksimal respons sistem keseluruhan
  static const double targetServoSpeedSec = 0.4;    // Gerakan servo 90° (< 1 detik)
  static const int persistenceCheckSec = 5;         // Syarat persistensi 5 detik untuk filter uap dapur

  // Konfigurasi Firebase Realtime Database
  static const String firebaseRtdbBaseUrl =
      'https://sigas-iot-default-rtdb.asia-southeast1.firebasedatabase.app';
  static const String firebaseAuthSecret = ''; // Opsional jika database rules memerlukan auth token

  // Default Unit ID
  static const String defaultUnitId = 'U-01';
  static const String defaultUnitName = 'Warung Rames';
}
