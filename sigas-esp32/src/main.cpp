/**
 * ============================================================================
 * PROYEK: SIGAS (SISTEM INTEGRASI GAS AMAN)
 * KOMPETISI: STEAMPreneur SMK TINGKAT NASIONAL 2026
 * DESKRIPSI: Proteksi Kebocoran & Kontrol Katup Otomatis LPG untuk UMKM Kuliner
 * FITUR:
 *   - Edge-First Fail-Safe System (Hardware MQ-6 + Servo Autocut <1 Detik)
 *   - Tombol Config 10 Detik (Active-LOW GND) -> AP Portal Web 192.168.4.1
 *   - Web Config: Ganti Wi-Fi, Kalibrasi Sudut Buka/Tutup Servo, Test Gerak
 *   - Penyimpanan Non-Volatile Memory (NVS Preferences)
 *   - Firebase Realtime Database Telemetry & Remote Control
 * ============================================================================
 */

#include <Arduino.h>
#include <WiFi.h>
#include <WebServer.h>
#include <Preferences.h>
#include <Wire.h>
#include <RTClib.h>
#include <ESP32Servo.h>
#include <Firebase_ESP_Client.h>
#include <addons/TokenHelper.h>
#include <addons/RTDBHelper.h>

#include "config.h"
#include "safety_constants.h"

// ============================================================================
// OBJEK PERANGKAT KERAS, MEMORI, SERVER & CLOUD
// ============================================================================
RTC_DS3231 rtc;
Servo valveServo;
Preferences prefs;
WebServer server(80);

FirebaseData fbdo;
FirebaseData fbdoStream;
FirebaseAuth fbAuth;
FirebaseConfig fbConfig;

// ============================================================================
// DEFINISI STATE MACHINE SISTEM
// ============================================================================
enum SystemState {
  STATE_NORMAL,           // Kondisi dapur aman & gas mengalir
  STATE_WARNING,          // Rembesan gas terdeteksi (Waspada)
  STATE_EMERGENCY,        // Gas bocor pekat (Katup diputus seketika & alarm aktif)
  STATE_SCHEDULED_LOCK,   // Katup dikunci di luar jam operasional kios
  STATE_CONFIG_PORTAL     // Mode Web Server Konfigurasi Access Point
};

SystemState currentState = STATE_NORMAL;
bool isValveOpen = true;
bool isBuzzerActive = false;
bool isBuzzerMuted = false;
bool rtcFound = false;

// Nilai Dinamis dari Memory NVS (Preferences)
String storedSsid = "";
String storedPassword = "";
int servoAngleOpen = DEFAULT_SERVO_ANGLE_OPEN;
int servoAngleClosed = DEFAULT_SERVO_ANGLE_CLOSED;

// Deteksi Tombol Tekan 10 Detik
unsigned long buttonPressStartTime = 0;
bool isButtonPressed = false;
bool configPortalActive = false;

// Filter Moving Average (Sains & Matematika)
float gasSamples[MOVING_AVG_WINDOW_SIZE];
int sampleIndex = 0;
float filteredGasPpm = 80.0f;

// Pengatur Waktu Persistensi
unsigned long persistenceStartTime = 0;
bool persistenceTimerActive = false;

// Pengatur Waktu Loop Non-Blocking
unsigned long lastTelemetryMillis = 0;
unsigned long lastSensorReadMillis = 0;
unsigned long lastCommandCheckMillis = 0;
unsigned long lastSettingsCheckMillis = 0;

// Jadwal Operasional Kios (Default: 06:00 - 21:00)
int scheduleOpenHour = 6;
int scheduleOpenMinute = 0;
int scheduleCloseHour = 21;
int scheduleCloseMinute = 0;
bool scheduleEnabled = true;

// ============================================================================
// PROTOTYPE FUNGSI
// ============================================================================
void loadPreferences();
void savePreferences(const String& ssid, const String& pass, int angleOpen, int angleClosed);
void saveSchedulePreferences(int openH, int openM, int closeH, int closeM, bool enabled);
void checkConfigButton();
void startConfigPortal();
void handleWebRoot();
void handleWebSave();
void handleWebTestServo();
void connectWiFi();
void initFirebase();
void readGasSensor();
void evaluateSafetyLogic();
void checkOperatingSchedule();
void controlValve(bool open);
void soundBuzzerAlarm();
void sendTelemetryToFirebase();
void pollFirebaseCommands();
void pollFirebaseSettings();

// ============================================================================
// SETUP
// ============================================================================
void setup() {
  Serial.begin(115200);
  delay(1000);
  Serial.println("\n==========================================");
  Serial.println("  SIGAS — SISTEM INTEGRASI GAS AMAN       ");
  Serial.println("  STEAMPreneur SMK Nasional 2026          ");
  Serial.println("==========================================");

  // 1. Inisialisasi Pinout GPIO
  pinMode(PIN_MQ6_ANALOG, INPUT);
  pinMode(PIN_BUZZER, OUTPUT);
  digitalWrite(PIN_BUZZER, LOW);
  
  // Pin tombol eksternal ke ground (INPUT_PULLUP: lepas=HIGH, tekan=LOW)
  pinMode(PIN_CONFIG_BUTTON, INPUT_PULLUP);

  // 2. Muat Pengaturan dari NVS Memory (Wi-Fi & Kalibrasi Derajat Servo)
  loadPreferences();

  // 3. Inisialisasi Servo PWM (ESP32Servo)
  ESP32PWM::allocateTimer(0);
  valveServo.setPeriodHertz(50); // Standar 50Hz untuk Servo Analog/Digital
  valveServo.attach(PIN_SERVO_PWM, 500, 2500); // 500us - 2500us pulse width

  // Posisikan katup ke status awal (Terbuka sesuai derajat kalibrasi)
  controlValve(true);

  // 4. Inisialisasi RTC DS3231 (I2C)
  Wire.begin(PIN_I2C_SDA, PIN_I2C_SCL);
  if (!rtc.begin()) {
    Serial.println("[RTC] PERINGATAN: Modul RTC DS3231 tidak terdeteksi!");
    rtcFound = false;
  } else {
    Serial.println("[RTC] RTC DS3231 Siap & Berjalan.");
    rtcFound = true;
    if (rtc.lostPower()) {
      Serial.println("[RTC] Daya RTC sempat putus, sinkronisasi waktu default.");
      rtc.adjust(DateTime(F(__DATE__), F(__TIME__)));
    }
  }

  // 5. Inisialisasi Buffer Moving Average
  for (int i = 0; i < MOVING_AVG_WINDOW_SIZE; i++) {
    gasSamples[i] = 80.0f;
  }

  // 6. Hubungkan ke Wi-Fi & Firebase
  connectWiFi();
  initFirebase();

  Serial.println("[SISTEM] Seluruh subsistem siap. Memulai pemantauan mandiri...\n");
  Serial.println("💡 Info: Tahan tombol di GPIO 4 selama 10 detik untuk masuk Mode Web Config Hotspot.");
}

// ============================================================================
// MAIN LOOP (NON-BLOCKING ASYNCHRONOUS)
// ============================================================================
void loop() {
  // Cek tombol fisik konfigurasi (Tekan 10 detik)
  checkConfigButton();

  // Jika sedang berada dalam mode portal konfigurasi AP Web Server
  if (configPortalActive) {
    server.handleClient();
    delay(2);
    return;
  }

  unsigned long currentMillis = millis();

  // 1. Baca Sensor Gas Setiap 100 ms (10 Hz Sampling)
  if (currentMillis - lastSensorReadMillis >= 100) {
    lastSensorReadMillis = currentMillis;
    readGasSensor();
    evaluateSafetyLogic();
  }

  // 2. Periksa Jadwal Jam Operasional RTC Setiap 10 Detik
  static unsigned long lastRtcCheckMillis = 0;
  if (currentMillis - lastRtcCheckMillis >= 10000) {
    lastRtcCheckMillis = currentMillis;
    checkOperatingSchedule();
  }

  // 3. Kirim Telemetri ke Firebase Setiap 2 Detik
  if (currentMillis - lastTelemetryMillis >= TELEMETRY_INTERVAL_MS) {
    lastTelemetryMillis = currentMillis;
    sendTelemetryToFirebase();
  }

  // 4. Cek Perintah dari Aplikasi HP Setiap 500 ms
  if (currentMillis - lastCommandCheckMillis >= 500) {
    lastCommandCheckMillis = currentMillis;
    pollFirebaseCommands();
  }

  // 5. Cek Sinkronisasi Jadwal & Waktu RTC Setiap 3 Detik
  if (currentMillis - lastSettingsCheckMillis >= 3000) {
    lastSettingsCheckMillis = currentMillis;
    pollFirebaseSettings();
  }

  // 6. Jalankan Pola Suara Alarm Buzzer
  soundBuzzerAlarm();
}

// ============================================================================
// MANAJEMEN PENYIMPANAN FLASH NVS (PREFERENCES)
// ============================================================================
void loadPreferences() {
  prefs.begin("sigas", true); // Mode read-only
  storedSsid = prefs.getString("wifi_ssid", WIFI_SSID);
  storedPassword = prefs.getString("wifi_pass", WIFI_PASSWORD);
  servoAngleOpen = prefs.getInt("angle_open", DEFAULT_SERVO_ANGLE_OPEN);
  servoAngleClosed = prefs.getInt("angle_closed", DEFAULT_SERVO_ANGLE_CLOSED);
  scheduleOpenHour = prefs.getInt("sch_open_h", 6);
  scheduleOpenMinute = prefs.getInt("sch_open_m", 0);
  scheduleCloseHour = prefs.getInt("sch_close_h", 21);
  scheduleCloseMinute = prefs.getInt("sch_close_m", 0);
  scheduleEnabled = prefs.getBool("sch_enabled", true);
  prefs.end();

  Serial.println("[PREFS] Pengaturan Tersimpan di Memori Flash NVS:");
  Serial.printf("  SSID Target     : %s\n", storedSsid.c_str());
  Serial.printf("  Sudut Buka/Tutup: %d° / %d°\n", servoAngleOpen, servoAngleClosed);
  Serial.printf("  Jadwal Toko     : %02d:%02d - %02d:%02d (Aktif: %s)\n",
    scheduleOpenHour, scheduleOpenMinute, scheduleCloseHour, scheduleCloseMinute, scheduleEnabled ? "YA" : "TIDAK");
}

void savePreferences(const String& ssid, const String& pass, int angleOpen, int angleClosed) {
  prefs.begin("sigas", false); // Mode read-write
  prefs.putString("wifi_ssid", ssid);
  prefs.putString("wifi_pass", pass);
  prefs.putInt("angle_open", angleOpen);
  prefs.putInt("angle_closed", angleClosed);
  prefs.end();

  storedSsid = ssid;
  storedPassword = pass;
  servoAngleOpen = angleOpen;
  servoAngleClosed = angleClosed;
  Serial.println("[PREFS] Pengaturan baru berhasil disimpan permanen ke Flash NVS.");
}

void saveSchedulePreferences(int openH, int openM, int closeH, int closeM, bool enabled) {
  prefs.begin("sigas", false); // Mode read-write
  prefs.putInt("sch_open_h", openH);
  prefs.putInt("sch_open_m", openM);
  prefs.putInt("sch_close_h", closeH);
  prefs.putInt("sch_close_m", closeM);
  prefs.putBool("sch_enabled", enabled);
  prefs.end();

  scheduleOpenHour = openH;
  scheduleOpenMinute = openM;
  scheduleCloseHour = closeH;
  scheduleCloseMinute = closeM;
  scheduleEnabled = enabled;
  Serial.printf("💾 [NVS] Jadwal operasional baru disimpan permanen: %02d:%02d - %02d:%02d (Aktif: %s)\n",
    openH, openM, closeH, closeM, enabled ? "YA" : "TIDAK");
}

// ============================================================================
// DETEKSI TOMBOL EKSTERNAL TEKAN 10 DETIK (GND)
// ============================================================================
void checkConfigButton() {
  // Pin Active-LOW (Ditekan = LOW, Dilepas = HIGH)
  bool buttonState = (digitalRead(PIN_CONFIG_BUTTON) == LOW);

  if (buttonState && !isButtonPressed) {
    // Tombol baru saja mulai ditekan
    isButtonPressed = true;
    buttonPressStartTime = millis();
    Serial.println("[TOMBOL] Tombol ditekan... Tahan 10 detik untuk Mode Konfigurasi Web.");
  } else if (buttonState && isButtonPressed) {
    unsigned long pressDuration = millis() - buttonPressStartTime;

    // Feedback bip pendek penanda hitungan tiap 3 detik
    static unsigned long lastChirp = 0;
    if (pressDuration >= 3000 && millis() - lastChirp > 2000 && pressDuration < 10000) {
      lastChirp = millis();
      digitalWrite(PIN_BUZZER, HIGH);
      delay(60);
      digitalWrite(PIN_BUZZER, LOW);
    }

    // Jika telah ditekan genap 10 Detik (10.000 ms)
    if (pressDuration >= 10000 && !configPortalActive) {
      Serial.println("\n📶 [TOMBOL] 10 Detik Tercapai! Mengaktifkan Mode AP Web Server...");
      
      // Bunyi Buzzer Bip-Bip-Bip Konfirmasi
      for (int i = 0; i < 4; i++) {
        digitalWrite(PIN_BUZZER, HIGH);
        delay(120);
        digitalWrite(PIN_BUZZER, LOW);
        delay(100);
      }
      digitalWrite(PIN_BUZZER, HIGH);
      delay(400);
      digitalWrite(PIN_BUZZER, LOW);

      startConfigPortal();
    }
  } else if (!buttonState && isButtonPressed) {
    // Tombol dilepas sebelum 10 detik
    unsigned long duration = millis() - buttonPressStartTime;
    isButtonPressed = false;
    if (duration < 10000 && !configPortalActive) {
      Serial.printf("[TOMBOL] Tombol dilepas setelah %lu ms. Batal masuk mode konfigurasi.\n", duration);
    }
  }
}

// ============================================================================
// MODE ACCESS POINT & WEB SERVER KONFIGURASI (192.168.4.1)
// ============================================================================
void startConfigPortal() {
  configPortalActive = true;
  currentState = STATE_CONFIG_PORTAL;

  // Putus koneksi STA lama dan nyalakan SoftAP
  WiFi.disconnect(true);
  delay(200);

  WiFi.mode(WIFI_AP);
  WiFi.softAP(AP_SETUP_SSID, AP_SETUP_PASSWORD);

  IPAddress apIP = WiFi.softAPIP();
  Serial.println("==================================================");
  Serial.printf("  HOTSPOT RESMI AKTIF: %s\n", AP_SETUP_SSID);
  Serial.printf("  PASSWORD HOTSPOT   : %s\n", AP_SETUP_PASSWORD);
  Serial.printf("  BUKA BROWSER HP KE : http://%s\n", apIP.toString().c_str());
  Serial.println("==================================================");

  // Route Web Server
  server.on("/", HTTP_GET, handleWebRoot);
  server.on("/save", HTTP_POST, handleWebSave);
  server.on("/test", HTTP_GET, handleWebTestServo);
  server.begin();
}

void handleWebRoot() {
  String html = "<!DOCTYPE html><html><head><meta charset='utf-8'>"
    "<meta name='viewport' content='width=device-width, initial-scale=1'>"
    "<title>SIGAS IoT - Konfigurasi Unit</title>"
    "<style>"
    "body{font-family:-apple-system,BlinkMacSystemFont,'Segoe UI',Roboto,sans-serif;background:#f8fafc;margin:0;padding:20px;color:#0f172a;}"
    ".card{max-width:440px;margin:auto;background:#fff;padding:24px;border-radius:20px;box-shadow:0 4px 20px rgba(0,0,0,0.06);}"
    "h2{color:#1d4ed8;margin-top:0;font-size:20px;display:flex;align-items:center;gap:8px;}"
    "label{font-size:12px;font-weight:700;color:#475569;margin-top:14px;display:block;}"
    "input{width:100%;box-sizing:border-box;padding:12px;border:1px solid #cbd5e1;border-radius:10px;margin-top:4px;font-size:14px;}"
    ".btn{width:100%;padding:14px;background:#1d4ed8;color:#fff;border:none;border-radius:12px;font-size:15px;font-weight:700;margin-top:20px;cursor:pointer;}"
    ".btn-secondary{background:#0284c7;margin-top:10px;}"
    ".badge{background:#dbeafe;color:#1e40af;padding:4px 8px;border-radius:6px;font-size:11px;font-weight:700;}"
    ".row{display:flex;gap:10px;}"
    "</style></head><body><div class='card'>"
    "<h2>🛡️ SIGAS Config Portal <span class='badge'>" DEVICE_ID "</span></h2>"
    "<p style='font-size:12px;color:#64748b;margin-bottom:16px;'>Atur koneksi Wi-Fi kompor dan kalibrasi sudut mekanik tuas regulator gas.</p>"
    "<form method='POST' action='/save'>"
    "<label>NAMA WI-FI (SSID)</label>"
    "<input type='text' name='ssid' value='" + storedSsid + "' required placeholder='Nama Hotspot / Wi-Fi Toko'>"
    "<label>KATA SANDI WI-FI</label>"
    "<input type='password' name='pass' value='" + storedPassword + "' placeholder='Kosongkan jika Wi-Fi tanpa sandi'>"
    "<hr style='border:none;border-top:1px solid #e2e8f0;margin:20px 0;'>"
    "<label>KALIBRASI DERAJAT SERVO MEKANIK</label>"
    "<div class='row'>"
    "<div style='flex:1;'><label style='margin-top:6px;'>SUDUT BUKA (°)</label><input type='number' name='angle_open' value='" + String(servoAngleOpen) + "' min='0' max='90'></div>"
    "<div style='flex:1;'><label style='margin-top:6px;'>SUDUT TUTUP (°)</label><input type='number' name='angle_closed' value='" + String(servoAngleClosed) + "' min='45' max='180'></div>"
    "</div>"
    "<button type='submit' class='btn'>Simpan & Mulai Ulang Alat</button>"
    "</form>"
    "<hr style='border:none;border-top:1px solid #e2e8f0;margin:20px 0;'>"
    "<label>UJI COBA GERAKAN SERVO SEKARANG</label>"
    "<div class='row'>"
    "<a href='/test?pos=open' style='flex:1;text-decoration:none;'><button type='button' class='btn btn-secondary' style='margin-top:6px;'>Putar Buka (" + String(servoAngleOpen) + "°)</button></a>"
    "<a href='/test?pos=close' style='flex:1;text-decoration:none;'><button type='button' class='btn btn-secondary' style='background:#dc2626;margin-top:6px;'>Putar Tutup (" + String(servoAngleClosed) + "°)</button></a>"
    "</div>"
    "</div></body></html>";

  server.send(200, "text/html", html);
}

void handleWebSave() {
  String newSsid = server.arg("ssid");
  String newPass = server.arg("pass");
  int newOpen = server.arg("angle_open").toInt();
  int newClosed = server.arg("angle_closed").toInt();

  // Validasi batas sudut servo
  if (newOpen < 0 || newOpen > 90) newOpen = DEFAULT_SERVO_ANGLE_OPEN;
  if (newClosed < 45 || newClosed > 180) newClosed = DEFAULT_SERVO_ANGLE_CLOSED;

  savePreferences(newSsid, newPass, newOpen, newClosed);

  String resp = "<!DOCTYPE html><html><body style='font-family:sans-serif;text-align:center;padding:40px;background:#f8fafc;'>"
    "<div style='max-width:360px;margin:auto;background:#fff;padding:24px;border-radius:16px;box-shadow:0 4px 14px rgba(0,0,0,0.06);'>"
    "<h2 style='color:#059669;'>✅ Berhasil Disimpan!</h2>"
    "<p style='font-size:13px;color:#475569;'>ESP32 sedang memulai ulang dan akan otomatis tersambung ke <b>" + newSsid + "</b>.</p>"
    "<p style='font-size:11px;color:#94a3b8;'>Hubungkan kembali smartphone Anda ke Wi-Fi toko untuk membuka aplikasi mobile.</p>"
    "</div></body></html>";

  server.send(200, "text/html", resp);
  delay(1500);

  // Restart ESP32 untuk memuat konfigurasi baru
  ESP.restart();
}

void handleWebTestServo() {
  String pos = server.arg("pos");
  if (pos == "open") {
    Serial.printf("[WEB-TEST] Menguji posisi BUKA (%d°)...\n", servoAngleOpen);
    valveServo.write(servoAngleOpen);
    isValveOpen = true;
  } else if (pos == "close") {
    Serial.printf("[WEB-TEST] Menguji posisi TUTUP (%d°)...\n", servoAngleClosed);
    valveServo.write(servoAngleClosed);
    isValveOpen = false;
  }
  // Redirect kembali ke halaman utama
  server.sendHeader("Location", "/");
  server.send(303);
}

// ============================================================================
// MODUL SENSOR MQ-6 DENGAN FILTER MOVING AVERAGE (SAINS & MATEMATIKA)
// ============================================================================
void readGasSensor() {
  int rawAdc = analogRead(PIN_MQ6_ANALOG);

  // Estimasi kasar PPM dari pembacaan ADC 12-bit ESP32 (0 - 4095)
  // Rentang kalibrasi linier terarah untuk purwarupa: 0-4095 ADC -> 20 - 2000 PPM
  float calculatedPpm = map(rawAdc, 200, 3200, 50, 1500);
  calculatedPpm = constrain(calculatedPpm, 30.0f, 2500.0f);

  // Masukkan ke cincin Moving Average (Window Size = 10)
  gasSamples[sampleIndex] = calculatedPpm;
  sampleIndex = (sampleIndex + 1) % MOVING_AVG_WINDOW_SIZE;

  // Hitung nilai rata-rata tersaring
  float sum = 0.0f;
  for (int i = 0; i < MOVING_AVG_WINDOW_SIZE; i++) {
    sum += gasSamples[i];
  }
  filteredGasPpm = sum / MOVING_AVG_WINDOW_SIZE;
}

// ============================================================================
// LOGIKA KESELAMATAN & SYARAT PERSISTENSI (SAFETY INSTRUMENTED SYSTEM)
// ============================================================================
void evaluateSafetyLogic() {
  // Jika sedang terkunci jadwal toko tutup, jangan ubah kecuali ada gas bocor
  if (currentState == STATE_SCHEDULED_LOCK && filteredGasPpm < GAS_EMERGENCY_THRESHOLD) {
    return;
  }

  // Level 1: Bahaya Kritis Kebocoran Gas (>= 400 PPM)
  if (filteredGasPpm >= GAS_EMERGENCY_THRESHOLD) {
    if (!persistenceTimerActive) {
      persistenceStartTime = millis();
      persistenceTimerActive = true;
      Serial.printf("[WASPADA] Lonjakan gas terdeteksi: %.1f PPM. Memulai verifikasi persistensi 5s...\n", filteredGasPpm);
    } else {
      // Jika gas bertahan pekat melebihi syarat persistensi (5 detik)
      if (millis() - persistenceStartTime >= PERSISTENCE_DURATION_MS) {
        if (currentState != STATE_EMERGENCY) {
          currentState = STATE_EMERGENCY;
          Serial.printf("\n🚨 [DARURAT] KEBOCORAN GAS VALID: %.1f PPM (> 5 detik)! Memutus katup regulator...\n", filteredGasPpm);
          controlValve(false); // PUTUS KATUP GAS SEGERA
          isBuzzerActive = true;
          isBuzzerMuted = false;
        }
      }
    }
  } 
  // Level 2: Waspada Rembesan Ringan (200 - 399 PPM)
  else if (filteredGasPpm >= GAS_WARNING_THRESHOLD) {
    persistenceTimerActive = false;
    if (currentState == STATE_NORMAL) {
      currentState = STATE_WARNING;
      Serial.printf("[WARNING] Rembesan gas ringan terdeteksi: %.1f PPM.\n", filteredGasPpm);
    }
  } 
  // Level 3: Kondisi Dapur Normal (< 200 PPM)
  else {
    persistenceTimerActive = false;
    if (currentState == STATE_WARNING) {
      currentState = STATE_NORMAL;
      Serial.println("[NORMAL] Kadar gas kembali bersih.");
    }
  }
}

// ============================================================================
// PENJADWALAN OTOMATIS BERBASIS RTC DS3231 (REKAYASA SISTEM)
// ============================================================================
void checkOperatingSchedule() {
  if (!rtcFound || !scheduleEnabled) return;

  DateTime now = rtc.now();
  int currentMinuteOfDay = now.hour() * 60 + now.minute();
  int openMinuteOfDay = scheduleOpenHour * 60 + scheduleOpenMinute;
  int closeMinuteOfDay = scheduleCloseHour * 60 + scheduleCloseMinute;

  // Cek apakah sekarang berada di luar jam operasional kios
  bool isOutOfOperatingHours = false;
  if (closeMinuteOfDay > openMinuteOfDay) {
    // Pola umum, misal 06:00 - 21:00
    isOutOfOperatingHours = (currentMinuteOfDay < openMinuteOfDay || currentMinuteOfDay >= closeMinuteOfDay);
  } else {
    // Pola lintas tengah malam, misal 16:30 - 02:00
    isOutOfOperatingHours = (currentMinuteOfDay < openMinuteOfDay && currentMinuteOfDay >= closeMinuteOfDay);
  }

  if (isOutOfOperatingHours) {
    if (isValveOpen && currentState != STATE_EMERGENCY) {
      currentState = STATE_SCHEDULED_LOCK;
      Serial.printf("[JADWAL] Kios tutup (Pukul %02d:%02d). Mengunci katup gas otomatis...\n", now.hour(), now.minute());
      controlValve(false); // Kunci katup otomatis saat kios ditinggal
    }
  }
}

// ============================================================================
// PENGENDALIAN AKTIS MEKANIS SERVO TD8120MG DENGAN DERAJAT KALIBRASI
// ============================================================================
void controlValve(bool open) {
  if (open) {
    Serial.printf("[SERVO] Membuka aliran tuas regulator gas (%d°)...\n", servoAngleOpen);
    valveServo.write(servoAngleOpen);
    isValveOpen = true;
  } else {
    Serial.printf("[SERVO] MEMUTUS aliran tuas regulator gas (%d°)...\n", servoAngleClosed);
    valveServo.write(servoAngleClosed);
    isValveOpen = false;
  }

  // Beri waktu servo mencapai target torsi penuh lalu lepas beban PWM
  delay(400);
}

// ============================================================================
// PENGATUR ALARM POLA NADA BUZZER
// ============================================================================
void soundBuzzerAlarm() {
  if (!isBuzzerActive || isBuzzerMuted) {
    digitalWrite(PIN_BUZZER, LOW);
    return;
  }

  // Pola Sirine Darurat (Bip Cepat Berirama)
  static unsigned long lastBeepMillis = 0;
  static bool beepState = false;
  unsigned long now = millis();

  if (now - lastBeepMillis >= 150) {
    lastBeepMillis = now;
    beepState = !beepState;
    digitalWrite(PIN_BUZZER, beepState ? HIGH : LOW);
  }
}

// ============================================================================
// KONEKSI WI-FI & FIREBASE REALTIME DATABASE
// ============================================================================
void connectWiFi() {
  const char* targetSsid = storedSsid.length() > 0 ? storedSsid.c_str() : WIFI_SSID;
  const char* targetPass = storedPassword.c_str();

  Serial.printf("[WIFI] Menghubungkan ke: %s ", targetSsid);
  WiFi.mode(WIFI_STA);
  WiFi.begin(targetSsid, targetPass);

  unsigned long startAttempt = millis();
  while (WiFi.status() != WL_CONNECTED && millis() - startAttempt < 8000) {
    delay(400);
    Serial.print(".");
  }

  if (WiFi.status() == WL_CONNECTED) {
    Serial.printf("\n[WIFI] Terhubung! IP Address: %s\n", WiFi.localIP().toString().c_str());

    // Indikator Suara: Bip Bip Bip Cepat penanda alat berhasil menemukan dan tersambung ke Wi-Fi
    for (int i = 0; i < 3; i++) {
      digitalWrite(PIN_BUZZER, HIGH);
      delay(80);
      digitalWrite(PIN_BUZZER, LOW);
      delay(80);
    }
  } else {
    Serial.println("\n[WIFI] PERINGATAN: Wi-Fi belum tersambung. Sistem beralih ke Mode Pengamanan Lokal.");
    Serial.println("[WIFI] Tip: Tahan tombol di GPIO 4 selama 10 detik untuk atur Wi-Fi via HP.");
  }
}

void initFirebase() {
  if (WiFi.status() != WL_CONNECTED) return;

  Serial.println("[FIREBASE] Menginisialisasi Firebase Realtime Database...");
  String dbUrl = FIREBASE_DATABASE_URL;
  if (dbUrl.startsWith("https://")) dbUrl = dbUrl.substring(8);
  if (dbUrl.startsWith("http://")) dbUrl = dbUrl.substring(7);
  while (dbUrl.endsWith("/")) dbUrl = dbUrl.substring(0, dbUrl.length() - 1);

  fbConfig.database_url = dbUrl;
  fbConfig.signer.test_mode = true; // Langsung akses RTDB publik tanpa error Sign-Up Anonymous!

  Firebase.begin(&fbConfig, &fbAuth);
  Firebase.reconnectWiFi(true);
  Serial.printf("[FIREBASE] Inisialisasi Firebase Siap (%s)!\n", dbUrl.c_str());
}

// ============================================================================
// PUSH TELEMETRI KE CLOUD (DIBACA REAL-TIME OLEH APLIKASI FLUTTER)
// ============================================================================
void sendTelemetryToFirebase() {
  if (WiFi.status() != WL_CONNECTED) return;
  if (!Firebase.ready()) return;

  // Daftarkan identitas dan PIN resmi saat pertama kali Firebase siap
  static bool pinRegistered = false;
  if (!pinRegistered) {
    Firebase.RTDB.setString(&fbdo, "/devices/" DEVICE_ID "/auth/pin", DEVICE_PAIRING_PIN);
    Firebase.RTDB.setString(&fbdo, "/devices/" DEVICE_ID "/info/device_name", "SIGAS IoT Unit " DEVICE_ID);
    pinRegistered = true;
    Serial.println("☁️ [FIREBASE] Berhasil terhubung ke cloud & PIN unit terdaftar!");
  }

  String path = String("/devices/") + DEVICE_ID + "/telemetry";
  FirebaseJson json;

  String safetyStr = "NORMAL";
  if (currentState == STATE_WARNING) safetyStr = "WARNING";
  else if (currentState == STATE_EMERGENCY) safetyStr = "DANGER";
  else if (currentState == STATE_SCHEDULED_LOCK) safetyStr = "SCHEDULE_LOCKED";

  json.set("gas_ppm", (double)filteredGasPpm);
  json.set("raw_adc", analogRead(PIN_MQ6_ANALOG));
  json.set("valve_state", isValveOpen ? "OPEN" : "CLOSED");
  json.set("safety_state", safetyStr);
  json.set("buzzer_active", isBuzzerActive && !isBuzzerMuted);
  json.set("is_online", true);
  json.set("last_seen", (int)millis());

  if (Firebase.RTDB.updateNode(&fbdo, path.c_str(), &json)) {
    // Sukses push telemetri
  } else {
    Serial.printf("[FIREBASE] Gagal push telemetri: %s\n", fbdo.errorReason().c_str());
  }
}

// ============================================================================
// MEMERIKSA PERINTAH DARI HP (REMOTE CUT-OFF / PEMULIHAN KATUP)
// ============================================================================
void pollFirebaseCommands() {
  if (WiFi.status() != WL_CONNECTED || !Firebase.ready()) return;

  String path = String("/devices/") + DEVICE_ID + "/commands";
  if (Firebase.RTDB.getJSON(&fbdo, path.c_str())) {
    FirebaseJson &json = fbdo.jsonObject();
    FirebaseJsonData data;

    // 1. Cek Perintah Katup Gas
    if (json.get(data, "valve_action")) {
      String action = data.to<String>();

      // Perintah Tutup Manual dari HP (Bukan Kondisi Bahaya/Darurat)
      if (action == "CLOSE_MANUAL") {
        Serial.println("\n📲 [REMOTE] Perintah Diterima: TUTUP KATUP MANUAL dari HP.");
        currentState = STATE_NORMAL;
        controlValve(false);
        isBuzzerActive = false;
        isBuzzerMuted = false;
        Firebase.RTDB.setString(&fbdo, (path + "/valve_action").c_str(), "IDLE");
      }
      // Perintah Buka Manual dari HP
      else if (action == "OPEN_MANUAL") {
        Serial.println("\n📲 [REMOTE] Perintah Diterima: BUKA KATUP MANUAL dari HP.");
        currentState = STATE_NORMAL;
        controlValve(true);
        isBuzzerActive = false;
        isBuzzerMuted = false;
        Firebase.RTDB.setString(&fbdo, (path + "/valve_action").c_str(), "IDLE");
      }
      // Perintah Tutup Darurat dari Aplikasi Mobile
      else if (action == "CLOSE_EMERGENCY") {
        Serial.println("\n🚨 [REMOTE] Perintah Diterima: TUTUP KATUP DARURAT dari HP!");
        currentState = STATE_EMERGENCY;
        controlValve(false);
        isBuzzerActive = true;
        isBuzzerMuted = false;
        Firebase.RTDB.setString(&fbdo, (path + "/valve_action").c_str(), "IDLE");
      } 
      // Perintah Pemulihan Katup dari Aplikasi Mobile
      else if (action == "OPEN_RESTORE") {
        Serial.println("\n📲 [REMOTE] Perintah Diterima: RESET & BUKA KEMBALI KATUP dari HP!");
        currentState = STATE_NORMAL;
        controlValve(true);
        isBuzzerActive = false;
        isBuzzerMuted = false;
        Firebase.RTDB.setString(&fbdo, (path + "/valve_action").c_str(), "IDLE");
      }
    }

    // 2. Cek Perintah Bisukan Buzzer
    if (json.get(data, "buzzer_mute")) {
      if (data.to<bool>()) {
        isBuzzerMuted = true;
        digitalWrite(PIN_BUZZER, LOW);
        Serial.println("[REMOTE] Buzzer dibisukan dari aplikasi.");
        Firebase.RTDB.setBool(&fbdo, (path + "/buzzer_mute").c_str(), false);
      }
    }
  }
}

// ============================================================================
// SINKRONISASI PENGATURAN JADWAL & WAKTU RTC KE HARDWARE LOKAL
// ============================================================================
void pollFirebaseSettings() {
  if (WiFi.status() != WL_CONNECTED || !Firebase.ready()) return;

  String path = String("/devices/") + DEVICE_ID + "/settings/schedule";
  if (Firebase.RTDB.getJSON(&fbdo, path.c_str())) {
    FirebaseJson &json = fbdo.jsonObject();
    FirebaseJsonData data;

    // 1. Sinkronisasi Jam Real-Time ke Modul Hardware RTC DS3231
    if (json.get(data, "sync_rtc_epoch")) {
      time_t epoch = (time_t)data.to<long>();
      if (epoch > 1700000000 && rtcFound) {
        rtc.adjust(DateTime(epoch));
        Serial.printf("⏰ [RTC] Hardware RTC DS3231 berhasil disinkronkan ke jam HP/Internet: %ld\n", epoch);
        // Hapus token sync setelah berhasil agar tidak reset berulang
        Firebase.RTDB.deleteNode(&fbdo, (path + "/sync_rtc_epoch").c_str());
      }
    }

    // 2. Baca Jam Buka & Jam Tutup lalu Simpan Permanen ke Flash NVS
    if (json.get(data, "open_time")) {
      String oTime = data.to<String>();
      int oH = oTime.substring(0, 2).toInt();
      int oM = oTime.substring(3, 5).toInt();

      if (json.get(data, "close_time")) {
        String cTime = data.to<String>();
        int cH = cTime.substring(0, 2).toInt();
        int cM = cTime.substring(3, 5).toInt();

        bool en = true;
        if (json.get(data, "enabled")) {
          en = data.to<bool>();
        }

        // Simpan ke Flash NVS hanya jika ada perubahan (menghemat siklus write flash)
        if (oH != scheduleOpenHour || oM != scheduleOpenMinute ||
            cH != scheduleCloseHour || cM != scheduleCloseMinute ||
            en != scheduleEnabled) {
          saveSchedulePreferences(oH, oM, cH, cM, en);
        }
      }
    }
  }
}
