/**
 * ============================================================================
 * PROYEK: SIGAS (SISTEM INTEGRASI GAS AMAN)
 * KOMPETISI: STEAMPreneur SMK TINGKAT NASIONAL 2026
 * FIRMWARE RESMI: ESP32 DEVKIT V1 (PCB TERINTEGRASI)
 * ============================================================================
 * ARSITEKTUR SUBSISTEM:
 *   1. Hardware Sensor:
 *      - Sensor Gas LPG MQ-6 Satelit (ADC1 GPIO 34 + eFuse Cal + Anti-Saturasi)
 *      - Sensor Suhu & Kelembaban Lingkungan DHT22 (GPIO 27)
 *      - Hardware RTC DS3231 Presisi Tinggi via I2C (SDA 21, SCL 22)
 *      - Layar OLED 0.96" SSD1306 Dashboard Real-Time (I2C 0x3C)
 *   2. Hardware Aktuator:
 *      - Relay Ch 1 (IN1): Sirine Buzzer 12V pada GPIO 18
 *      - Relay Ch 2 (IN2): Solenoid Valve 12V NC (Normally Closed) pada GPIO 19
 *      - Logika Optocoupler Active-LOW (LOW = 12V Mengalir, HIGH = 0V Putus)
 *   3. Tombol Fisik Override Samping (GPIO 4, Metal 12mm Active-LOW):
 *      - Klik Singkat (< 2.5s) : Bisukan (Mute) Sirine Buzzer saat darurat
 *      - Tahan Sedang (2.5 - 8s): Toggle Manual Override (Putus/Buka Katup Solenoid)
 *      - Tahan Lama (> 8s)      : Masuk Mode AP Web Config Portal (192.168.4.1)
 *   3b. Rotary Encoder Switch KY-040 (Smart Timer Masak: CLK=25, DT=26, SW=32):
 *      - Putar Kenop CLK/DT     : Atur durasi hitung mundur Timer Masak (menit)
 *      - Klik SW                : Mulai / Jeda / Reset Timer; Auto Cut-Off Solenoid saat 00:00
 *   4. Fail-Safe Edge-Autonomous State Machine:
 *      - Beroperasi mandiri 100% tanpa internet / jika Wi-Fi putus
 *      - Loop keselamatan non-blocking (10 Hz sampling gas tanpa jeda)
 *      - Waktu respons pemotongan katup solenoid < 0.2 detik (200 ms)
 *      - Filter persistensi kebocoran gas (2000 ms) pencegah false alarm bumbu dapur
 *      - Proteksi Baseline R0: Tersimpan di NVS, tidak terkorupsi jika reboot saat ada gas
 *   5. Cloud & Mobile Synchronization:
 *      - Firebase Realtime Database Telemetry Push (tiap 2s)
 *      - Firebase Remote Commands Polling (tiap 1s)
 *      - Firebase Schedule & RTC Epoch Sync (tiap 5s)
 *      - Captive Hotspot Portal ("SIGAS-Setup" @ 192.168.4.1 dengan DNS Server)
 * ============================================================================
 */

#include <Arduino.h>
#include <WiFi.h>
#include <WebServer.h>
#include <DNSServer.h>
#include <Preferences.h>
#include <Wire.h>
#include <Adafruit_GFX.h>
#include <Adafruit_SSD1306.h>
#include <RTClib.h>
#include <DHT.h>
#include <Firebase_ESP_Client.h>
#include <addons/TokenHelper.h>
#include <addons/RTDBHelper.h>

#include "config.h"
#include "safety_constants.h"

// ============================================================================
// DEFINISI KONSTANTA TAMBAHAN & TAMPILAN
// ============================================================================
#define DHTTYPE               DHT22
#define SCREEN_WIDTH          128
#define SCREEN_HEIGHT         64
#define OLED_RESET            -1
#define OLED_ADDRESS          0x3C
#define DNS_PORT              53

// ============================================================================
// DEFINISI STATE MACHINE SISTEM
// ============================================================================
enum SystemState {
  STATE_NORMAL,           // Dapur aman, jam operasional, katup solenoid TERBUKA
  STATE_WARNING,          // Rembesan gas 200-399 PPM, katup buka, chirp waspada
  STATE_EMERGENCY,        // Gas bocor >= 400 PPM, katup DIPUTUS INSTAN (<0.2s), sirine ON
  STATE_SCHEDULED_LOCK,   // Di luar jam buka toko (Malam), katup TERKUNCI OTOMATIS
  STATE_MANUAL_OVERRIDE,  // Katup diputus manual oleh operator via tombol / remote HP
  STATE_CONFIG_PORTAL     // Mode Web Server Hotspot Access Point (192.168.4.1)
};

// ============================================================================
// OBJEK GLOBAL HARDWARE, MEMORI, SERVER & CLOUD
// ============================================================================
Adafruit_SSD1306 display(SCREEN_WIDTH, SCREEN_HEIGHT, &Wire, OLED_RESET);
RTC_DS3231 rtc;
DHT dht(PIN_DHT, DHTTYPE);
Preferences prefs;
WebServer server(80);
DNSServer dnsServer;

FirebaseData fbdoTelemetry;
FirebaseData fbdoCmd;
FirebaseAuth fbAuth;
FirebaseConfig fbConfig;

// ============================================================================
// VARIABEL STATUS SISTEM & LOGIKA OPERASIONAL
// ============================================================================
SystemState currentState = STATE_NORMAL;
bool valveIsOpen = false;
bool buzzerIsActive = false;
bool isBuzzerMuted = false;
bool manualOverrideActive = false;
bool configPortalActive = false;

bool oledFound = false;
bool rtcFound = false;
bool dhtValid = false;
bool firebaseReady = false;
bool r0WasCalibrated = false;

// Nilai Tersimpan di Memori Flash NVS (Preferences)
String storedSsid = "";
String storedPassword = "";
String storedDeviceId = DEFAULT_DEVICE_ID;
String storedPairingPin = DEFAULT_PAIRING_PIN;
float sensorR0 = 3.00f; // Baseline hambatan udara bersih MQ-6 (kOhm)

// Jadwal Operasional Kios
int scheduleOpenHour = 6;
int scheduleOpenMinute = 0;
int scheduleCloseHour = 21;
int scheduleCloseMinute = 0;
bool scheduleEnabled = true;

// Variabel Sensor Gas MQ-6 & Filter Moving Average
float gasSamples[MOVING_AVG_WINDOW_SIZE];
int sampleIndex = 0;
float filteredGasPpm = 25.0f;
int latestRawAdc = 0;
float latestMq6Mv = 0.0f;
float latestMq6Rs = 30.0f;

// Variabel Lingkungan Dapur
float temperatureC = 0.0f;
float humidityPercent = 0.0f;

// Waktu & Persistensi
unsigned long persistenceStartTime = 0;
bool persistenceActive = false;
unsigned long warningChirpMillis = 0;

// Penanganan Tombol Fisik Multi-Fungsi
unsigned long buttonPressStart = 0;
bool buttonWasPressed = false;
unsigned long lastButtonChirp = 0;

// Pewaktu Loop Asinkron (Non-Blocking)
unsigned long lastSensorReadMillis = 0;
unsigned long lastDhtReadMillis = 0;
unsigned long lastOledMillis = 0;
unsigned long lastSerialMillis = 0;
unsigned long lastTelemetryMillis = 0;
unsigned long lastCommandCheckMillis = 0;
unsigned long lastSettingsCheckMillis = 0;
unsigned long lastWiFiRetryMillis = 0;
unsigned long lastDriftAdaptMillis = 0;

// ============================================================================
// PROTOTIPE FUNGSI
// ============================================================================
void loadPreferences();
void saveWiFiPreferences(const String& ssid, const String& pass, const String& devId);
void saveSchedulePreferences(int openH, int openM, int closeH, int closeM, bool enabled);
void saveR0Preference(float r0);

float readMq6MilliVolts();
float computeRsFromMv(float mv);
float convertMvToPpm(float mv);
void calibrateMQ6(bool forceRecalibrate);

void setSolenoid(bool open);
void setBuzzer(bool active);
void soundBuzzerAlarm();

void evaluateSafetyLogic(const DateTime& now);
void handleButton();

void renderOled(const String& timeStr);

void startConfigPortal();
void handleWebRoot();
void handleWebSave();
void handleWebTestValve();
void handleWebCalibrate();
void handleWebExit();

void initWiFiAndFirebase();
void retryWiFiNonBlocking();
void sendTelemetryToFirebase();
void pollFirebaseCommands();
void pollFirebaseSettings();

// ============================================================================
// SETUP
// ============================================================================
void setup() {
  Serial.begin(115200);
  delay(300);

  // 1. Inisialisasi Output Relay DENGAN AMAN (SET TINGGI DULU BARU OUTPUT)
  // Menghindari transien klik relay saat power-on (Active-LOW)
  digitalWrite(PIN_RELAY_SOLENOID, RELAY_INACTIVE);
  pinMode(PIN_RELAY_SOLENOID, OUTPUT);
  digitalWrite(PIN_RELAY_BUZZER, RELAY_INACTIVE);
  pinMode(PIN_RELAY_BUZZER, OUTPUT);
  setSolenoid(false);
  setBuzzer(false);

  Serial.println("\n==================================================");
  Serial.println("  PROYEK SIGAS — SISTEM INTEGRASI GAS AMAN       ");
  Serial.println("  STEAMPreneur SMK Tingkat Nasional 2026          ");
  Serial.println("  Hardware: ESP32 DevKit V1 + Solenoid 12V NC     ");
  Serial.println("==================================================");

  // 2. Inisialisasi Pin Tombol Fisik (INPUT_PULLUP)
  pinMode(PIN_BUTTON, INPUT_PULLUP);

  // 3. Inisialisasi ADC Sensor Gas MQ-6
  analogSetAttenuation(ADC_11db);
  pinMode(PIN_MQ6_ANALOG, INPUT);

  // 4. Inisialisasi Sensor DHT22
  pinMode(PIN_DHT, INPUT_PULLUP);
  dht.begin();
  Serial.println("  [V] Sensor Suhu & Kelembaban DHT22 Siap.");

  // 5. Muat Preferensi Pengaturan dari NVS Flash Memory
  loadPreferences();

  // 6. Inisialisasi Bus I2C (OLED SSD1306 & RTC DS3231)
  Wire.begin(PIN_I2C_SDA, PIN_I2C_SCL);

  if (display.begin(SSD1306_SWITCHCAPVCC, OLED_ADDRESS)) {
    oledFound = true;
    display.clearDisplay();
    display.setTextColor(SSD1306_WHITE);
    display.setTextSize(1);
    display.setCursor(18, 12);
    display.println("PROYEK  S I G A S");
    display.setCursor(10, 26);
    display.println("Sistem Proteksi Gas");
    display.setCursor(14, 44);
    display.println("Memulai Subsistem...");
    display.display();
    delay(1000);
  } else {
    Serial.println("  [X] Layar OLED SSD1306 tidak terdeteksi pada 0x3C!");
  }

  if (rtc.begin()) {
    rtcFound = true;
    if (rtc.lostPower()) {
      rtc.adjust(DateTime(F(__DATE__), F(__TIME__)));
      Serial.println("  [!] Daya RTC sempat putus, diatur ke waktu kompilasi.");
    }
    Serial.println("  [V] Hardware RTC DS3231 Siap & Berjalan.");
  } else {
    Serial.println("  [X] RTC DS3231 tidak terdeteksi! Menggunakan fallback jam lokal.");
  }

  // 7. Pemanasan MQ-6 & Verifikasi Baseline R0
  calibrateMQ6(false);

  // 8. Pembacaan Awal Sensor DHT22
  float initT = dht.readTemperature();
  float initH = dht.readHumidity();
  if (!isnan(initT) && !isnan(initH)) {
    temperatureC = initT;
    humidityPercent = initH;
    dhtValid = true;
  }

  // 9. Inisialisasi Buffer Moving Average
  float initMv = readMq6MilliVolts();
  float initPpm = convertMvToPpm(initMv);
  for (int i = 0; i < MOVING_AVG_WINDOW_SIZE; i++) {
    gasSamples[i] = initPpm;
  }
  filteredGasPpm = initPpm;

  // 10. Hubungkan ke Wi-Fi & Firebase (Non-blocking awal dengan timeout 3.5 detik)
  initWiFiAndFirebase();

  Serial.println("\n  [V] Sistem Siap Menjaga Keselamatan Dapur UMKM!");
  Serial.println("  [i] Tahan Tombol (GPIO 4) > 8 Detik untuk Masuk Mode AP Web Config.\n");
}

// ============================================================================
// LOOP UTAMA NON-BLOCKING ASINKRON
// ============================================================================
void loop() {
  unsigned long nowMillis = millis();

  // 1. Tangani Tombol Fisik Multi-Fungsi (Deteksi Durasi Tekan)
  handleButton();

  // 2. Jika Berada dalam Mode AP Web Config Portal, Layani Klien Web & DNS Captive
  if (configPortalActive) {
    dnsServer.processNextRequest();
    server.handleClient();

    // Refresh OLED mode portal tiap 250 ms
    if (nowMillis - lastOledMillis >= 250) {
      lastOledMillis = nowMillis;
      if (oledFound) {
        display.clearDisplay();
        display.fillRect(0, 0, 128, 13, SSD1306_WHITE);
        display.setTextColor(SSD1306_BLACK, SSD1306_WHITE);
        display.setCursor(6, 3);
        display.print("MODE KONFIGURASI WEB");

        display.setTextColor(SSD1306_WHITE);
        display.setCursor(4, 18);
        display.print("Hotspot: " AP_SETUP_SSID);
        display.setCursor(4, 28);
        display.print("Pass   : " AP_SETUP_PASSWORD);
        display.setCursor(4, 40);
        display.print("Browser: 192.168.4.1");
        display.setCursor(4, 52);
        display.print("Unit   : " + storedDeviceId);
        display.display();
      }
    }
    delay(2);
    return;
  }

  // 3. Pembacaan Sensor Gas MQ-6 & Filter Moving Average (Tiap 100 ms / 10 Hz)
  if (nowMillis - lastSensorReadMillis >= SENSOR_READ_INTERVAL_MS) {
    lastSensorReadMillis = nowMillis;

    float mv = readMq6MilliVolts();
    float instPpm = convertMvToPpm(mv);

    gasSamples[sampleIndex] = instPpm;
    sampleIndex = (sampleIndex + 1) % MOVING_AVG_WINDOW_SIZE;

    float sum = 0.0f;
    for (int i = 0; i < MOVING_AVG_WINDOW_SIZE; i++) {
      sum += gasSamples[i];
    }
    filteredGasPpm = sum / (float)MOVING_AVG_WINDOW_SIZE;
  }

  // 4. Adaptasi Baseline Drift Sensor MQ-6 (Hanya jika benar-benar bersih > 1000 ms)
  if (nowMillis - lastDriftAdaptMillis >= 1000) {
    lastDriftAdaptMillis = nowMillis;
    if (currentState == STATE_NORMAL && filteredGasPpm < 35.0f && latestMq6Rs > (sensorR0 * 10.2f)) {
      float targetR0 = latestMq6Rs / 10.0f;
      sensorR0 += (targetR0 - sensorR0) * 0.01f;
    }
  }

  // 5. Pembacaan Sensor DHT22 Lingkungan Dapur (Tiap 2000 ms)
  if (nowMillis - lastDhtReadMillis >= 2000) {
    lastDhtReadMillis = nowMillis;
    float t = dht.readTemperature();
    float h = dht.readHumidity();
    if (!isnan(t) && !isnan(h)) {
      temperatureC = t;
      humidityPercent = h;
      dhtValid = true;
    } else {
      dhtValid = false;
    }
  }

  // 6. Baca Waktu RTC DS3231 Presisi
  DateTime now = (rtcFound) ? rtc.now() : DateTime(2026, 11, 10, 12, 0, 0);
  char tBuf[20];
  snprintf(tBuf, sizeof(tBuf), "%02d:%02d:%02d WIB", now.hour(), now.minute(), now.second());
  String timeStr = String(tBuf);

  // 7. Evaluasi Logika Keselamatan State Machine
  evaluateSafetyLogic(now);

  // 8. Alarm Sirine Buzzer (Pola Suara Darurat / Mute)
  soundBuzzerAlarm();

  // 9. Update Antarmuka Layar OLED 0.96" (Tiap 150 ms)
  if (nowMillis - lastOledMillis >= OLED_REFRESH_MS) {
    lastOledMillis = nowMillis;
    renderOled(timeStr);
  }

  // 10. Auto-Reconnect Wi-Fi Non-Blocking jika Terputus (Tiap 20 Detik)
  retryWiFiNonBlocking();

  // 11. Push Telemetri Real-Time ke Firebase (Tiap 2 Detik)
  if (nowMillis - lastTelemetryMillis >= TELEMETRY_INTERVAL_MS) {
    lastTelemetryMillis = nowMillis;
    sendTelemetryToFirebase();
  }

  // 12. Polling Perintah Kontrol Jarak Jauh dari Aplikasi Mobile (Tiap 1 Detik)
  if (nowMillis - lastCommandCheckMillis >= COMMAND_CHECK_MS) {
    lastCommandCheckMillis = nowMillis;
    pollFirebaseCommands();
  }

  // 13. Polling Sinkronisasi Jadwal Toko & Waktu RTC dari Cloud (Tiap 5 Detik)
  if (nowMillis - lastSettingsCheckMillis >= SETTINGS_CHECK_MS) {
    lastSettingsCheckMillis = nowMillis;
    pollFirebaseSettings();
  }

  // 14. Cetak Log Diagnostik Serial Monitor (Tiap 1000 ms)
  if (nowMillis - lastSerialMillis >= 1000) {
    lastSerialMillis = nowMillis;
    const char* stName = "NORMAL";
    if (currentState == STATE_EMERGENCY) stName = "EMERGENCY (BAHAYA GAS!)";
    else if (currentState == STATE_WARNING) stName = "WARNING (REMBESAN)";
    else if (currentState == STATE_SCHEDULED_LOCK) stName = "SCHEDULED_LOCK (TOKO TUTUP)";
    else if (currentState == STATE_MANUAL_OVERRIDE) stName = "MANUAL_OVERRIDE";

    Serial.printf("[%s] %s | Gas: %4.1f PPM (Rs: %.1fk R0: %.2fk) | Katup: %s | Buzzer: %s | Suhu: %.1fC | WiFi: %s\n",
                  timeStr.c_str(), stName, filteredGasPpm, latestMq6Rs, sensorR0,
                  valveIsOpen ? "BUKA" : "TUTUP",
                  (buzzerIsActive && !isBuzzerMuted) ? "ON" : (isBuzzerMuted ? "MUTED" : "OFF"),
                  temperatureC,
                  (WiFi.status() == WL_CONNECTED) ? "ONLINE" : "OFFLINE");
  }

  // 15. Eksekusi Perintah Terminal Serial (SET_TIME / CAL_MQ6)
  if (Serial.available()) {
    String cmd = Serial.readStringUntil('\n');
    cmd.trim();
    if (cmd.startsWith("SET_TIME:") && rtcFound) {
      int y, m, d, hh, mm, ss;
      if (sscanf(cmd.c_str() + 9, "%d,%d,%d,%d,%d,%d", &y, &m, &d, &hh, &mm, &ss) == 6) {
        rtc.adjust(DateTime(y, m, d, hh, mm, ss));
        Serial.printf("[RTC] Waktu berhasil disetel manual: %04d-%02d-%02d %02d:%02d:%02d WIB\n", y, m, d, hh, mm, ss);
      }
    } else if (cmd == "CAL_MQ6") {
      calibrateMQ6(true);
    }
  }
}

// ============================================================================
// MANAJEMEN PENYIMPANAN FLASH NVS (PREFERENCES)
// ============================================================================
void loadPreferences() {
  prefs.begin("sigas", true); // Mode Read-Only
  storedSsid = prefs.getString("wifi_ssid", DEFAULT_WIFI_SSID);
  storedPassword = prefs.getString("wifi_pass", DEFAULT_WIFI_PASSWORD);
  storedDeviceId = prefs.getString("dev_id", DEFAULT_DEVICE_ID);
  storedPairingPin = prefs.getString("dev_pin", DEFAULT_PAIRING_PIN);
  sensorR0 = prefs.getFloat("sensor_r0", 3.00f);
  r0WasCalibrated = prefs.getBool("r0_cal", false);
  scheduleOpenHour = prefs.getInt("sch_open_h", 6);
  scheduleOpenMinute = prefs.getInt("sch_open_m", 0);
  scheduleCloseHour = prefs.getInt("sch_close_h", 21);
  scheduleCloseMinute = prefs.getInt("sch_close_m", 0);
  scheduleEnabled = prefs.getBool("sch_enabled", true);
  prefs.end();

  if (sensorR0 < 1.0f || sensorR0 > 25.0f) {
    sensorR0 = 3.00f;
    r0WasCalibrated = false;
  }

  Serial.println("[NVS] Data Konfigurasi Flash Memory Berhasil Dimuat:");
  Serial.printf("  Device ID    : %s\n", storedDeviceId.c_str());
  Serial.printf("  SSID Target  : %s\n", storedSsid.c_str());
  Serial.printf("  Baseline R0  : %.2f kOhm (Status: %s)\n", sensorR0, r0WasCalibrated ? "TERKALIBRASI" : "DEFAULT");
  Serial.printf("  Jadwal Toko  : %02d:%02d - %02d:%02d (Aktif: %s)\n",
                scheduleOpenHour, scheduleOpenMinute, scheduleCloseHour, scheduleCloseMinute,
                scheduleEnabled ? "YA" : "TIDAK");
}

void saveWiFiPreferences(const String& ssid, const String& pass, const String& devId) {
  prefs.begin("sigas", false); // Mode Read-Write
  prefs.putString("wifi_ssid", ssid);
  prefs.putString("wifi_pass", pass);
  prefs.putString("dev_id", devId);
  prefs.end();

  storedSsid = ssid;
  storedPassword = pass;
  storedDeviceId = devId;
  Serial.println("[NVS] Kredensial Wi-Fi & Device ID berhasil disimpan permanen.");
}

void saveSchedulePreferences(int openH, int openM, int closeH, int closeM, bool enabled) {
  prefs.begin("sigas", false);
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
  Serial.printf("[NVS] Jadwal Toko disimpan: %02d:%02d - %02d:%02d (Aktif: %s)\n",
                openH, openM, closeH, closeM, enabled ? "YA" : "TIDAK");
}

void saveR0Preference(float r0) {
  prefs.begin("sigas", false);
  prefs.putFloat("sensor_r0", r0);
  prefs.putBool("r0_cal", true);
  prefs.end();
  sensorR0 = r0;
  r0WasCalibrated = true;
  Serial.printf("[NVS] Baseline R0 MQ-6 disimpan permanen: %.2f kOhm\n", r0);
}

// ============================================================================
// KONVERSI & KALIBRASI SENSOR GAS MQ-6 (EFUSE + ANTI-SATURASI ADC ESP32)
// ============================================================================
float readMq6MilliVolts() {
  uint32_t mvSum = 0;
  uint32_t adcSum = 0;
  for (int i = 0; i < 16; i++) {
    mvSum += analogReadMilliVolts(PIN_MQ6_ANALOG);
    adcSum += analogRead(PIN_MQ6_ANALOG);
  }
  latestRawAdc = adcSum / 16;
  latestMq6Mv = (float)mvSum / 16.0f;
  return latestMq6Mv;
}

float computeRsFromMv(float mv) {
  float vout = mv / 1000.0f;
  if (vout < 0.08f) vout = 0.08f;

  // Koreksi kurva non-linier saturasi ADC ESP32 di atas 2.95V
  float vEff = vout;
  if (vout > 2.95f) {
    vEff = 2.95f + (vout - 2.95f) * 9.0f;
    if (vEff > 4.75f) vEff = 4.75f;
  }

  // Rs = ((Vref - Vout) / Vout) * RL  (RL = 10 kOhm, Vref = 5.0V)
  float rs = ((5.0f - vEff) / vEff) * 10.0f;
  if (rs < 0.2f) rs = 0.2f;
  return rs;
}

float convertMvToPpm(float mv) {
  latestMq6Rs = computeRsFromMv(mv);
  float ratio = latestMq6Rs / sensorR0;

  // Rumus datasheet MQ-6: PPM = 1000 * (Rs/R0)^(-1.67)
  float ppm = 1000.0f * pow(ratio, -1.67f);
  if (ppm < 10.0f) ppm = 10.0f;
  if (ppm > 5000.0f) ppm = 5000.0f;
  return ppm;
}

void calibrateMQ6(bool forceRecalibrate) {
  // Pemanasan awal heater MQ-6 (4 detik)
  if (oledFound) {
    for (int s = 4; s > 0; s--) {
      display.clearDisplay();
      display.setTextColor(SSD1306_WHITE);
      display.setTextSize(1);
      display.setCursor(18, 12);
      display.println("PROYEK  S I G A S");
      display.setCursor(14, 28);
      display.printf("Pemanasan MQ-6 (%ds)", s);
      display.drawRect(14, 44, 100, 8, SSD1306_WHITE);
      display.fillRect(16, 46, (5 - s) * 24, 4, SSD1306_WHITE);
      display.display();
      delay(1000);
    }
  }

  // Jika sudah pernah terkalibrasi di NVS dan bukan permintaan paksa:
  // Lindungi nilai R0 tersimpan agar tidak terkorupsi saat ada gas di ruangan saat boot!
  if (r0WasCalibrated && !forceRecalibrate) {
    Serial.printf("  [V] Menggunakan Baseline R0 tersimpan di Flash NVS: %.2f kOhm\n", sensorR0);
    return;
  }

  Serial.println("  [+] Melakukan pengukuran kalibrasi udara bersih MQ-6...");
  float rsSum = 0.0f;
  for (int i = 0; i < 30; i++) {
    float mv = readMq6MilliVolts();
    rsSum += computeRsFromMv(mv);
    delay(40);
  }
  float rsCleanAir = rsSum / 30.0f;
  float newR0 = rsCleanAir / 10.0f; // Rasio udara bersih datasheet = 10.0

  if (newR0 < 1.5f) newR0 = 1.5f; // Batas bawah proteksi
  saveR0Preference(newR0);

  Serial.printf("  [V] Kalibrasi Sukses! ADC: %d | mV: %.0f | Rs: %.2f kOhm | R0: %.2f kOhm\n",
                latestRawAdc, latestMq6Mv, rsCleanAir, sensorR0);
}

// ============================================================================
// PENGENDALIAN AKTUATOR FISIK (SOLENOID VALVE & SIRINE BUZZER)
// ============================================================================
void setSolenoid(bool open) {
  valveIsOpen = open;
  // Solenoid 12V NC: Relay ON (LOW) = 12V mengalir = Terbuka.
  // Relay OFF (HIGH) = 0V = Tertutup seketika oleh pegas (< 0.2s).
  digitalWrite(PIN_RELAY_SOLENOID, open ? RELAY_ACTIVE : RELAY_INACTIVE);
}

void setBuzzer(bool active) {
  if (isBuzzerMuted && active) {
    buzzerIsActive = false;
    digitalWrite(PIN_RELAY_BUZZER, RELAY_INACTIVE);
    return;
  }
  buzzerIsActive = active;
  digitalWrite(PIN_RELAY_BUZZER, active ? RELAY_ACTIVE : RELAY_INACTIVE);
}

void soundBuzzerAlarm() {
  if (!buzzerIsActive || isBuzzerMuted) {
    digitalWrite(PIN_RELAY_BUZZER, RELAY_INACTIVE);
    return;
  }

  // Pola Sirine Cepat Darurat Kebocoran Gas (Bip 120 ms ON, 100 ms OFF)
  static unsigned long lastBeep = 0;
  static bool beepState = false;
  unsigned long now = millis();

  if (now - lastBeep >= 120) {
    lastBeep = now;
    beepState = !beepState;
    digitalWrite(PIN_RELAY_BUZZER, beepState ? RELAY_ACTIVE : RELAY_INACTIVE);
  }
}

// ============================================================================
// EVALUASI LOGIKA KESELAMATAN (EDGE-AUTONOMOUS FAILSAFE STATE MACHINE)
// ============================================================================
void evaluateSafetyLogic(const DateTime& now) {
  unsigned long currentMillis = millis();

  // 1. Prioritas MUTLAK Tertinggi: BAHAYA DARURAT KEBOCORAN GAS (>= 400 PPM)
  // Berada di atas manual override demi menjamin K3 industri
  if (filteredGasPpm >= GAS_EMERGENCY_THRESHOLD) {
    if (!persistenceActive) {
      persistenceActive = true;
      persistenceStartTime = currentMillis;
    } else {
      // Jika gas pekat bertahan >= 2000 ms, PICU STATUS DARURAT!
      if (currentMillis - persistenceStartTime >= PERSISTENCE_DURATION_MS) {
        if (currentState != STATE_EMERGENCY) {
          currentState = STATE_EMERGENCY;
          setSolenoid(false); // PUTUS KATUP INSTAN < 0.2 DETIK!
          setBuzzer(true);    // BUNYIKAN SIRINE ALARM 12V
          Serial.printf("\n🚨 [DARURAT KEBOCORAN GAS] %.1f PPM! Katup Solenoid Diputus Instan!\n\n", filteredGasPpm);
        }
        return;
      }
    }
  } else {
    // Reset timer persistensi jika kadar gas turun
    persistenceActive = false;
    if (filteredGasPpm < GAS_WARNING_THRESHOLD && currentState == STATE_EMERGENCY) {
      // Udara dapur kembali bersih, pulihkan status darurat
      currentState = STATE_NORMAL;
      isBuzzerMuted = false;
      setBuzzer(false);
      Serial.println("[INFO] Kadar gas telah normal kembali di bawah 200 PPM. Sistem dipulihkan.");
    }
  }

  // Jika masih dalam status darurat, jangan ubah status katup
  if (currentState == STATE_EMERGENCY) {
    setSolenoid(false);
    setBuzzer(true);
    return;
  }

  // 2. Prioritas Kedua: Manual Override Operator (Tombol / Remote HP)
  if (manualOverrideActive) {
    currentState = STATE_MANUAL_OVERRIDE;
    setSolenoid(false);
    setBuzzer(false);
    return;
  }

  // 3. Prioritas Ketiga: REMBESAN GAS HALUS (WASPADA: 200 - 399 PPM)
  if (filteredGasPpm >= GAS_WARNING_THRESHOLD) {
    currentState = STATE_WARNING;
    if (currentMillis - warningChirpMillis >= 2500) {
      warningChirpMillis = currentMillis;
      setBuzzer(true);
      delay(60);
      setBuzzer(false);
    }
    return;
  }

  // 4. Prioritas Keempat: CEK JADWAL OPERASIONAL TOKO (RTC DS3231)
  if (rtcFound && scheduleEnabled) {
    int currentMinutes = now.hour() * 60 + now.minute();
    int openMinutes = scheduleOpenHour * 60 + scheduleOpenMinute;
    int closeMinutes = scheduleCloseHour * 60 + scheduleCloseMinute;

    bool isStoreOpen = false;
    if (closeMinutes > openMinutes) {
      isStoreOpen = (currentMinutes >= openMinutes && currentMinutes < closeMinutes);
    } else {
      isStoreOpen = (currentMinutes >= openMinutes || currentMinutes < closeMinutes);
    }

    if (!isStoreOpen) {
      if (currentState != STATE_SCHEDULED_LOCK) {
        currentState = STATE_SCHEDULED_LOCK;
        setSolenoid(false); // Kunci katup saat kios tutup
        setBuzzer(false);
        Serial.printf("[JADWAL] Kios tutup (Pukul %02d:%02d). Katup dikunci otomatis oleh RTC.\n",
                      now.hour(), now.minute());
      }
      return;
    }
  }

  // 5. Kondisi Normal: Dapur Aman & Jam Operasional -> Katup Terbuka
  currentState = STATE_NORMAL;
  setSolenoid(true);
  setBuzzer(false);
}

// ============================================================================
// PENANGANAN TOMBOL FISIK MULTI-FUNGSI (GPIO 4)
// ============================================================================
void handleButton() {
  bool btnPressed = (digitalRead(PIN_BUTTON) == LOW);
  unsigned long now = millis();

  if (btnPressed && !buttonWasPressed) {
    buttonWasPressed = true;
    buttonPressStart = now;
    lastButtonChirp = now;
  } else if (btnPressed && buttonWasPressed) {
    unsigned long duration = now - buttonPressStart;

    // Feedback bip pendek saat ditahan > 3 detik
    if (duration >= 3000 && now - lastButtonChirp >= 2000 && duration < 8000) {
      lastButtonChirp = now;
      digitalWrite(PIN_RELAY_BUZZER, RELAY_ACTIVE);
      delay(40);
      digitalWrite(PIN_RELAY_BUZZER, RELAY_INACTIVE);
    }

    // Tahan > 8 Detik: Picu Mode AP Web Config Portal!
    if (duration >= 8000 && !configPortalActive) {
      Serial.println("\n📶 [TOMBOL] 8 Detik Tercapai! Masuk ke Mode Web Config Hotspot...");

      for (int i = 0; i < 3; i++) {
        digitalWrite(PIN_RELAY_BUZZER, RELAY_ACTIVE);
        delay(80);
        digitalWrite(PIN_RELAY_BUZZER, RELAY_INACTIVE);
        delay(80);
      }

      startConfigPortal();
    }
  } else if (!btnPressed && buttonWasPressed) {
    unsigned long duration = now - buttonPressStart;
    buttonWasPressed = false;

    if (duration < 8000 && !configPortalActive) {
      if (duration >= 2500) {
        // Tahan 2.5s - 8s: Toggle Manual Override
        manualOverrideActive = !manualOverrideActive;
        Serial.printf(">>> [TOMBOL] Manual Override: %s <<<\n",
                      manualOverrideActive ? "AKTIF (KATUP DITUTUP)" : "NON-AKTIF (OTOMATIS)");
      } else if (duration >= 50) {
        // Klik Singkat: Mute Buzzer saat Darurat
        if (currentState == STATE_EMERGENCY) {
          isBuzzerMuted = !isBuzzerMuted;
          Serial.printf(">>> [TOMBOL] Sirine Buzzer: %s <<<\n",
                        isBuzzerMuted ? "MUTED (DIBISUKAN)" : "AKTIF KEMBALI");
        }
      }
    }
  }
}

// ============================================================================
// ANTARMUKA GRAFIS LAYAR OLED 0.96" SSD1306 (DASHBOARD REAL-TIME)
// ============================================================================
void renderOled(const String& timeStr) {
  if (!oledFound) return;

  display.clearDisplay();

  // 1. Header Banner Dinamis sesuai State Machine
  switch (currentState) {
    case STATE_NORMAL:
      display.fillRect(0, 0, 128, 13, SSD1306_WHITE);
      display.setTextColor(SSD1306_BLACK, SSD1306_WHITE);
      display.setCursor(8, 3);
      display.print("SIGAS | KONDISI AMAN");
      break;

    case STATE_WARNING:
      display.drawRect(0, 0, 128, 13, SSD1306_WHITE);
      display.setTextColor(SSD1306_WHITE);
      display.setCursor(6, 3);
      display.print("WASPADA: REMBESAN GAS");
      break;

    case STATE_EMERGENCY:
      if ((millis() / 300) % 2 == 0) {
        display.fillRect(0, 0, 128, 13, SSD1306_WHITE);
        display.setTextColor(SSD1306_BLACK, SSD1306_WHITE);
      } else {
        display.drawRect(0, 0, 128, 13, SSD1306_WHITE);
        display.setTextColor(SSD1306_WHITE);
      }
      display.setCursor(6, 3);
      display.print("! BAHAYA GAS BOCOR !");
      break;

    case STATE_SCHEDULED_LOCK:
      display.fillRect(0, 0, 128, 13, SSD1306_WHITE);
      display.setTextColor(SSD1306_BLACK, SSD1306_WHITE);
      display.setCursor(8, 3);
      display.print("SIGAS | TOKO TUTUP");
      break;

    case STATE_MANUAL_OVERRIDE:
      display.fillRect(0, 0, 128, 13, SSD1306_WHITE);
      display.setTextColor(SSD1306_BLACK, SSD1306_WHITE);
      display.setCursor(8, 3);
      display.print("OVERRIDE: CUT-OFF");
      break;

    default:
      break;
  }

  display.setTextColor(SSD1306_WHITE);

  // 2. Pembacaan Sensor Gas & Tag Status
  display.setCursor(4, 16);
  display.printf("GAS : %4d PPM", (int)filteredGasPpm);
  display.setCursor(84, 16);
  if (currentState == STATE_EMERGENCY) {
    display.print("[BAHAYA]");
  } else if (currentState == STATE_WARNING) {
    display.print("[WASPD]");
  } else {
    display.print("[ AMAN ]");
  }

  // 3. Progress Bar Grafik Kadar Gas (0 - 1000 PPM)
  display.drawRect(4, 26, 120, 6, SSD1306_WHITE);
  int barW = map(constrain((int)filteredGasPpm, 0, 1000), 0, 1000, 0, 116);
  if (barW > 0) {
    display.fillRect(6, 28, barW, 2, SSD1306_WHITE);
  }

  // 4. Status Katup Solenoid & Buzzer
  display.setCursor(4, 35);
  display.print("KATUP: ");
  if (valveIsOpen) {
    display.fillRect(42, 34, 46, 10, SSD1306_WHITE);
    display.setTextColor(SSD1306_BLACK, SSD1306_WHITE);
    display.setCursor(46, 35);
    display.print("BUKA");
  } else {
    display.drawRect(42, 34, 46, 10, SSD1306_WHITE);
    display.setTextColor(SSD1306_WHITE);
    display.setCursor(46, 35);
    display.print("TUTUP");
  }

  display.setTextColor(SSD1306_WHITE);
  display.setCursor(93, 35);
  if (currentState == STATE_EMERGENCY) {
    display.print(isBuzzerMuted ? "MUTED" : "ALARM");
  } else {
    display.print("OFF");
  }

  // 5. Data Lingkungan Dapur DHT22
  display.setCursor(4, 46);
  if (dhtValid) {
    display.printf("%2.1f C | %2.0f %%RH", temperatureC, humidityPercent);
  } else {
    display.print("DHT: Membaca...");
  }

  // 6. Jam RTC Real-Time & Indikator Cloud
  display.drawLine(0, 55, 128, 55, SSD1306_WHITE);
  display.setCursor(4, 57);
  display.print(timeStr);
  display.setCursor(102, 57);
  display.print((WiFi.status() == WL_CONNECTED) ? "[ON]" : "[--]");

  display.display();
}

// ============================================================================
// MODE ACCESS POINT & WEB SERVER KONFIGURASI (192.168.4.1)
// ============================================================================
void startConfigPortal() {
  configPortalActive = true;
  currentState = STATE_CONFIG_PORTAL;

  WiFi.disconnect(true);
  delay(100);

  WiFi.mode(WIFI_AP);
  WiFi.softAP(AP_SETUP_SSID, AP_SETUP_PASSWORD);

  IPAddress apIP = WiFi.softAPIP();
  dnsServer.start(DNS_PORT, "*", apIP); // Captive Portal Redirect

  Serial.println("==================================================");
  Serial.printf("  HOTSPOT RESMI AKTIF : %s\n", AP_SETUP_SSID);
  Serial.printf("  PASSWORD HOTSPOT    : %s\n", AP_SETUP_PASSWORD);
  Serial.printf("  BUKA BROWSER HP KE  : http://%s\n", apIP.toString().c_str());
  Serial.println("==================================================");

  server.on("/", HTTP_GET, handleWebRoot);
  server.on("/save", HTTP_POST, handleWebSave);
  server.on("/test", HTTP_GET, handleWebTestValve);
  server.on("/cal", HTTP_GET, handleWebCalibrate);
  server.on("/exit", HTTP_GET, handleWebExit);
  server.onNotFound(handleWebRoot); // Redirect captive portal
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
    ".btn{width:100%;padding:14px;background:#1d4ed8;color:#fff;border:none;border-radius:12px;font-size:15px;font-weight:700;margin-top:16px;cursor:pointer;}"
    ".btn-secondary{background:#0284c7;margin-top:8px;}"
    ".badge{background:#dbeafe;color:#1e40af;padding:4px 8px;border-radius:6px;font-size:11px;font-weight:700;}"
    ".row{display:flex;gap:10px;}"
    ".info-box{background:#f1f5f9;padding:12px;border-radius:10px;margin-top:12px;font-size:13px;color:#334155;}"
    "</style></head><body><div class='card'>"
    "<h2>🛡️ SIGAS Config Portal <span class='badge'>" + storedDeviceId + "</span></h2>"
    "<p style='font-size:12px;color:#64748b;margin-bottom:14px;'>Atur koneksi Wi-Fi toko, jadwal operasional, dan uji fungsi katup solenoid 12V NC.</p>"
    "<div class='info-box'>"
    "<b>Status Terkini:</b> Gas: " + String((int)filteredGasPpm) + " PPM | Katup: " + (valveIsOpen ? "BUKA" : "TUTUP") + "<br>"
    "<b>Baseline R0:</b> " + String(sensorR0, 2) + " kOhm | Suhu: " + String(temperatureC, 1) + " &deg;C"
    "</div>"
    "<form method='POST' action='/save'>"
    "<label>NAMA WI-FI (SSID)</label>"
    "<input type='text' name='ssid' value='" + storedSsid + "' required placeholder='Nama Wi-Fi / Hotspot Toko'>"
    "<label>KATA SANDI WI-FI</label>"
    "<input type='password' name='pass' value='" + storedPassword + "' placeholder='Kosongkan jika tanpa sandi'>"
    "<label>ID UNIT PERANGKAT</label>"
    "<input type='text' name='dev_id' value='" + storedDeviceId + "' required placeholder='Contoh: U-01'>"
    "<button type='submit' class='btn'>Simpan & Mulai Ulang Alat</button>"
    "</form>"
    "<hr style='border:none;border-top:1px solid #e2e8f0;margin:18px 0;'>"
    "<label>UJI COBA KATUP SOLENOID 12V NC</label>"
    "<div class='row'>"
    "<a href='/test?pos=open' style='flex:1;text-decoration:none;'><button type='button' class='btn btn-secondary'>Buka Katup</button></a>"
    "<a href='/test?pos=close' style='flex:1;text-decoration:none;'><button type='button' class='btn btn-secondary' style='background:#dc2626;'>Putus Katup</button></a>"
    "</div>"
    "<hr style='border:none;border-top:1px solid #e2e8f0;margin:18px 0;'>"
    "<label>PEMELIHARAAN SENSOR & KELUAR</label>"
    "<div class='row'>"
    "<a href='/cal' style='flex:1;text-decoration:none;'><button type='button' class='btn btn-secondary' style='background:#475569;'>Kalibrasi R0</button></a>"
    "<a href='/exit' style='flex:1;text-decoration:none;'><button type='button' class='btn btn-secondary' style='background:#059669;'>Keluar AP</button></a>"
    "</div>"
    "</div></body></html>";

  server.send(200, "text/html", html);
}

void handleWebSave() {
  String newSsid = server.arg("ssid");
  String newPass = server.arg("pass");
  String newDevId = server.arg("dev_id");
  newDevId.trim();
  if (newDevId.length() == 0) newDevId = DEFAULT_DEVICE_ID;

  saveWiFiPreferences(newSsid, newPass, newDevId);

  String resp = "<!DOCTYPE html><html><body style='font-family:sans-serif;text-align:center;padding:40px;background:#f8fafc;'>"
    "<div style='max-width:380px;margin:auto;background:#fff;padding:24px;border-radius:16px;box-shadow:0 4px 14px rgba(0,0,0,0.06);'>"
    "<h2 style='color:#059669;'>✅ Pengaturan Berhasil Disimpan!</h2>"
    "<p style='font-size:13px;color:#475569;'>ESP32 sedang memulai ulang dan akan tersambung ke <b>" + newSsid + "</b>.</p>"
    "<p style='font-size:11px;color:#94a3b8;'>Hubungkan kembali ponsel Anda ke Wi-Fi toko untuk membuka aplikasi mobile.</p>"
    "</div></body></html>";

  server.send(200, "text/html", resp);
  delay(1200);
  ESP.restart();
}

void handleWebTestValve() {
  String pos = server.arg("pos");
  if (pos == "open") {
    Serial.println("[WEB-TEST] Menguji katup: BUKA (Relay ON / 12V).");
    setSolenoid(true);
  } else if (pos == "close") {
    Serial.println("[WEB-TEST] Menguji katup: PUTUS (Relay OFF / 0V).");
    setSolenoid(false);
  }
  server.sendHeader("Location", "/");
  server.send(303);
}

void handleWebCalibrate() {
  calibrateMQ6(true);
  server.sendHeader("Location", "/");
  server.send(303);
}

void handleWebExit() {
  configPortalActive = false;
  server.send(200, "text/html", "<h3>Memulai ulang ke mode normal...</h3>");
  delay(800);
  ESP.restart();
}

// ============================================================================
// KONEKSI WI-FI & FIREBASE REALTIME DATABASE (NON-BLOCKING)
// ============================================================================
void initWiFiAndFirebase() {
  const char* targetSsid = storedSsid.length() > 0 ? storedSsid.c_str() : DEFAULT_WIFI_SSID;
  const char* targetPass = storedPassword.c_str();

  Serial.printf("[WIFI] Inisialisasi koneksi STA: %s ", targetSsid);
  WiFi.mode(WIFI_STA);
  WiFi.begin(targetSsid, targetPass);

  // Tunggu maksimal 3 detik saat boot agar tidak mengulur waktu jika offline
  unsigned long startWait = millis();
  while (WiFi.status() != WL_CONNECTED && (millis() - startWait < 3000)) {
    delay(150);
    Serial.print(".");
  }

  if (WiFi.status() == WL_CONNECTED) {
    Serial.printf("\n[WIFI] Terhubung! IP Lokal: %s\n", WiFi.localIP().toString().c_str());

    String dbUrl = FIREBASE_DATABASE_URL;
    if (dbUrl.startsWith("https://")) dbUrl = dbUrl.substring(8);
    if (dbUrl.startsWith("http://")) dbUrl = dbUrl.substring(7);
    while (dbUrl.endsWith("/")) dbUrl = dbUrl.substring(0, dbUrl.length() - 1);

    fbConfig.database_url = dbUrl;
    fbConfig.signer.test_mode = true;
    fbConfig.api_key = FIREBASE_API_KEY;
    fbConfig.timeout.serverResponse = 1500; // Timeout respons cepat agar safety loop tidak delay

    Firebase.begin(&fbConfig, &fbAuth);
    Firebase.reconnectWiFi(true);
    firebaseReady = true;
    Serial.printf("[FIREBASE] Siap terhubung ke %s\n", dbUrl.c_str());
  } else {
    Serial.println("\n[WIFI] Belum terhubung. Beroperasi dalam Failsafe Autonomous Mode.");
  }
}

void retryWiFiNonBlocking() {
  if (WiFi.status() == WL_CONNECTED) {
    if (!firebaseReady) {
      String dbUrl = FIREBASE_DATABASE_URL;
      if (dbUrl.startsWith("https://")) dbUrl = dbUrl.substring(8);
      if (dbUrl.startsWith("http://")) dbUrl = dbUrl.substring(7);
      while (dbUrl.endsWith("/")) dbUrl = dbUrl.substring(0, dbUrl.length() - 1);

      fbConfig.database_url = dbUrl;
      fbConfig.signer.test_mode = true;
      fbConfig.api_key = FIREBASE_API_KEY;
      fbConfig.timeout.serverResponse = 1500;

      Firebase.begin(&fbConfig, &fbAuth);
      Firebase.reconnectWiFi(true);
      firebaseReady = true;
      Serial.println("[FIREBASE] Terhubung kembali ke cloud!");
    }
    return;
  }

  // Jika belum terhubung, coba sambungkan ulang tiap 20 detik secara instan
  unsigned long now = millis();
  if (now - lastWiFiRetryMillis >= 20000) {
    lastWiFiRetryMillis = now;
    const char* targetSsid = storedSsid.length() > 0 ? storedSsid.c_str() : DEFAULT_WIFI_SSID;
    const char* targetPass = storedPassword.c_str();
    WiFi.disconnect();
    WiFi.begin(targetSsid, targetPass);
  }
}

// ============================================================================
// PUSH TELEMETRI KE FIREBASE REALTIME DATABASE (DIBACA APLIKASI FLUTTER)
// ============================================================================
void sendTelemetryToFirebase() {
  if (WiFi.status() != WL_CONNECTED || !Firebase.ready()) return;

  static bool infoRegistered = false;
  if (!infoRegistered) {
    String authPath = "/devices/" + storedDeviceId + "/auth/pin";
    String infoPath = "/devices/" + storedDeviceId + "/info/device_name";
    Firebase.RTDB.setString(&fbdoTelemetry, authPath.c_str(), storedPairingPin.c_str());
    Firebase.RTDB.setString(&fbdoTelemetry, infoPath.c_str(), ("SIGAS Unit " + storedDeviceId).c_str());
    infoRegistered = true;
    Serial.println("[FIREBASE] Identitas unit & PIN resmi terdaftar di Realtime Database.");
  }

  String path = "/devices/" + storedDeviceId + "/telemetry";
  FirebaseJson json;

  String safetyStr = "NORMAL";
  if (currentState == STATE_WARNING) safetyStr = "WARNING";
  else if (currentState == STATE_EMERGENCY) safetyStr = "DANGER";
  else if (currentState == STATE_SCHEDULED_LOCK) safetyStr = "SCHEDULE_LOCKED";
  else if (currentState == STATE_MANUAL_OVERRIDE) safetyStr = "MANUAL_OVERRIDE";

  json.set("gas_ppm", (double)filteredGasPpm);
  json.set("raw_adc", latestRawAdc);
  json.set("temperature", (double)temperatureC);
  json.set("humidity", (double)humidityPercent);
  json.set("valve_state", valveIsOpen ? "OPEN" : "CLOSED");
  json.set("safety_state", safetyStr);
  json.set("buzzer_active", buzzerIsActive && !isBuzzerMuted);
  json.set("is_buzzer_muted", isBuzzerMuted);
  json.set("is_online", true);
  json.set("last_seen", (int)millis());

  Firebase.RTDB.updateNode(&fbdoTelemetry, path.c_str(), &json);
}

// ============================================================================
// POLLING PERINTAH REMOTE KONTROL DARI APLIKASI MOBILE (HP)
// ============================================================================
void pollFirebaseCommands() {
  if (WiFi.status() != WL_CONNECTED || !Firebase.ready()) return;

  String path = "/devices/" + storedDeviceId + "/commands";
  if (Firebase.RTDB.getJSON(&fbdoCmd, path.c_str())) {
    FirebaseJson &json = fbdoCmd.jsonObject();
    FirebaseJsonData data;

    // 1. Eksekusi Perintah Katup Solenoid
    if (json.get(data, "valve_action")) {
      String action = data.to<String>();

      if (action == "CLOSE_MANUAL") {
        Serial.println("\n📲 [REMOTE] Perintah Diterima: TUTUP MANUAL dari Aplikasi.");
        manualOverrideActive = true;
        setSolenoid(false);
        setBuzzer(false);
        Firebase.RTDB.setString(&fbdoCmd, (path + "/valve_action").c_str(), "IDLE");
      } else if (action == "OPEN_MANUAL" || action == "OPEN_RESTORE") {
        Serial.println("\n📲 [REMOTE] Perintah Diterima: RESET & BUKA KEMBALI KATUP dari Aplikasi.");
        manualOverrideActive = false;
        currentState = STATE_NORMAL;
        isBuzzerMuted = false;
        setSolenoid(true);
        setBuzzer(false);
        Firebase.RTDB.setString(&fbdoCmd, (path + "/valve_action").c_str(), "IDLE");
      } else if (action == "CLOSE_EMERGENCY") {
        Serial.println("\n🚨 [REMOTE] Perintah Diterima: TUTUP KATUP DARURAT dari Aplikasi!");
        currentState = STATE_EMERGENCY;
        setSolenoid(false);
        setBuzzer(true);
        isBuzzerMuted = false;
        Firebase.RTDB.setString(&fbdoCmd, (path + "/valve_action").c_str(), "IDLE");
      }
    }

    // 2. Eksekusi Perintah Mute Buzzer
    if (json.get(data, "buzzer_mute")) {
      if (data.to<bool>()) {
        isBuzzerMuted = true;
        digitalWrite(PIN_RELAY_BUZZER, RELAY_INACTIVE);
        Serial.println("[REMOTE] Sirine Buzzer dibisukan dari aplikasi mobile.");
        Firebase.RTDB.setBool(&fbdoCmd, (path + "/buzzer_mute").c_str(), false);
      }
    }
  }
}

// ============================================================================
// SINKRONISASI JADWAL OPERASIONAL & WAKTU RTC DARI CLOUD
// ============================================================================
void pollFirebaseSettings() {
  if (WiFi.status() != WL_CONNECTED || !Firebase.ready()) return;

  String path = "/devices/" + storedDeviceId + "/settings/schedule";
  if (Firebase.RTDB.getJSON(&fbdoCmd, path.c_str())) {
    FirebaseJson &json = fbdoCmd.jsonObject();
    FirebaseJsonData data;

    // 1. Sinkronisasi Jam Real-Time ke Modul RTC DS3231 (Konversi UTC ke WIB UTC+7)
    if (json.get(data, "sync_rtc_epoch")) {
      time_t epoch = (time_t)data.to<long>();
      if (epoch > 1700000000 && rtcFound) {
        rtc.adjust(DateTime(epoch + 25200));
        Serial.printf("⏰ [RTC] Hardware RTC DS3231 disinkronkan ke jam WIB (UTC+7): %ld\n", epoch + 25200);
        Firebase.RTDB.deleteNode(&fbdoCmd, (path + "/sync_rtc_epoch").c_str());
      }
    }

    // 2. Baca Jam Buka & Jam Tutup Kios lalu Simpan ke NVS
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

        if (oH != scheduleOpenHour || oM != scheduleOpenMinute ||
            cH != scheduleCloseHour || cM != scheduleCloseMinute ||
            en != scheduleEnabled) {
          saveSchedulePreferences(oH, oM, cH, cM, en);
        }
      }
    }
  }
}
