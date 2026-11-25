#ifndef CONFIG_H
#define CONFIG_H

// ============================================================================
// KONFIGURASI JARINGAN WI-FI & CLOUD
// ============================================================================
// Nilai default jika belum disetel via Web Config Portal (192.168.4.1)
#define DEFAULT_WIFI_SSID           "sigasiot"
#define DEFAULT_WIFI_PASSWORD       "12345678"

// URL Realtime Database dari Firebase Console proyek SIGAS (tanpa https://)
#define FIREBASE_DATABASE_URL       "sigas-iot-default-rtdb.asia-southeast1.firebasedatabase.app"
// Web API Key resmi dari google-services.json
#define FIREBASE_API_KEY            "AIzaSyC7iD0Oi78OpWpFAvMSz5ronRyGwLgA824"

// Identitas Unit Perangkat Default (Contoh: "U-01", "U-02")
#define DEFAULT_DEVICE_ID           "U-01"
// PIN Keamanan 6 Digit untuk pairing resmi ke aplikasi mobile
#define DEFAULT_PAIRING_PIN         "123456"
// Default zona waktu (detik dari UTC; 25200 = UTC+7 WIB, otomatis disinkronkan dari HP)
#define DEFAULT_TIMEZONE_OFFSET_SEC 25200
// Bahasa tampilan OLED & Portal default (0 = Bahasa Indonesia, 1 = English)
#define DEFAULT_UI_LANG             0
// Set ke 1 jika Anonymous Sign-In sudah diaktifkan di Firebase Authentication Console (otomatis fallback ke test_mode bila belum)
#define ENABLE_FIREBASE_ANON_AUTH   1

// ============================================================================
// KONFIGURASI ACCESS POINT (HOTSPOT WEB CONFIG PORTAL & OTA FIRMWARE)
// ============================================================================
// Versi firmware yang tampil di Web Config Portal, OLED Setup & Serial
#define FW_VERSION                  "3.2.0"
// Nama Hotspot AP dan Kata Sandi saat tombol ditekan tahan > 8 detik
#define AP_SETUP_SSID               "SIGAS-Setup"
#define AP_SETUP_PASSWORD           "sigas123"
// Konfigurasi ArduinoOTA saat Mode Setup (> 8 detik) aktif
#define OTA_PORT                    3232
#define OTA_PASSWORD                AP_SETUP_PASSWORD

// ============================================================================
// KONFIGURASI PINOUT PERANGKAT KERAS (ESP32 DevKit V1 - PCB BOLONG V3.0)
// ============================================================================
#define PIN_MQ6_ANALOG              34    // ADC1_CH6 (Sensor Gas LPG MQ-6 Satelit via GX12-3 Pin 3 - Aman saat WiFi aktif)
#define PIN_DHT                     27    // Sensor Suhu & Kelembaban DHT22
#define PIN_RELAY_BUZZER            18    // Relay Ch 1 (IN1): Sirine Buzzer SFM-27 12V
#define PIN_RELAY_SOLENOID          19    // Relay Ch 2 (IN2): Solenoid Valve 2W-025-08 12V NC (Normally Closed)
#define PIN_BUTTON                  4     // Tombol Fisik Multi-Fungsi Belakang (+Y=88.0, Metal 12mm Momentary, Active-LOW: INPUT_PULLUP)
#define PIN_I2C_SDA                 21    // I2C Data (OLED SSD1306 0.96" GME12864-10 & RTC DS3231)
#define PIN_I2C_SCL                 22    // I2C Clock (OLED SSD1306 0.96" GME12864-10 & RTC DS3231)
#define PIN_ROTARY_CLK              25    // Rotary Encoder Bare EC11 CLK/A (+ Kapasitor Milar 103 / 10nF ke GND C untuk Hardware Debounce)
#define PIN_ROTARY_DT               26    // Rotary Encoder Bare EC11 DT/B  (+ Kapasitor Milar 103 / 10nF ke GND C untuk Hardware Debounce)
#define PIN_ROTARY_SW               32    // Rotary Encoder Bare EC11 SW1   (Tekan Kenop: Start/Pause/OK/Reset Timer, Active-LOW INPUT_PULLUP)

// ============================================================================
// LOGIKA AKTUATOR RELAY (OPTOCOUPLER ACTIVE-LOW)
// ============================================================================
#define RELAY_ACTIVE                LOW   // LOW = Relay ON (12V Mengalir)
#define RELAY_INACTIVE              HIGH  // HIGH = Relay OFF (0V Terputus)

// ============================================================================
// KONFIGURASI ORIENTASI LAYAR OLED (SSD1306 128x64)
// ============================================================================
// 0 = Normal (pin/kabel di atas), 2 = Flip 180 derajat (terbalik di enclosure)
#define OLED_ROTATION               0

// ============================================================================
// OFFSET KALIBRASI SUHU & KELEMBABAN (DHT22)
// ============================================================================
#define DHT_TEMP_OFFSET_C           0.0f  // Koreksi offset suhu (Celcius)
#define DHT_HUM_OFFSET_PCT          0.0f  // Koreksi offset kelembaban (%RH)

#endif // CONFIG_H
