#ifndef CONFIG_H
#define CONFIG_H

// ============================================================================
// KONFIGURASI JARINGAN WI-FI
// ============================================================================
// Ganti dengan nama Hotspot HP atau Wi-Fi yang tersedia saat pengujian:
#define WIFI_SSID           "sigas-iot"
#define WIFI_PASSWORD       "12345678"

// ============================================================================
// KONFIGURASI FIREBASE CLOUD
// ============================================================================
// URL Realtime Database dari Firebase Console proyek SIGAS (tanpa https://)
#define FIREBASE_DATABASE_URL "sigas-iot-default-rtdb.asia-southeast1.firebasedatabase.app"
// Web API Key resmi dari google-services.json
#define FIREBASE_API_KEY      "AIzaSyC7iD0Oi78OpWpFAvMSz5ronRyGwLgA824"

// Identitas Unit Perangkat Ini (Contoh: "U-01", "U-02")
#define DEVICE_ID             "U-01"
// PIN Keamanan 6 Digit untuk pairing resmi ke aplikasi mobile
#define DEVICE_PAIRING_PIN    "123456"

// ============================================================================
// KONFIGURASI ACCESS POINT (HOTSPOT WEB CONFIG)
// ============================================================================
// Nama Hotspot AP dan Kata Sandi resmi terstandarisasi untuk semua perangkat
#define AP_SETUP_SSID         "SIGAS-Setup"
#define AP_SETUP_PASSWORD     "sigas123"

// ============================================================================
// KONFIGURASI PINOUT PERANGKAT KERAS (ESP32 DevKit V1)
// ============================================================================
#define PIN_MQ6_ANALOG        34    // ADC1_CH6 (Aman dipakai bersamaan dengan WiFi)
#define PIN_SERVO_PWM         18    // Kontrol sinyal servo TD8120MG 20 kg
#define PIN_BUZZER            19    // Alarm sirine aktif lokal (12V via Driver / Transistor)
#define PIN_I2C_SDA           21    // Modul RTC DS3231 Serial Data
#define PIN_I2C_SCL           22    // Modul RTC DS3231 Serial Clock
#define PIN_CONFIG_BUTTON     4     // Tombol Eksternal Konfigurasi (Active-LOW: Ditekan = Sambung ke GND)

// ============================================================================
// KALIBRASI DERAJAT SERVO MEKANIK REGULATOR (NILAI DEFAULT)
// ============================================================================
#define DEFAULT_SERVO_ANGLE_OPEN    0   // Derajat saat katup regulator Buka (0° - 45°)
#define DEFAULT_SERVO_ANGLE_CLOSED  90  // Derajat saat katup regulator Tutup (60° - 180°)

#endif // CONFIG_H
