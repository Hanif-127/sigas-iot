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
 *      - Tahan Lama (> 8s)      : Masuk Mode AP Web Config & OTA Update (192.168.4.1 / Port 3232)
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
 *      - Captive Hotspot Portal ("SIGAS-Setup" @ 192.168.4.1) + Web OTA & ArduinoOTA
 * ============================================================================
 */

#include <Arduino.h>
#include <WiFi.h>
#include <WebServer.h>
#include <DNSServer.h>
#include <Update.h>
#include <ArduinoOTA.h>
#include <ESPmDNS.h>
#include <Preferences.h>
#include <Wire.h>
#include <time.h>
#include <Adafruit_GFX.h>
#include <Adafruit_SSD1306.h>
#include <RTClib.h>
#include <DHT.h>
#include <Firebase_ESP_Client.h>
#include <addons/TokenHelper.h>
#include <addons/RTDBHelper.h>
#include "mbedtls/sha256.h"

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
  STATE_WARNING,          // Rembesan gas 200-399 PPM atau suhu >= 45C, katup buka, chirp waspada
  STATE_EMERGENCY,        // Gas bocor >= 400 PPM atau suhu >= 55C, katup DIPUTUS INSTAN (<0.2s), sirine ON
  STATE_SCHEDULED_LOCK,   // Di luar jam buka toko (Malam), katup TERKUNCI OTOMATIS
  STATE_MANUAL_OVERRIDE,  // Katup diputus manual oleh operator via tombol / remote HP
  STATE_TIMER_LOCK,       // Timer masak selesai (00:00), katup DIPUTUS OTOMATIS & alarm selesai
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
bool scheduleManualOverrideOpen = false;
bool configPortalActive = false;
bool otaUpdateInProgress = false;
bool webOtaUploadOk = false;
bool portalStaActive = false;
size_t webOtaExpectedSize = 0;
size_t webOtaWritten = 0;
int lastOtaOledPct = -1;
unsigned long lastOtaOledMillis = 0;
String webOtaErrorMsg = "";
String otaHostname = "sigas-u-01";

bool oledFound = false;
bool rtcFound = false;
bool dhtValid = false;
bool firebaseReady = false;
bool cloudSessionRegistered = false;
bool r0WasCalibrated = false;

// Nilai Tersimpan di Memori Flash NVS (Preferences)
String storedSsid = "";
String storedPassword = "";
String storedDeviceId = DEFAULT_DEVICE_ID;
String storedPairingPin = DEFAULT_PAIRING_PIN;
String storedFbRefreshToken = "";
String storedFbUid = "";
float sensorR0 = MQ6_R0_DEFAULT_KOHM;          // Baseline hambatan udara bersih MQ-6 (kOhm)
float calibratedBaselineR0 = MQ6_R0_DEFAULT_KOHM; // Jangkar R0 tersimpan agar drift tidak kabur
bool mq6SignalValid = false;
float prevDriftRs = 0.0f;

// Jadwal Operasional Kios
int scheduleOpenHour = 6;
int scheduleOpenMinute = 0;
int scheduleCloseHour = 21;
int scheduleCloseMinute = 0;
bool scheduleEnabled = true;
uint8_t scheduleActiveDaysMask = 0x7F; // Bit 0=Minggu .. Bit 6=Sabtu (Default: 7 hari aktif)

// Variabel Smart Cooking Timer (Rotary Encoder KY-040 & Aplikasi Mobile)
volatile int32_t rotaryStepDelta = 0;
volatile uint8_t rotaryPrevState = 0x03;
volatile int8_t rotaryAccum = 0;
int timerTargetSec = 0;
int timerRemainingSec = 0;
bool timerActive = false;
bool timerPaused = false;
bool timerExpiredLock = false;
unsigned long timerLastTickMillis = 0;
unsigned long timerAlarmStartMillis = 0;
unsigned long rotaryOverlayUntilMillis = 0;
unsigned long lastRotaryStepMillis = 0;
bool rotaryBtnWasPressed = false;
unsigned long rotaryBtnPressStart = 0;
bool rotaryLongPressHandled = false;
unsigned long nonBlockingBeepUntilMillis = 0;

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
uint8_t dhtFailStreak = 0;

// Fallback Soft Clock & Sinkronisasi Waktu NTP / Zona Waktu Dinamis
int32_t timezoneOffsetSec = DEFAULT_TIMEZONE_OFFSET_SEC;
uint32_t softClockBaseEpoch = 0;
unsigned long softClockSyncMillis = 0;
bool softClockSynced = false;
bool ntpSyncTriggered = false;
bool ntpTimeApplied = false;

// Pencatatan Log Kejadian Otonom Langsung ke Cloud (saat HP tertutup)
String activeScheduleSettingLogId = "";
bool warningLogSentThisEpisode = false;
unsigned long lastWarningLogMillis = 0;

struct PendingHardwareLog {
  String id;
  String type;
  String title;
  String description;
  String timeStr;
  String timestampIso;
  String valveStatus;
  String scheduleRole;
  String parentLogId;
};
#define MAX_PENDING_HW_LOGS 8
PendingHardwareLog pendingHwLogs[MAX_PENDING_HW_LOGS];
int pendingHwLogCount = 0;
uint32_t hwLogSeq = 0;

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
unsigned long lastFbAuthRetryMillis = 0;

// ============================================================================
// PROTOTIPE FUNGSI
// ============================================================================
void loadPreferences();
void saveWiFiPreferences(const String& ssid, const String& pass, const String& devId);
void saveSchedulePreferences(int openH, int openM, int closeH, int closeM, bool enabled);
void saveTimezoneOffsetPreference(int32_t newOffsetSec);
void savePairingPinPreference(const String& newPin);
void saveScheduleLogIdPreference(const String& logId);
String formatTimezoneLabel(int32_t offsetSec);
String computePinHash(const String& deviceId, const String& pin);
String buildUtcIsoString(const DateTime& localNow);
void enqueueHardwareLog(const String& type, const String& title, const String& desc,
                        const String& valveStatus, const String& scheduleRole = "",
                        const String& parentLogId = "");
void flushPendingHardwareLogs();
void saveR0Preference(float r0);
void resetGasFilterBuffer(float initialPpm);

float readMq6MilliVolts();
float computeRsFromMv(float mv);
float convertMvToPpm(float mv);
void calibrateMQ6(bool forceRecalibrate);

bool readDhtSafe();
void scanI2CBus();
DateTime getCurrentDateTime();
void setSystemDateTime(const DateTime& dt, bool markSynced);
void printHardwareDiagnostics();

void setSolenoid(bool open);
void setBuzzer(bool active);
void triggerShortBeep(unsigned long durationMs);
void soundBuzzerAlarm();

void IRAM_ATTR onRotaryISR();
void handleRotaryEncoder();
void updateCookingTimer();

void evaluateSafetyLogic(const DateTime& now);
void handleButton();

void drawOledCentered(int16_t y, const String& text);

void drawOledRightAligned(int16_t rightX, int16_t y, const String& text);

void drawOledBanner(bool inverted, const String& text);

void renderOled(const String& timeStr);

void startConfigPortal();
String buildOtaHostname(const String& devId);
void enterOtaSafetyCutOff();
void renderConfigPortalOled();
void renderOtaProgressOled(const String& sourceLabel, size_t progress, size_t total, bool force = false);
void renderOtaResultOled(bool success, const String& msg);
void setupArduinoOta();
String htmlEscape(const String& raw);
void sendWebStatusPage(int httpCode, const String& title, const String& heading,
                       const String& bodyHtml, bool isAccentTeal = true, bool showBackLink = false);
void handleWebRoot();
void handleWebSave();
void handleWebUpdatePage();
void handleWebUpdateDone();
void handleWebUpdateUpload();
void handleWebTestValve();
void handleWebCalibrate();
void handleWebExit();

void initWiFiAndFirebase();
void retryWiFiNonBlocking();
void clearStoredFirebaseAuth();
void persistFirebaseAuthIfChanged();
void configureAndStartFirebase();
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
  Serial.println("  Firmware : v" FW_VERSION " | ESP32 + Solenoid 12V NC");
  Serial.println("==================================================");

  // 2. Inisialisasi Pin Tombol Fisik & Rotary Encoder KY-040 (INPUT_PULLUP)
  pinMode(PIN_BUTTON, INPUT_PULLUP);
  pinMode(PIN_ROTARY_CLK, INPUT_PULLUP);
  pinMode(PIN_ROTARY_DT, INPUT_PULLUP);
  pinMode(PIN_ROTARY_SW, INPUT_PULLUP);

  rotaryPrevState = ((digitalRead(PIN_ROTARY_CLK) << 1) | digitalRead(PIN_ROTARY_DT)) & 0x03;
  attachInterrupt(digitalPinToInterrupt(PIN_ROTARY_CLK), onRotaryISR, CHANGE);
  attachInterrupt(digitalPinToInterrupt(PIN_ROTARY_DT), onRotaryISR, CHANGE);
  Serial.println("  [V] Rotary Encoder KY-040 (Smart Timer Masak) Siap.");

  // 3. Inisialisasi ADC Sensor Gas MQ-6
  analogSetAttenuation(ADC_11db);
  pinMode(PIN_MQ6_ANALOG, INPUT);

  // 4. Inisialisasi Sensor DHT22 (40us pull-up timing optimal untuk ESP32)
  dht.begin(40);
  Serial.println("  [V] Driver Sensor Suhu & Kelembaban DHT22 Diinisialisasi.");

  // 5. Muat Preferensi Pengaturan dari NVS Flash Memory
  loadPreferences();

  // 6. Inisialisasi Bus I2C (100 kHz aman untuk kabel panjang OLED SSD1306 & RTC DS3231)
  Wire.begin(PIN_I2C_SDA, PIN_I2C_SCL);
  Wire.setTimeOut(50);
  Wire.setClock(100000);
  scanI2CBus();

  if (rtc.begin()) {
    rtcFound = true;
    if (rtc.lostPower()) {
      rtc.adjust(DateTime(F(__DATE__), F(__TIME__)));
      Serial.println("  [!] Daya RTC sempat putus, diatur ke waktu kompilasi.");
    }
    setSystemDateTime(rtc.now(), true);
    Serial.println("  [V] Hardware RTC DS3231 Siap & Berjalan.");
  } else {
    setSystemDateTime(DateTime(F(__DATE__), F(__TIME__)), false);
    Serial.println("  [X] RTC DS3231 tidak terdeteksi! Pakai soft-clock berjalan (+ NTP saat Wi-Fi aktif).");
  }

  if (display.begin(SSD1306_SWITCHCAPVCC, OLED_ADDRESS)) {
    oledFound = true;
    Wire.setClock(100000); // Kembalikan ke 100kHz agar berbagi bus stabil dengan DS3231
    display.setRotation(OLED_ROTATION);
    display.setTextWrap(false);
    display.setTextSize(1);
    display.clearDisplay();
    drawOledBanner(true, "PROYEK  S I G A S");
    display.setTextColor(SSD1306_WHITE);
    drawOledCentered(26, "Sistem Proteksi Gas");
    drawOledCentered(44, "Memulai Subsistem...");
    display.display();
    delay(1000);
  } else {
    Serial.println("  [X] Layar OLED SSD1306 tidak terdeteksi pada 0x3C!");
  }

  // 7. Pemanasan MQ-6 & Verifikasi Baseline R0
  calibrateMQ6(false);

  // 8. Pembacaan Awal Sensor DHT22 (setelah jeda > 2 detik pasca power-up)
  if (readDhtSafe()) {
    Serial.printf("  [V] DHT22 Terbaca: %.1f C | %.0f%% RH\n", temperatureC, humidityPercent);
  } else {
    Serial.printf("  [!] DHT22 gagal dibaca saat boot (GPIO %d idle=%s).\n",
                  PIN_DHT, digitalRead(PIN_DHT) ? "HIGH" : "LOW");
  }

  // 9. Inisialisasi Buffer Moving Average MQ-6
  float initMv = readMq6MilliVolts();
  float initPpm = convertMvToPpm(initMv);
  resetGasFilterBuffer(initPpm);

  // 10. Hubungkan ke Wi-Fi & Firebase (Non-blocking awal dengan timeout 3 detik)
  initWiFiAndFirebase();

  printHardwareDiagnostics();
  Serial.println("  [V] Sistem Siap Menjaga Keselamatan Dapur UMKM!");
  Serial.println("  [i] Ketik DIAG, CAL_MQ6, atau RESET_R0 di Serial Monitor kapan saja.\n");
}

// ============================================================================
// LOOP UTAMA NON-BLOCKING ASINKRON
// ============================================================================
void loop() {
  unsigned long nowMillis = millis();

  // 1. Tangani Tombol Fisik Multi-Fungsi & Knop Rotary Encoder KY-040
  handleButton();
  if (!configPortalActive) {
    handleRotaryEncoder();
    updateCookingTimer();
  }

  // 2. Jika Berada dalam Mode AP Web Config & OTA Portal, Layani Web, DNS & ArduinoOTA
  if (configPortalActive) {
    dnsServer.processNextRequest();
    server.handleClient();
    ArduinoOTA.handle();

    // Refresh OLED info portal tiap 250 ms (tahan refresh saat progress bar OTA aktif)
    if (!otaUpdateInProgress && (nowMillis - lastOledMillis >= 250)) {
      lastOledMillis = nowMillis;
      renderConfigPortalOled();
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

  // 4. Adaptasi Baseline Drift Halus Sensor MQ-6 (Aktif setelah heater hangat > 45s & sinyal stabil)
  if (nowMillis - lastDriftAdaptMillis >= MQ6_DRIFT_INTERVAL_MS) {
    lastDriftAdaptMillis = nowMillis;
    if (nowMillis >= MQ6_WARMUP_GRACE_MS &&
        mq6SignalValid &&
        currentState == STATE_NORMAL &&
        !persistenceActive &&
        filteredGasPpm < 40.0f) {
      bool rsStable = (prevDriftRs > 0.0f) && (fabs(latestMq6Rs - prevDriftRs) / max(1.0f, latestMq6Rs) < 0.03f);
      prevDriftRs = latestMq6Rs;
      if (rsStable) {
        float targetR0 = constrain(latestMq6Rs / MQ6_CLEAN_AIR_RATIO,
                                   calibratedBaselineR0 * 0.85f,
                                   calibratedBaselineR0 * 1.25f);
        targetR0 = constrain(targetR0, MQ6_R0_MIN_KOHM, MQ6_R0_MAX_KOHM);
        if (targetR0 > sensorR0 * 1.02f || targetR0 < sensorR0 * 0.98f) {
          sensorR0 += (targetR0 - sensorR0) * 0.01f;
        }
      }
    } else if (mq6SignalValid) {
      prevDriftRs = latestMq6Rs;
    }
  }

  // 5. Pembacaan Sensor DHT22 Lingkungan Dapur (Tiap 2.5 Detik sesuai min interval 2s)
  if (nowMillis - lastDhtReadMillis >= DHT_READ_INTERVAL_MS) {
    lastDhtReadMillis = nowMillis;
    readDhtSafe();
  }

  // 6. Baca Waktu Sistem (RTC DS3231 / NTP Wi-Fi / Fallback Soft Clock Berjalan)
  if (!ntpTimeApplied && WiFi.status() == WL_CONNECTED && ntpSyncTriggered) {
    struct tm timeinfo;
    if (getLocalTime(&timeinfo, 0)) {
      DateTime ntpDt(timeinfo.tm_year + 1900, timeinfo.tm_mon + 1, timeinfo.tm_mday,
                     timeinfo.tm_hour, timeinfo.tm_min, timeinfo.tm_sec);
      setSystemDateTime(ntpDt, true);
      ntpTimeApplied = true;
      Serial.printf("⏰ [NTP] Jam (%s) disinkronkan via internet: %04d-%02d-%02d %02d:%02d:%02d\n",
                    formatTimezoneLabel(timezoneOffsetSec).c_str(),
                    ntpDt.year(), ntpDt.month(), ntpDt.day(), ntpDt.hour(), ntpDt.minute(), ntpDt.second());
    }
  }
  DateTime now = getCurrentDateTime();
  char tBuf[24];
  snprintf(tBuf, sizeof(tBuf), "%02d:%02d:%02d %s",
           now.hour(), now.minute(), now.second(),
           formatTimezoneLabel(timezoneOffsetSec).c_str());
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
    if (currentState == STATE_EMERGENCY) stName = "EMERGENCY";
    else if (currentState == STATE_WARNING) stName = "WARNING";
    else if (currentState == STATE_SCHEDULED_LOCK) stName = "SCHEDULED_LOCK";
    else if (currentState == STATE_MANUAL_OVERRIDE) stName = "MANUAL_OVERRIDE";
    else if (currentState == STATE_TIMER_LOCK) stName = "TIMER_LOCK";

    Serial.printf("[%s] %s | Gas: %4.1f PPM (ADC:%4d %.0fmV Rs:%.1fk R0:%.2fk%s) | DHT:%s (%.1fC %.0f%%) | Katup:%s | Buzzer:%s | WiFi:%s\n",
                  timeStr.c_str(), stName, filteredGasPpm,
                  latestRawAdc, latestMq6Mv, latestMq6Rs, sensorR0,
                  mq6SignalValid ? "" : " LOW!",
                  dhtValid ? "OK" : "NaN", temperatureC, humidityPercent,
                  valveIsOpen ? "BUKA" : "TUTUP",
                  (buzzerIsActive && !isBuzzerMuted) ? "ON" : (isBuzzerMuted ? "MUTED" : "OFF"),
                  (WiFi.status() == WL_CONNECTED) ? "ONLINE" : "OFFLINE");
  }

  // 15. Eksekusi Perintah Terminal Serial (DIAG / CAL_MQ6 / RESET_R0 / SET_TIME)
  if (Serial.available()) {
    String cmd = Serial.readStringUntil('\n');
    cmd.trim();
    if (cmd.startsWith("SET_TIME:")) {
      int y, m, d, hh, mm, ss;
      if (sscanf(cmd.c_str() + 9, "%d,%d,%d,%d,%d,%d", &y, &m, &d, &hh, &mm, &ss) == 6) {
        setSystemDateTime(DateTime(y, m, d, hh, mm, ss), true);
        Serial.printf("[RTC] Waktu berhasil disetel manual: %04d-%02d-%02d %02d:%02d:%02d %s\n",
                      y, m, d, hh, mm, ss, formatTimezoneLabel(timezoneOffsetSec).c_str());
      }
    } else if (cmd.startsWith("TZ:")) {
      float tzHours = cmd.substring(3).toFloat();
      int32_t newOff = (int32_t)lroundf(tzHours * 3600.0f);
      saveTimezoneOffsetPreference(newOff);
    } else if (cmd.startsWith("PIN:")) {
      String newPin = cmd.substring(4);
      newPin.trim();
      if (newPin.length() == 6) {
        savePairingPinPreference(newPin);
      } else {
        Serial.println("[PIN] Gagal: Format PIN wajib tepat 6 digit angka.");
      }
    } else if (cmd == "CAL_MQ6") {
      calibrateMQ6(true);
    } else if (cmd == "RESET_R0") {
      prefs.begin("sigas", false);
      prefs.putBool("r0_cal", false);
      prefs.end();
      r0WasCalibrated = false;
      sensorR0 = MQ6_R0_DEFAULT_KOHM;
      calibratedBaselineR0 = MQ6_R0_DEFAULT_KOHM;
      Serial.println("[NVS] Status kalibrasi R0 direset -> memulai kalibrasi ulang MQ-6...");
      calibrateMQ6(true);
    } else if (cmd.startsWith("SET_WIFI:")) {
      int commaIdx = cmd.indexOf(',', 9);
      if (commaIdx > 9) {
        String newSsid = cmd.substring(9, commaIdx);
        String newPass = cmd.substring(commaIdx + 1);
        newSsid.trim();
        newPass.trim();
        if (newSsid.length() > 0) {
          saveWiFiPreferences(newSsid, newPass, storedDeviceId);
          Serial.printf("[WIFI] Target Wi-Fi diperbarui ke '%s'. Menghubungkan ulang...\n", storedSsid.c_str());
          WiFi.disconnect();
          WiFi.mode(WIFI_STA);
          WiFi.begin(storedSsid.c_str(), storedPassword.c_str());
          lastWiFiRetryMillis = millis();
        }
      }
    } else if (cmd == "RESET_FB_AUTH") {
      clearStoredFirebaseAuth();
      firebaseReady = false;
      cloudSessionRegistered = false;
      lastFbAuthRetryMillis = 0;
      Serial.println("[NVS] Token Firebase Auth dihapus -> akan mendaftarkan UID baru saat sinkronisasi.");
    } else if (cmd == "DIAG") {
      printHardwareDiagnostics();
    }
  }
}

// ============================================================================
// MANAJEMEN PENYIMPANAN FLASH NVS (PREFERENCES)
// ============================================================================
void loadPreferences() {
  prefs.begin("sigas", true); // Mode Read-Only
  storedSsid = prefs.isKey("wifi_ssid") ? prefs.getString("wifi_ssid", DEFAULT_WIFI_SSID) : String(DEFAULT_WIFI_SSID);
  storedPassword = prefs.isKey("wifi_pass") ? prefs.getString("wifi_pass", DEFAULT_WIFI_PASSWORD) : String(DEFAULT_WIFI_PASSWORD);
  storedDeviceId = prefs.isKey("dev_id") ? prefs.getString("dev_id", DEFAULT_DEVICE_ID) : String(DEFAULT_DEVICE_ID);
  storedPairingPin = prefs.isKey("dev_pin") ? prefs.getString("dev_pin", DEFAULT_PAIRING_PIN) : String(DEFAULT_PAIRING_PIN);
  sensorR0 = prefs.getFloat("sensor_r0", MQ6_R0_DEFAULT_KOHM);
  r0WasCalibrated = prefs.getBool("r0_cal", false);
  scheduleOpenHour = prefs.getInt("sch_open_h", 6);
  scheduleOpenMinute = prefs.getInt("sch_open_m", 0);
  scheduleCloseHour = prefs.getInt("sch_close_h", 21);
  scheduleCloseMinute = prefs.getInt("sch_close_m", 0);
  scheduleEnabled = prefs.getBool("sch_enabled", true);
  scheduleActiveDaysMask = prefs.getUChar("sch_days_mask", 0x7F);
  timezoneOffsetSec = prefs.getInt("tz_off_sec", DEFAULT_TIMEZONE_OFFSET_SEC);
  activeScheduleSettingLogId = prefs.isKey("sch_log_id") ? prefs.getString("sch_log_id", "") : String("");
  storedFbRefreshToken = prefs.isKey("fb_rtok") ? prefs.getString("fb_rtok", "") : String("");
  storedFbUid = prefs.isKey("fb_uid") ? prefs.getString("fb_uid", "") : String("");
  prefs.end();

  // Migrasi otomatis SSID default lama ('sigas-iot') ke hotspot default aktif ('sigasiot')
  if (storedSsid == "sigas-iot") {
    storedSsid = String(DEFAULT_WIFI_SSID);
    storedPassword = String(DEFAULT_WIFI_PASSWORD);
    prefs.begin("sigas", false);
    prefs.putString("wifi_ssid", storedSsid);
    prefs.putString("wifi_pass", storedPassword);
    prefs.end();
  }

  if (isnan(sensorR0) || sensorR0 < MQ6_R0_MIN_KOHM || sensorR0 > MQ6_R0_MAX_KOHM) {
    sensorR0 = MQ6_R0_DEFAULT_KOHM;
    r0WasCalibrated = false;
  }
  calibratedBaselineR0 = sensorR0;

  Serial.println("[NVS] Data Konfigurasi Flash Memory Berhasil Dimuat:");
  Serial.printf("  Device ID    : %s\n", storedDeviceId.c_str());
  Serial.printf("  SSID Target  : %s\n", storedSsid.c_str());
  Serial.printf("  Baseline R0  : %.2f kOhm (Status: %s)\n", sensorR0, r0WasCalibrated ? "TERKALIBRASI" : "DEFAULT");
  Serial.printf("  Jadwal Toko  : %02d:%02d - %02d:%02d (Aktif: %s)\n",
                scheduleOpenHour, scheduleOpenMinute, scheduleCloseHour, scheduleCloseMinute,
                scheduleEnabled ? "YA" : "TIDAK");
  Serial.printf("  FB Auth UID  : %s\n", storedFbUid.length() > 0 ? storedFbUid.c_str() : "(BELUM TERSIMPAN)");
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
  prefs.putUChar("sch_days_mask", scheduleActiveDaysMask);
  prefs.end();

  scheduleOpenHour = openH;
  scheduleOpenMinute = openM;
  scheduleCloseHour = closeH;
  scheduleCloseMinute = closeM;
  scheduleEnabled = enabled;
  Serial.printf("[NVS] Jadwal Toko disimpan: %02d:%02d - %02d:%02d (Aktif: %s)\n",
                openH, openM, closeH, closeM, enabled ? "YA" : "TIDAK");
}

String formatTimezoneLabel(int32_t offsetSec) {
  if (offsetSec == 25200) return "WIB";
  if (offsetSec == 28800) return "WITA";
  if (offsetSec == 32400) return "WIT";
  int hours = offsetSec / 3600;
  int remMin = abs((offsetSec % 3600) / 60);
  char buf[16];
  if (remMin == 0) {
    snprintf(buf, sizeof(buf), "UTC%+d", hours);
  } else {
    snprintf(buf, sizeof(buf), "UTC%+d:%02d", hours, remMin);
  }
  return String(buf);
}

void saveTimezoneOffsetPreference(int32_t newOffsetSec) {
  newOffsetSec = constrain(newOffsetSec, -43200, 50400);
  int32_t prevOffset = timezoneOffsetSec;
  if (newOffsetSec == prevOffset) return;

  if (rtcFound || softClockSynced) {
    DateTime cur = getCurrentDateTime();
    int64_t shifted = (int64_t)cur.unixtime() + (int64_t)(newOffsetSec - prevOffset);
    if (shifted > 1700000000LL) {
      setSystemDateTime(DateTime((uint32_t)shifted), true);
    }
  }

  timezoneOffsetSec = newOffsetSec;
  prefs.begin("sigas", false);
  prefs.putInt("tz_off_sec", timezoneOffsetSec);
  prefs.end();

  if (WiFi.status() == WL_CONNECTED) {
    configTime(timezoneOffsetSec, 0, "pool.ntp.org", "time.google.com");
    ntpSyncTriggered = true;
    ntpTimeApplied = false;
  }
  Serial.printf("[TZ] Zona waktu diperbarui ke %s (%ld detik)\n",
                formatTimezoneLabel(timezoneOffsetSec).c_str(), (long)timezoneOffsetSec);
}

void savePairingPinPreference(const String& newPin) {
  String cleaned = newPin;
  cleaned.trim();
  if (cleaned.length() != 6) return;
  for (size_t i = 0; i < cleaned.length(); i++) {
    if (!isDigit(cleaned[i])) return;
  }

  prefs.begin("sigas", false);
  prefs.putString("dev_pin", cleaned);
  prefs.end();
  storedPairingPin = cleaned;
  Serial.println("[NVS] PIN keamanan 6 digit berhasil diperbarui di Flash NVS.");

  if (WiFi.status() == WL_CONNECTED && Firebase.ready()) {
    String hashPath = "/devices/" + storedDeviceId + "/auth/pin_hash";
    String plainPath = "/devices/" + storedDeviceId + "/auth/pin";
    String pinHash = computePinHash(storedDeviceId, storedPairingPin);
    Firebase.RTDB.setString(&fbdoTelemetry, hashPath.c_str(), pinHash.c_str());
    Firebase.RTDB.deleteNode(&fbdoTelemetry, plainPath.c_str());
  }
}

void saveScheduleLogIdPreference(const String& logId) {
  if (activeScheduleSettingLogId == logId) return;
  activeScheduleSettingLogId = logId;
  prefs.begin("sigas", false);
  prefs.putString("sch_log_id", activeScheduleSettingLogId);
  prefs.end();
}

String computePinHash(const String& deviceId, const String& pin) {
  String normId = deviceId;
  normId.trim();
  normId.toUpperCase();
  String normPin = pin;
  normPin.trim();
  String payload = normId + ":" + normPin;

  unsigned char digest[32];
  mbedtls_sha256_context ctx;
  mbedtls_sha256_init(&ctx);
  mbedtls_sha256_starts(&ctx, 0);
  mbedtls_sha256_update(&ctx, (const unsigned char*)payload.c_str(), payload.length());
  mbedtls_sha256_finish(&ctx, digest);
  mbedtls_sha256_free(&ctx);

  char hex[65];
  for (int i = 0; i < 32; i++) {
    snprintf(hex + (i * 2), 3, "%02x", digest[i]);
  }
  hex[64] = '\0';
  return String(hex);
}

String buildUtcIsoString(const DateTime& localNow) {
  if (localNow.year() >= 2024 && localNow.year() <= 2099) {
    int64_t utcEpoch = (int64_t)localNow.unixtime() - (int64_t)timezoneOffsetSec;
    if (utcEpoch > 1700000000LL) {
      DateTime utc((uint32_t)utcEpoch);
      char buf[28];
      snprintf(buf, sizeof(buf), "%04d-%02d-%02dT%02d:%02d:%02dZ",
               utc.year(), utc.month(), utc.day(), utc.hour(), utc.minute(), utc.second());
      return String(buf);
    }
  }
  return String("");
}

void enqueueHardwareLog(const String& type, const String& title, const String& desc,
                        const String& valveStatus, const String& scheduleRole,
                        const String& parentLogId) {
  hwLogSeq++;
  DateTime now = getCurrentDateTime();
  char idBuf[40];
  snprintf(idBuf, sizeof(idBuf), "hw-%lu-%lu", (unsigned long)now.unixtime(), (unsigned long)hwLogSeq);

  char timeBuf[24];
  snprintf(timeBuf, sizeof(timeBuf), "%02d:%02d - Perangkat", now.hour(), now.minute());

  PendingHardwareLog entry;
  entry.id = String(idBuf);
  entry.type = type;
  entry.title = title;
  entry.description = desc;
  entry.timeStr = String(timeBuf);
  entry.timestampIso = buildUtcIsoString(now);
  entry.valveStatus = valveStatus;
  entry.scheduleRole = scheduleRole;
  entry.parentLogId = parentLogId;

  if (pendingHwLogCount >= MAX_PENDING_HW_LOGS) {
    for (int i = 1; i < MAX_PENDING_HW_LOGS; i++) {
      pendingHwLogs[i - 1] = pendingHwLogs[i];
    }
    pendingHwLogCount = MAX_PENDING_HW_LOGS - 1;
  }
  pendingHwLogs[pendingHwLogCount++] = entry;
}

void flushPendingHardwareLogs() {
  if (pendingHwLogCount <= 0 || WiFi.status() != WL_CONNECTED || !Firebase.ready() || !cloudSessionRegistered) {
    return;
  }

  // Kirim maksimal 2 log per siklus agar safety loop tetap responsif
  int sentThisCycle = 0;
  while (pendingHwLogCount > 0 && sentThisCycle < 2) {
    const PendingHardwareLog& item = pendingHwLogs[0];
    String logPath = "/devices/" + storedDeviceId + "/logs/" + item.id;

    FirebaseJson json;
    json.set("id", item.id);
    json.set("unit_id", storedDeviceId);
    json.set("unit_name", "SIGAS Unit " + storedDeviceId);
    json.set("type", item.type);
    json.set("title", item.title);
    json.set("description", item.description);
    json.set("time_str", item.timeStr);
    if (item.timestampIso.length() > 0) {
      json.set("timestamp", item.timestampIso);
    }
    json.set("server_ts/.sv", "timestamp");
    json.set("valve_status", item.valveStatus);
    json.set("source", "esp32_hardware");
    if (item.scheduleRole.length() > 0) {
      json.set("schedule_role", item.scheduleRole);
    }
    if (item.parentLogId.length() > 0) {
      json.set("parent_log_id", item.parentLogId);
    }

    if (Firebase.RTDB.setJSON(&fbdoTelemetry, logPath.c_str(), &json)) {
      Serial.printf("[FIREBASE] Log hardware terkirim ke RTDB: %s (%s)\n", item.id.c_str(), item.title.c_str());
      for (int i = 1; i < pendingHwLogCount; i++) {
        pendingHwLogs[i - 1] = pendingHwLogs[i];
      }
      pendingHwLogCount--;
      sentThisCycle++;
    } else {
      static unsigned long lastLogErrMillis = 0;
      if (millis() - lastLogErrMillis >= 10000) {
        lastLogErrMillis = millis();
        Serial.printf("[FIREBASE ERROR] Gagal kirim log %s: %s\n",
                      item.id.c_str(), fbdoTelemetry.errorReason().c_str());
      }
      break;
    }
  }
}

void saveR0Preference(float r0) {
  r0 = constrain(r0, MQ6_R0_MIN_KOHM, MQ6_R0_MAX_KOHM);
  prefs.begin("sigas", false);
  prefs.putFloat("sensor_r0", r0);
  prefs.putBool("r0_cal", true);
  prefs.end();
  sensorR0 = r0;
  calibratedBaselineR0 = r0;
  r0WasCalibrated = true;
  Serial.printf("[NVS] Baseline R0 MQ-6 disimpan permanen: %.2f kOhm\n", r0);
}

void resetGasFilterBuffer(float initialPpm) {
  for (int i = 0; i < MOVING_AVG_WINDOW_SIZE; i++) {
    gasSamples[i] = initialPpm;
  }
  sampleIndex = 0;
  filteredGasPpm = initialPpm;
}

// ============================================================================
// KONVERSI & KALIBRASI SENSOR GAS MQ-6 (TRIMMED-MEDIAN ADC + ANTI-SATURASI)
// ============================================================================
float readMq6MilliVolts() {
  const int N = 21;
  uint16_t mvSamples[N];
  uint32_t adcSum = 0;
  for (int i = 0; i < N; i++) {
    mvSamples[i] = (uint16_t)analogReadMilliVolts(PIN_MQ6_ANALOG);
    adcSum += (uint32_t)analogRead(PIN_MQ6_ANALOG);
    delayMicroseconds(200);
  }

  // Insertion sort untuk membuang lonjakan noise RF Wi-Fi / transien relay
  for (int i = 1; i < N; i++) {
    uint16_t key = mvSamples[i];
    int j = i - 1;
    while (j >= 0 && mvSamples[j] > key) {
      mvSamples[j + 1] = mvSamples[j];
      j--;
    }
    mvSamples[j + 1] = key;
  }

  // Rata-rata 11 sampel tengah (buang 5 terbawah & 5 teratas)
  uint32_t midSum = 0;
  for (int i = 5; i < N - 5; i++) {
    midSum += mvSamples[i];
  }

  latestRawAdc = (int)(adcSum / N);
  latestMq6Mv = (float)midSum / (float)(N - 10);
  mq6SignalValid = (latestMq6Mv >= MQ6_MV_MIN_VALID && latestRawAdc >= 12);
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

  // Rs = ((Vcc - Vout) / Vout) * RL
  float vcc = MQ6_VCC_MV / 1000.0f;
  float rs = ((vcc - vEff) / vEff) * MQ6_RL_KOHM;
  if (rs < 0.2f) rs = 0.2f;
  return rs;
}

float convertMvToPpm(float mv) {
  latestMq6Rs = computeRsFromMv(mv);
  float safeR0 = (sensorR0 >= MQ6_R0_MIN_KOHM) ? sensorR0 : MQ6_R0_DEFAULT_KOHM;
  float ratio = latestMq6Rs / safeR0;

  // Rumus datasheet MQ-6: PPM = 1000 * (Rs/R0)^(-1.67)
  float ppm = 1000.0f * pow(ratio, -1.67f);
  if (ppm < 10.0f) ppm = 10.0f;
  if (ppm > 5000.0f) ppm = 5000.0f;
  return ppm;
}

void calibrateMQ6(bool forceRecalibrate) {
  const bool needCalibrate = (forceRecalibrate || !r0WasCalibrated);

  // Boot normal bila R0 sudah terkalibrasi di NVS: cukup pre-heat singkat 4 detik
  if (!needCalibrate) {
    if (oledFound) {
      for (int s = 4; s > 0; s--) {
        display.clearDisplay();
        display.setTextSize(1);
        display.setTextWrap(false);
        drawOledBanner(true, "PROYEK  S I G A S");
        display.setTextColor(SSD1306_WHITE);
        char buf[28];
        snprintf(buf, sizeof(buf), "Pemanasan MQ-6 (%ds)", s);
        drawOledCentered(26, String(buf));
        display.drawRect(14, 44, 100, 8, SSD1306_WHITE);
        display.fillRect(16, 46, (5 - s) * 24, 4, SSD1306_WHITE);
        display.display();
        delay(1000);
      }
    } else {
      delay(2500);
    }

    float mv = readMq6MilliVolts();
    float rs = computeRsFromMv(mv);
    latestMq6Rs = rs;
    Serial.printf("  [V] Pakai R0 NVS: %.2f kOhm | MQ-6 saat ini -> ADC:%4d | %.0fmV | Rs:%.2fk (%s)\n",
                  sensorR0, latestRawAdc, mv, rs,
                  mq6SignalValid ? "SINYAL OK" : "HEATER DINGIN/LOW");
    return;
  }

  // Kalibrasi penuh / paksa: tunggu heater stabil & sinyal ADC di atas zona mati
  const int maxWaitSec = forceRecalibrate ? 20 : 12;
  const int minWaitSec = forceRecalibrate ? 5 : 4;
  float prevWinRs = 0.0f;
  int stableStreak = 0;

  Serial.println("  [+] Memulai stabilisasi & kalibrasi udara bersih MQ-6...");
  for (int sec = 1; sec <= maxWaitSec; sec++) {
    float rsWinSum = 0.0f;
    float mvWinSum = 0.0f;
    for (int k = 0; k < 10; k++) {
      float mv = readMq6MilliVolts();
      mvWinSum += mv;
      rsWinSum += computeRsFromMv(mv);
      delay(80);
    }
    float winMv = mvWinSum / 10.0f;
    float winRs = rsWinSum / 10.0f;
    bool winValid = (winMv >= MQ6_MV_MIN_VALID && latestRawAdc >= 12);

    if (winValid && prevWinRs > 0.0f) {
      float relDelta = fabs(winRs - prevWinRs) / max(1.0f, winRs);
      stableStreak = (relDelta <= 0.03f) ? (stableStreak + 1) : 0;
    } else {
      stableStreak = 0;
    }
    prevWinRs = winRs;

    Serial.printf("      [t=%2ds/%2ds] ADC:%4d | %4.0fmV | Rs:%6.2fk | Stabil:%d/2\n",
                  sec, maxWaitSec, latestRawAdc, winMv, winRs, stableStreak);

    if (oledFound) {
      display.clearDisplay();
      display.setTextSize(1);
      display.setTextWrap(false);
      drawOledBanner(true, forceRecalibrate ? "KALIBRASI  M Q - 6" : "PROYEK  S I G A S");
      display.setTextColor(SSD1306_WHITE);
      char buf[28];
      snprintf(buf, sizeof(buf), "Stabilisasi %ds/%ds", sec, maxWaitSec);
      drawOledCentered(24, String(buf));
      snprintf(buf, sizeof(buf), "ADC:%d %.0fmV", latestRawAdc, winMv);
      drawOledCentered(35, String(buf));
      int barFill = constrain((sec * 96) / maxWaitSec, 4, 96);
      display.drawRect(14, 48, 100, 8, SSD1306_WHITE);
      display.fillRect(16, 50, barFill, 4, SSD1306_WHITE);
      display.display();
    }

    if (sec >= minWaitSec && winValid && stableStreak >= 2) {
      Serial.println("  [V] Heater MQ-6 stabil lebih awal!");
      break;
    }
    if (forceRecalibrate && (sec % 3 == 0) && WiFi.status() == WL_CONNECTED && Firebase.ready()) {
      sendTelemetryToFirebase();
    }
    delay(200);
  }

  // Sampling presisi akhir udara bersih (30 pembacaan)
  float rsSum = 0.0f;
  float mvSum = 0.0f;
  int validCount = 0;
  for (int i = 0; i < 30; i++) {
    float mv = readMq6MilliVolts();
    mvSum += mv;
    rsSum += computeRsFromMv(mv);
    if (mq6SignalValid) validCount++;
    delay(40);
  }

  float avgMv = mvSum / 30.0f;
  float rsCleanAir = rsSum / 30.0f;
  latestMq6Mv = avgMv;
  latestMq6Rs = rsCleanAir;

  if (validCount < 15 || avgMv < MQ6_MV_MIN_VALID) {
    Serial.printf("  [!] KALIBRASI DITUNDA: Sinyal MQ-6 masih rendah (ADC:%d, %.0fmV < %.0fmV).\n",
                  latestRawAdc, avgMv, MQ6_MV_MIN_VALID);
    Serial.println("      Cek kabel GX12-3, catu 5V heater, atau tunggu 1-2 menit lalu ketik CAL_MQ6.");
    if (oledFound) {
      display.clearDisplay();
      drawOledBanner(false, "KALIBRASI  DITUNDA");
      display.setTextColor(SSD1306_WHITE);
      drawOledCentered(26, "Sinyal MQ-6 Rendah");
      char buf[28];
      snprintf(buf, sizeof(buf), "ADC:%d  %.0fmV", latestRawAdc, avgMv);
      drawOledCentered(40, String(buf));
      display.display();
      delay(1400);
    }
    resetGasFilterBuffer(convertMvToPpm(avgMv));
    return;
  }

  float newR0 = constrain(rsCleanAir / MQ6_CLEAN_AIR_RATIO, MQ6_R0_MIN_KOHM, MQ6_R0_MAX_KOHM);
  saveR0Preference(newR0);
  float calPpm = convertMvToPpm(avgMv);
  resetGasFilterBuffer(calPpm);
  prevDriftRs = rsCleanAir;

  Serial.printf("  [V] Kalibrasi MQ-6 Sukses! ADC:%d | %.0fmV | Rs:%.2fk | R0:%.2fk | PPM:%.1f\n",
                latestRawAdc, avgMv, rsCleanAir, sensorR0, calPpm);

  if (oledFound && forceRecalibrate) {
    display.clearDisplay();
    drawOledBanner(true, "KALIBRASI  SUKSES");
    display.setTextColor(SSD1306_WHITE);
    char buf[28];
    snprintf(buf, sizeof(buf), "R0 : %.2f kOhm", sensorR0);
    drawOledCentered(26, String(buf));
    snprintf(buf, sizeof(buf), "Clean: %.1f PPM", calPpm);
    drawOledCentered(40, String(buf));
    display.display();
    delay(1200);
  }
}

// ============================================================================
// SENSOR LINGKUNGAN DHT22, PEMINDAIAN I2C & WAKTU SISTEM
// ============================================================================
bool readDhtSafe() {
  float rawT = dht.readTemperature();
  float rawH = dht.readHumidity();

  if (!isnan(rawT) && !isnan(rawH) &&
      rawT >= -40.0f && rawT <= 85.0f &&
      rawH >= 0.0f && rawH <= 100.0f) {
    temperatureC = rawT + DHT_TEMP_OFFSET_C;
    humidityPercent = constrain(rawH + DHT_HUM_OFFSET_PCT, 0.0f, 100.0f);
    dhtFailStreak = 0;
    dhtValid = true;
    return true;
  }

  if (dhtFailStreak < 255) dhtFailStreak++;
  if (dhtFailStreak >= DHT_MAX_FAIL_STREAK) {
    dhtValid = false;
  }
  return false;
}

void scanI2CBus() {
  Serial.println("  [i] Memindai Bus I2C (SDA=GPIO21, SCL=GPIO22 @ 100kHz)...");
  int foundCount = 0;
  for (uint8_t addr = 0x08; addr <= 0x77; addr++) {
    Wire.beginTransmission(addr);
    if (Wire.endTransmission() == 0) {
      foundCount++;
      const char* label = "Perangkat I2C";
      if (addr == OLED_ADDRESS) label = "OLED SSD1306";
      else if (addr == 0x68) label = "RTC DS3231";
      else if (addr == 0x57) label = "EEPROM AT24C32 (Modul RTC)";
      Serial.printf("      -> Ditemukan alamat 0x%02X (%s)\n", addr, label);
    }
  }
  if (foundCount == 0) {
    Serial.println("      [!] Tidak ada perangkat I2C yang merespons! Cek SDA/SCL & VCC.");
  }
}

DateTime getCurrentDateTime() {
  if (rtcFound) {
    DateTime rtcNow = rtc.now();
    if (rtcNow.year() >= 2024 && rtcNow.year() <= 2099) {
      return rtcNow;
    }
  }
  unsigned long elapsedSec = (millis() - softClockSyncMillis) / 1000UL;
  return DateTime((uint32_t)(softClockBaseEpoch + elapsedSec));
}

void setSystemDateTime(const DateTime& dt, bool markSynced) {
  softClockBaseEpoch = dt.unixtime();
  softClockSyncMillis = millis();
  softClockSynced = markSynced;
  if (rtcFound) {
    rtc.adjust(dt);
  }
}

void probeDhtChannel(uint32_t wakeLowUs, int& transitionsOut) {
  transitionsOut = 0;
  pinMode(PIN_DHT, OUTPUT);
  digitalWrite(PIN_DHT, LOW);
  if (wakeLowUs >= 2000) {
    delay(wakeLowUs / 1000);
  } else {
    delayMicroseconds(wakeLowUs);
  }
  pinMode(PIN_DHT, INPUT_PULLUP);
  delayMicroseconds(20);

  uint32_t t0 = micros();
  int prev = digitalRead(PIN_DHT);
  while (micros() - t0 < 6000UL) {
    int cur = digitalRead(PIN_DHT);
    if (cur != prev) {
      transitionsOut++;
      prev = cur;
      if (transitionsOut >= 100) break;
    }
  }
}

void printHardwareDiagnostics() {
  float mv = readMq6MilliVolts();
  float rs = computeRsFromMv(mv);
  float ppm = convertMvToPpm(mv);
  int dhtIdle = digitalRead(PIN_DHT);
  int dht22Edges = 0;
  int dht11Edges = 0;
  if (!dhtValid) {
    probeDhtChannel(1500, dht22Edges);
    delay(50);
    probeDhtChannel(20000, dht11Edges);
  }
  DateTime dt = getCurrentDateTime();

  Serial.println("\n================ DIAGNOSTIK SENSOR & HARDWARE SIGAS ================");
  scanI2CBus();
  Serial.printf("  OLED (0x%02X) : %s (Rotasi=%d)\n", OLED_ADDRESS, oledFound ? "TERDETEKSI" : "TIDAK ADA", OLED_ROTATION);
  Serial.printf("  RTC DS3231  : %s | Waktu=%04d-%02d-%02d %02d:%02d:%02d %s (%s)\n",
                rtcFound ? "TERDETEKSI" : "FALLBACK SOFT-CLOCK",
                dt.year(), dt.month(), dt.day(), dt.hour(), dt.minute(), dt.second(),
                formatTimezoneLabel(timezoneOffsetSec).c_str(),
                softClockSynced ? "TERSINKRON" : "BELUM SINKRON");
  Serial.printf("  MQ-6 (GPIO%d): ADC=%d | mV=%.0f | Rs=%.2f kOhm | R0=%.2f kOhm | PPM=%.1f | Sinyal=%s\n",
                PIN_MQ6_ANALOG, latestRawAdc, mv, rs, sensorR0, ppm,
                mq6SignalValid ? "VALID (>=160mV)" : "RENDAH/COLD (<160mV)");
  Serial.printf("  DHT22(GPIO%d): Idle=%s | Valid=%s | FailStreak=%u | T=%.1f C | RH=%.0f%%\n",
                PIN_DHT, dhtIdle ? "HIGH (Pull-up OK)" : "LOW (Cek kabel/VCC!)",
                dhtValid ? "YA" : "TIDAK (NaN)", dhtFailStreak, temperatureC, humidityPercent);
  if (!dhtValid) {
    Serial.printf("  DHT Probe   : Respon 1.5ms(DHT22)=%d edge | 20ms(DHT11)=%d edge\n",
                  dht22Edges, dht11Edges);
  }
  Serial.printf("  KY-040      : CLK(25)=%d DT(26)=%d SW(32)=%d | Timer=%02d:%02d (%s)\n",
                digitalRead(PIN_ROTARY_CLK), digitalRead(PIN_ROTARY_DT), digitalRead(PIN_ROTARY_SW),
                timerRemainingSec / 60, timerRemainingSec % 60,
                timerActive ? (timerPaused ? "JEDA" : "AKTIF") : "OFF");
  Serial.printf("  Button(GPIO4): %s | Solenoid(19): %s | Buzzer(18): %s | WiFi: %s\n",
                digitalRead(PIN_BUTTON) == LOW ? "DITEKAN" : "LEPAS",
                valveIsOpen ? "BUKA" : "TUTUP",
                buzzerIsActive ? "ON" : "OFF",
                (WiFi.status() == WL_CONNECTED) ? WiFi.localIP().toString().c_str() : "OFFLINE");
  Serial.println("  Perintah    : DIAG | CAL_MQ6 | RESET_R0 | SET_TIME:YYYY,M,D,H,M,S");
  Serial.println("====================================================================\n");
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

void triggerShortBeep(unsigned long durationMs) {
  if (isBuzzerMuted) return;
  nonBlockingBeepUntilMillis = millis() + durationMs;
  digitalWrite(PIN_RELAY_BUZZER, RELAY_ACTIVE);
}

void soundBuzzerAlarm() {
  unsigned long now = millis();

  // 1. Bip pendek non-blocking (umpan balik tombol/rotary/waspada)
  if (nonBlockingBeepUntilMillis > 0) {
    if (now < nonBlockingBeepUntilMillis && !isBuzzerMuted) {
      digitalWrite(PIN_RELAY_BUZZER, RELAY_ACTIVE);
      return;
    } else {
      nonBlockingBeepUntilMillis = 0;
      if (!buzzerIsActive) {
        digitalWrite(PIN_RELAY_BUZZER, RELAY_INACTIVE);
      }
    }
  }

  // 2. Pola Nada Selesai Masak (Triple-Beep selama 10 detik saat Timer 00:00)
  if (timerExpiredLock && !isBuzzerMuted && (now - timerAlarmStartMillis < TIMER_ALARM_DURATION_MS)) {
    unsigned long phase = (now - timerAlarmStartMillis) % 1000;
    // Tiga bip pendek: [0..90ms], [160..250ms], [320..410ms], jeda [410..1000ms]
    bool on = (phase < 90) || (phase >= 160 && phase < 250) || (phase >= 320 && phase < 410);
    digitalWrite(PIN_RELAY_BUZZER, on ? RELAY_ACTIVE : RELAY_INACTIVE);
    return;
  }

  // 3. Pola Sirine Cepat Darurat Kebocoran Gas / Suhu Ekstrem (Bip 120 ms ON, 100 ms OFF)
  if (!buzzerIsActive || isBuzzerMuted) {
    digitalWrite(PIN_RELAY_BUZZER, RELAY_INACTIVE);
    return;
  }

  static unsigned long lastBeep = 0;
  static bool beepState = false;

  if (now - lastBeep >= 120) {
    lastBeep = now;
    beepState = !beepState;
    digitalWrite(PIN_RELAY_BUZZER, beepState ? RELAY_ACTIVE : RELAY_INACTIVE);
  }
}

// ============================================================================
// DRIVER INTERRUPT & LOGIKA SMART TIMER MASAK (ROTARY ENCODER KY-040)
// ============================================================================
// Tabel state-machine Quadrature Gray-code anti-bouncing
static const int8_t QUADRATURE_LUT[16] = {
   0, -1,  1,  0,
   1,  0,  0, -1,
  -1,  0,  0,  1,
   0,  1, -1,  0
};

void IRAM_ATTR onRotaryISR() {
  uint8_t clk = (uint8_t)digitalRead(PIN_ROTARY_CLK);
  uint8_t dt  = (uint8_t)digitalRead(PIN_ROTARY_DT);
  uint8_t state = ((clk << 1) | dt) & 0x03;

  uint8_t idx = ((rotaryPrevState << 2) | state) & 0x0F;
  int8_t dir = QUADRATURE_LUT[idx];
  rotaryPrevState = state;

  if (dir != 0) {
    rotaryAccum += dir;
    // KY-040 menghasilkan 2 atau 4 transisi per klik detent; saat kembali ke detent (state == 0x03)
    if (state == 0x03 && (rotaryAccum >= 2 || rotaryAccum <= -2)) {
      rotaryStepDelta += (rotaryAccum > 0) ? 1 : -1;
      rotaryAccum = 0;
    } else if (rotaryAccum >= 4 || rotaryAccum <= -4) {
      rotaryStepDelta += (rotaryAccum > 0) ? 1 : -1;
      rotaryAccum = 0;
    }
  }
}

void handleRotaryEncoder() {
  unsigned long now = millis();

  // 1. Proses Putaran Knop Rotary (Tambah / Kurangi Durasi Timer Masak)
  int32_t steps = 0;
  noInterrupts();
  steps = rotaryStepDelta;
  rotaryStepDelta = 0;
  interrupts();

  if (steps != 0 && currentState != STATE_EMERGENCY) {
    // Jika sebelumnya sedang alarm selesai masak, matikan alarm saat knop diputar
    if (timerExpiredLock) {
      timerExpiredLock = false;
      isBuzzerMuted = false;
    }

    unsigned long elapsedSinceLastTurn = now - lastRotaryStepMillis;
    lastRotaryStepMillis = now;
    rotaryOverlayUntilMillis = now + TIMER_OVERLAY_SHOW_MS;

    int stepCount = abs(steps);
    int dir = (steps > 0) ? 1 : -1;

    for (int i = 0; i < stepCount; i++) {
      int deltaSec = 60; // Default: 1 menit per klik putaran
      if (timerRemainingSec < 60 && (dir > 0 || timerRemainingSec > 0)) {
        // Best practice di bawah 1 menit: langkah 15 detik (15s, 30s, 45s, 60s) untuk demo cepat & rebus kilat
        deltaSec = 15;
      } else if (dir < 0 && timerRemainingSec <= 60) {
        deltaSec = 15;
      } else if (elapsedSinceLastTurn < 110 && timerRemainingSec >= 300) {
        // Akselerasi putaran cepat di atas 5 menit: lompat 5 menit (300 detik)
        deltaSec = 300;
      }

      timerRemainingSec += dir * deltaSec;
      if (timerRemainingSec < 0) timerRemainingSec = 0;
      if (timerRemainingSec > TIMER_MAX_SECONDS) timerRemainingSec = TIMER_MAX_SECONDS;

      // Bulatkan ke kelipatan 60 detik jika di atas 60 detik
      if (timerRemainingSec > 60 && (timerRemainingSec % 60 != 0)) {
        timerRemainingSec = (dir > 0)
            ? ((timerRemainingSec / 60) * 60)
            : (((timerRemainingSec + 59) / 60) * 60);
      }
    }

    if (timerRemainingSec == 0) {
      timerActive = false;
      timerPaused = false;
      timerTargetSec = 0;
    } else if (timerActive) {
      // Jika timer sedang jalan dan pengguna memutar knop untuk menambah waktu
      if (timerRemainingSec > timerTargetSec) {
        timerTargetSec = timerRemainingSec;
      }
      timerLastTickMillis = now;
    } else {
      timerTargetSec = timerRemainingSec;
    }

    Serial.printf("🎛️ [ROTARY KY-040] Durasi Timer Disetel: %02d:%02d (%d detik)\n",
                  timerRemainingSec / 60, timerRemainingSec % 60, timerRemainingSec);
  }

  // 2. Proses Tombol Tekan Knop Rotary (PIN_ROTARY_SW = GPIO 32, Active-LOW)
  bool swPressed = (digitalRead(PIN_ROTARY_SW) == LOW);
  if (swPressed && !rotaryBtnWasPressed) {
    rotaryBtnWasPressed = true;
    rotaryBtnPressStart = now;
    rotaryLongPressHandled = false;
  } else if (swPressed && rotaryBtnWasPressed) {
    unsigned long holdMs = now - rotaryBtnPressStart;
    // Tekan Tahan >= 1.2 Detik: Reset / Batalkan Timer ke 00:00
    if (holdMs >= 1200 && !rotaryLongPressHandled) {
      rotaryLongPressHandled = true;
      timerActive = false;
      timerPaused = false;
      timerRemainingSec = 0;
      timerTargetSec = 0;
      timerExpiredLock = false;
      rotaryOverlayUntilMillis = now + TIMER_OVERLAY_SHOW_MS;
      triggerShortBeep(90);
      Serial.println("🎛️ [ROTARY KY-040] Tahan 1.2s -> Timer Dibatalkan & Direset (00:00).");
      sendTelemetryToFirebase();
    }
  } else if (!swPressed && rotaryBtnWasPressed) {
    unsigned long holdMs = now - rotaryBtnPressStart;
    rotaryBtnWasPressed = false;

    if (!rotaryLongPressHandled && holdMs >= 40 && currentState != STATE_EMERGENCY) {
      rotaryOverlayUntilMillis = now + TIMER_OVERLAY_SHOW_MS;
      triggerShortBeep(40);

      if (timerExpiredLock) {
        // Klik saat alarm selesai masak -> Matikan alarm selesai masak
        timerExpiredLock = false;
        isBuzzerMuted = false;
        Serial.println("🎛️ [ROTARY KY-040] Alarm Selesai Masak Diakui.");
      } else if (!timerActive && timerRemainingSec > 0) {
        // Klik untuk MULAI hitung mundur & buka katup solenoid otomatis
        timerActive = true;
        timerPaused = false;
        timerTargetSec = timerRemainingSec;
        timerLastTickMillis = now;
        manualOverrideActive = false;
        scheduleManualOverrideOpen = true;
        setSolenoid(true);
        Serial.printf("▶️ [ROTARY KY-040] Timer Masak DIMULAI (%02d:%02d) & Katup Dibuka!\n",
                      timerRemainingSec / 60, timerRemainingSec % 60);
      } else if (timerActive) {
        // Klik saat timer sedang berjalan -> Jeda (Pause) / Lanjutkan (Resume)
        timerPaused = !timerPaused;
        timerLastTickMillis = now;
        Serial.printf("⏸️ [ROTARY KY-040] Timer Masak: %s (%02d:%02d)\n",
                      timerPaused ? "DIJEDA (PAUSED)" : "DILANJUTKAN (RESUMED)",
                      timerRemainingSec / 60, timerRemainingSec % 60);
      }
      sendTelemetryToFirebase();
    }
  }
}

void updateCookingTimer() {
  if (!timerActive || timerPaused) return;

  unsigned long now = millis();
  if (now - timerLastTickMillis >= 1000) {
    unsigned long elapsedSec = (now - timerLastTickMillis) / 1000;
    timerLastTickMillis += elapsedSec * 1000;

    if (timerRemainingSec > (int)elapsedSec) {
      timerRemainingSec -= (int)elapsedSec;
    } else {
      // WAKTU HABIS (00:00) -> AUTO CUT-OFF KATUP SOLENOID!
      timerRemainingSec = 0;
      timerActive = false;
      timerPaused = false;
      timerExpiredLock = true;
      timerAlarmStartMillis = now;
      isBuzzerMuted = false;
      currentState = STATE_TIMER_LOCK;
      setSolenoid(false); // Putus aliran gas kompor otomatis!

      enqueueHardwareLog(
        "timer",
        "Timer Masak Selesai — Auto Cut-Off",
        "Hitung mundur timer masak mencapai 00:00 pada unit " + storedDeviceId + ". Aliran gas ditutup otomatis.",
        "TERKUNCI TUTUP"
      );

      Serial.println("\n⏲️ [TIMER MASAK SELESAI] Waktu 00:00 Tercapai! Katup Solenoid Ditutup Otomatis!\n");
      sendTelemetryToFirebase();
    }
  }
}

// ============================================================================
// EVALUASI LOGIKA KESELAMATAN (EDGE-AUTONOMOUS FAILSAFE STATE MACHINE)
// ============================================================================
void evaluateSafetyLogic(const DateTime& now) {
  unsigned long currentMillis = millis();
  bool extremeTempDanger = (dhtValid && temperatureC >= TEMP_EMERGENCY_THRESHOLD);
  bool highTempWarning   = (dhtValid && temperatureC >= TEMP_WARNING_THRESHOLD);

  // 1. Prioritas MUTLAK Tertinggi: BAHAYA DARURAT GAS (>= 400 PPM) ATAU SUHU EKSTREM (>= 55 C)
  // Berada di atas manual override & timer demi menjamin K3 industri
  if (filteredGasPpm >= GAS_EMERGENCY_THRESHOLD || extremeTempDanger) {
    if (!persistenceActive) {
      persistenceActive = true;
      persistenceStartTime = currentMillis;
    } else {
      // Jika kondisi bahaya bertahan >= 2000 ms (atau langsung jika suhu >= 55C), PICU STATUS DARURAT!
      if (extremeTempDanger || (currentMillis - persistenceStartTime >= PERSISTENCE_DURATION_MS)) {
        if (currentState != STATE_EMERGENCY) {
          currentState = STATE_EMERGENCY;
          timerActive = false;
          timerPaused = false;
          setSolenoid(false); // PUTUS KATUP INSTAN < 0.2 DETIK!
          setBuzzer(true);    // BUNYIKAN SIRINE ALARM 12V
          enqueueHardwareLog(
            "danger",
            "DARURAT — Pemutusan Otomatis",
            "Sensor unit " + storedDeviceId + " membaca " + String((int)round(filteredGasPpm)) +
              " PPM, suhu " + String(temperatureC, 1) + "°C. Katup ditutup & sirine aktif.",
            "TERKUNCI TUTUP"
          );
          if (extremeTempDanger) {
            Serial.printf("\n🔥 [DARURAT SUHU PANAS EKSTREM] %.1f C (>= %.1f C)! Katup Diputus Instan!\n\n",
                          temperatureC, TEMP_EMERGENCY_THRESHOLD);
          } else {
            Serial.printf("\n🚨 [DARURAT KEBOCORAN GAS] %.1f PPM! Katup Solenoid Diputus Instan!\n\n",
                          filteredGasPpm);
          }
        }
        return;
      }
    }
  } else {
    // Reset timer persistensi jika kadar gas & suhu turun ke batas aman
    persistenceActive = false;
    if (filteredGasPpm < GAS_WARNING_THRESHOLD && !highTempWarning && currentState == STATE_EMERGENCY) {
      // Udara & suhu dapur kembali bersih/aman, pulihkan status darurat
      currentState = STATE_NORMAL;
      isBuzzerMuted = false;
      warningLogSentThisEpisode = false;
      setBuzzer(false);
      enqueueHardwareLog(
        "normal",
        "Kondisi Membaik",
        "Kadar gas & suhu unit " + storedDeviceId + " kembali normal. Sistem pengaman siap.",
        valveIsOpen ? "TERBUKA" : "TUTUP"
      );
      Serial.println("[INFO] Kadar gas & suhu dapur telah normal kembali. Sistem dipulihkan.");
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

  // 3. Prioritas Ketiga: Penguncian Otomatis Saat Timer Masak Habis (00:00)
  if (timerExpiredLock) {
    currentState = STATE_TIMER_LOCK;
    setSolenoid(false);
    setBuzzer(false); // Nada selesai masak ditangani oleh soundBuzzerAlarm() selama 10 detik
    return;
  }

  // 4. Prioritas Keempat: REMBESAN GAS HALUS (200-399 PPM) ATAU SUHU WASPADA (45-54.9 C)
  if (filteredGasPpm >= GAS_WARNING_THRESHOLD || highTempWarning) {
    if (currentState != STATE_WARNING && (!warningLogSentThisEpisode || currentMillis - lastWarningLogMillis >= 30000UL)) {
      warningLogSentThisEpisode = true;
      lastWarningLogMillis = currentMillis;
      enqueueHardwareLog(
        "warning",
        "Waspada — Indikasi Rembesan",
        "Unit " + storedDeviceId + " melewati ambang waspada (" + String((int)round(filteredGasPpm)) +
          " PPM / " + String(temperatureC, 1) + "°C).",
        valveIsOpen ? "TERBUKA" : "TUTUP"
      );
    }
    currentState = STATE_WARNING;
    if (currentMillis - warningChirpMillis >= 2500) {
      warningChirpMillis = currentMillis;
      triggerShortBeep(60);
    }
    return;
  }
  warningLogSentThisEpisode = false;

  // 5. Prioritas Kelima: CEK JADWAL OPERASIONAL TOKO (RTC DS3231 / Waktu Tersinkron)
  // Jika timer masak sedang aktif atau operator baru membuka manual di luar jam jadwal, izinkan tetap menyala
  if ((rtcFound || softClockSynced) && scheduleEnabled && !timerActive) {
    int currentMinutes = now.hour() * 60 + now.minute();
    int openMinutes = scheduleOpenHour * 60 + scheduleOpenMinute;
    int closeMinutes = scheduleCloseHour * 60 + scheduleCloseMinute;

    // Cek apakah hari ini termasuk hari aktif (dayOfTheWeek: 0=Minggu .. 6=Sabtu)
    uint8_t dow = now.dayOfTheWeek() % 7;
    bool isDayActive = ((scheduleActiveDaysMask & (1 << dow)) != 0);

    bool isStoreOpen = false;
    if (isDayActive) {
      if (closeMinutes > openMinutes) {
        isStoreOpen = (currentMinutes >= openMinutes && currentMinutes < closeMinutes);
      } else {
        isStoreOpen = (currentMinutes >= openMinutes || currentMinutes < closeMinutes);
      }
    }

    if (isStoreOpen) {
      // Saat toko sudah masuk jam buka normal, bersihkan flag override jadwal sementara
      scheduleManualOverrideOpen = false;
    } else if (!scheduleManualOverrideOpen) {
      if (currentState != STATE_SCHEDULED_LOCK) {
        currentState = STATE_SCHEDULED_LOCK;
        setSolenoid(false); // Kunci katup saat kios tutup
        setBuzzer(false);
        char schedSpan[20];
        snprintf(schedSpan, sizeof(schedSpan), "%02d:%02d-%02d:%02d",
                 scheduleOpenHour, scheduleOpenMinute, scheduleCloseHour, scheduleCloseMinute);
        enqueueHardwareLog(
          "schedule",
          "Jadwal Bertindak — Toko Tutup (Katup Ditutup)",
          "Di luar jam operasional (" + String(schedSpan) + "). Sistem mengunci aliran gas otomatis.",
          "TERKUNCI TUTUP",
          "action_close",
          activeScheduleSettingLogId
        );
        Serial.printf("[JADWAL] Kios tutup (Pukul %02d:%02d). Katup dikunci otomatis oleh RTC.\n",
                      now.hour(), now.minute());
      }
      return;
    }
  }

  // 6. Kondisi Normal: Dapur Aman & Jam Operasional -> Katup Terbuka
  bool wasScheduledLocked = (currentState == STATE_SCHEDULED_LOCK);
  currentState = STATE_NORMAL;
  setSolenoid(true);
  setBuzzer(false);
  if (wasScheduledLocked && !scheduleManualOverrideOpen) {
    char schedSpan[20];
    snprintf(schedSpan, sizeof(schedSpan), "%02d:%02d-%02d:%02d",
             scheduleOpenHour, scheduleOpenMinute, scheduleCloseHour, scheduleCloseMinute);
    enqueueHardwareLog(
      "schedule",
      "Jadwal Bertindak — Toko Buka (Katup Dibuka)",
      "Memasuki jam operasional (" + String(schedSpan) + "). Sistem membuka kembali aliran gas otomatis.",
      "TERBUKA",
      "action_open",
      activeScheduleSettingLogId
    );
  }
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
      triggerShortBeep(40);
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
        // Tahan 2.5s - 8s: Toggle Manual Override (Buka / Tutup Katup)
        if (timerExpiredLock || currentState == STATE_SCHEDULED_LOCK) {
          timerExpiredLock = false;
          manualOverrideActive = false;
          scheduleManualOverrideOpen = true;
          enqueueHardwareLog(
            "manual",
            "Katup Dibuka dari Perangkat",
            "Katup gas dibuka melalui tombol fisik pada unit SIGAS (" + storedDeviceId + ").",
            "TERBUKA"
          );
          Serial.println(">>> [TOMBOL] Katup Dibuka Kembali (Override Kunci Timer/Jadwal) <<<");
        } else {
          manualOverrideActive = !manualOverrideActive;
          if (!manualOverrideActive) {
            scheduleManualOverrideOpen = true;
          }
          enqueueHardwareLog(
            "manual",
            manualOverrideActive ? "Katup Ditutup dari Perangkat" : "Katup Dibuka dari Perangkat",
            "Perubahan status katup dilakukan lewat tombol fisik ESP32 (" + storedDeviceId + ").",
            manualOverrideActive ? "TERKUNCI TUTUP" : "TERBUKA"
          );
          Serial.printf(">>> [TOMBOL] Manual Override: %s <<<\n",
                        manualOverrideActive ? "AKTIF (KATUP DITUTUP)" : "NON-AKTIF (KATUP DIBUKA)");
        }
        sendTelemetryToFirebase();
      } else if (duration >= 50) {
        // Klik Singkat: Mute Buzzer saat Darurat atau Akui Alarm Timer Selesai
        if (currentState == STATE_EMERGENCY) {
          isBuzzerMuted = !isBuzzerMuted;
          Serial.printf(">>> [TOMBOL] Sirine Buzzer: %s <<<\n",
                        isBuzzerMuted ? "MUTED (DIBISUKAN)" : "AKTIF KEMBALI");
          sendTelemetryToFirebase();
        } else if (timerExpiredLock) {
          isBuzzerMuted = true;
          Serial.println(">>> [TOMBOL] Bunyi Alarm Timer Selesai Dibisukan <<<");
          sendTelemetryToFirebase();
        }
      }
    }
  }
}

// ============================================================================
// ANTARMUKA GRAFIS LAYAR OLED 0.96" SSD1306 (DASHBOARD REAL-TIME)
// ============================================================================
void drawOledCentered(int16_t y, const String& text) {
  if (text.length() == 0) return;
  int16_t x1, y1;
  uint16_t w, h;
  display.getTextBounds(text, 0, y, &x1, &y1, &w, &h);
  int16_t x = ((SCREEN_WIDTH - (int16_t)w) / 2) - x1;
  if (x < 0) x = 0;
  display.setCursor(x, y);
  display.print(text);
}

void drawOledRightAligned(int16_t rightX, int16_t y, const String& text) {
  if (text.length() == 0) return;
  int16_t x1, y1;
  uint16_t w, h;
  display.getTextBounds(text, 0, y, &x1, &y1, &w, &h);
  int16_t x = rightX - (int16_t)w - x1;
  if (x < 0) x = 0;
  display.setCursor(x, y);
  display.print(text);
}

void drawOledBanner(bool inverted, const String& text) {
  if (inverted) {
    display.fillRect(0, 0, 128, 14, SSD1306_WHITE);
    display.setTextColor(SSD1306_BLACK, SSD1306_WHITE);
  } else {
    display.drawRect(0, 0, 128, 14, SSD1306_WHITE);
    display.setTextColor(SSD1306_WHITE);
  }
  drawOledCentered(3, text);
}

void renderOled(const String& timeStr) {
  if (!oledFound) return;

  display.clearDisplay();
  display.setTextSize(1);
  display.setTextWrap(false);
  unsigned long nowMillis = millis();
  char buf[28];

  // 1. Header Banner Dinamis sesuai State Machine (Y=0..13, pas zona Kuning OLED Dual-Color)
  switch (currentState) {
    case STATE_NORMAL:
      if (timerActive) {
        snprintf(buf, sizeof(buf),
                 timerPaused ? "TIMER JEDA %02d:%02d" : "TIMER MASAK %02d:%02d",
                 timerRemainingSec / 60, timerRemainingSec % 60);
        drawOledBanner(true, String(buf));
      } else {
        drawOledBanner(true, "SIGAS | KONDISI AMAN");
      }
      break;

    case STATE_WARNING:
      if (dhtValid && temperatureC >= TEMP_WARNING_THRESHOLD && filteredGasPpm < GAS_WARNING_THRESHOLD) {
        drawOledBanner(false, "WASPADA: SUHU PANAS");
      } else {
        drawOledBanner(false, "WASPADA: GAS REMBES");
      }
      break;

    case STATE_EMERGENCY: {
      bool invertBanner = ((nowMillis / 300) % 2 == 0);
      if (dhtValid && temperatureC >= TEMP_EMERGENCY_THRESHOLD && filteredGasPpm < GAS_EMERGENCY_THRESHOLD) {
        drawOledBanner(invertBanner, "! BAHAYA SUHU >55C !");
      } else {
        drawOledBanner(invertBanner, "! BAHAYA GAS BOCOR !");
      }
      break;
    }

    case STATE_SCHEDULED_LOCK:
      drawOledBanner(true, "SIGAS | TOKO TUTUP");
      break;

    case STATE_MANUAL_OVERRIDE:
      drawOledBanner(true, "OVERRIDE: CUT-OFF");
      break;

    case STATE_TIMER_LOCK:
      drawOledBanner(((nowMillis / 400) % 2 == 0), "TIMER HABIS: TUTUP!");
      break;

    default:
      break;
  }

  display.setTextColor(SSD1306_WHITE);

  // 2. Pembacaan Sensor Gas (X=2..73) & Badge Status Rata-Kanan (X>=90..125)
  display.setCursor(2, 17);
  snprintf(buf, sizeof(buf), "GAS:%4d PPM", (int)filteredGasPpm);
  display.print(buf);

  String gasBadge;
  if (currentState == STATE_EMERGENCY) {
    gasBadge = "BAHAYA";
  } else if (currentState == STATE_WARNING) {
    gasBadge = "WASPD";
  } else if (currentState == STATE_TIMER_LOCK) {
    gasBadge = "HABIS";
  } else if (currentState == STATE_SCHEDULED_LOCK) {
    gasBadge = "KUNCI";
  } else if (currentState == STATE_MANUAL_OVERRIDE) {
    gasBadge = "MANUL";
  } else {
    gasBadge = "[AMAN]";
  }
  drawOledRightAligned(126, 17, gasBadge);

  // 3. Progress Bar Grafik Kadar Gas (0 - 1000 PPM, Y=26..31)
  display.drawRect(2, 26, 124, 6, SSD1306_WHITE);
  int barW = map(constrain((int)filteredGasPpm, 0, 1000), 0, 1000, 0, 120);
  if (barW > 0) {
    display.fillRect(4, 28, barW, 2, SSD1306_WHITE);
  }

  // 4. Status Katup Solenoid (Pill X=40..79) & Buzzer dengan Prefix (X>=84..125)
  display.setCursor(2, 35);
  display.print("KATUP:");
  const char* valveLabel = valveIsOpen ? "BUKA" : "TUTUP";
  if (valveIsOpen) {
    display.fillRect(40, 34, 40, 9, SSD1306_WHITE);
    display.setTextColor(SSD1306_BLACK, SSD1306_WHITE);
  } else {
    display.drawRect(40, 34, 40, 9, SSD1306_WHITE);
    display.setTextColor(SSD1306_WHITE);
  }
  int16_t vx1, vy1;
  uint16_t vw, vh;
  display.getTextBounds(valveLabel, 0, 35, &vx1, &vy1, &vw, &vh);
  display.setCursor(40 + ((40 - (int16_t)vw) / 2) - vx1, 35);
  display.print(valveLabel);

  display.setTextColor(SSD1306_WHITE);
  String bzText;
  if (currentState == STATE_EMERGENCY) {
    bzText = isBuzzerMuted ? "BZ:MUTE" : "BZ:ALRM";
  } else if (timerExpiredLock && (nowMillis - timerAlarmStartMillis < TIMER_ALARM_DURATION_MS)) {
    bzText = "BZ:DONE";
  } else {
    bzText = "BZ:OFF";
  }
  drawOledRightAligned(126, 35, bzText);

  // 5. Overlay Pengaturan Rotary Timer (2.5 detik) ATAU Data Lingkungan DHT22 Utuh (Y=45..51)
  if (nowMillis < rotaryOverlayUntilMillis) {
    if (timerRemainingSec == 0) {
      drawOledCentered(45, "TIMER: 00:00 [OFF]");
    } else if (!timerActive) {
      snprintf(buf, sizeof(buf), "SET %02d:%02d [KLIK=ON]",
               timerRemainingSec / 60, timerRemainingSec % 60);
      drawOledCentered(45, String(buf));
    } else {
      snprintf(buf, sizeof(buf), "TMR %02d:%02d [%s]",
               timerRemainingSec / 60, timerRemainingSec % 60,
               timerPaused ? "JEDA" : "AKTIF");
      drawOledCentered(45, String(buf));
    }
  } else if (dhtValid) {
    display.setCursor(2, 45);
    snprintf(buf, sizeof(buf), "%.1f C | %.0f%% RH", temperatureC, humidityPercent);
    display.print(buf);
  } else {
    display.setCursor(2, 45);
    display.print("DHT: Membaca...");
  }

  // 6. Garis Pemisah (Y=53), Jam RTC, ID Unit & Status Wi-Fi (Y=55..61, Margin Bawah 2 px)
  display.drawLine(0, 53, 128, 53, SSD1306_WHITE);
  display.setCursor(2, 55);
  display.print(timeStr);

  String wifiTag = (WiFi.status() == WL_CONNECTED) ? "[ON]" : "[--]";
  drawOledRightAligned(126, 55, wifiTag);

  if (storedDeviceId.length() > 0) {
    int16_t tx1, ty1, wx1, wy1, idx1, idy1;
    uint16_t tw, th, ww, wh, idw, idh;
    display.getTextBounds(timeStr, 2, 55, &tx1, &ty1, &tw, &th);
    display.getTextBounds(wifiTag, 0, 55, &wx1, &wy1, &ww, &wh);
    int16_t wifiStartX = 126 - (int16_t)ww - wx1;
    int16_t gapLeft = tx1 + (int16_t)tw + 3;
    int16_t gapRight = wifiStartX - 3;
    display.getTextBounds(storedDeviceId, 0, 55, &idx1, &idy1, &idw, &idh);
    if ((int16_t)idw <= (gapRight - gapLeft)) {
      int16_t idX = gapLeft + ((gapRight - gapLeft) - (int16_t)idw) / 2 - idx1;
      display.setCursor(idX, 55);
      display.print(storedDeviceId);
    }
  }

  display.display();
}

// ============================================================================
// MODE ACCESS POINT, WEB CONFIG & OTA FIRMWARE UPDATE (192.168.4.1 / PORT 3232)
// ============================================================================
String buildOtaHostname(const String& devId) {
  String clean = "";
  for (size_t i = 0; i < devId.length(); i++) {
    char c = (char)tolower((unsigned char)devId[i]);
    if ((c >= 'a' && c <= 'z') || (c >= '0' && c <= '9') || c == '-') {
      clean += c;
    } else {
      clean += '-';
    }
  }
  while (clean.startsWith("-")) clean.remove(0, 1);
  while (clean.endsWith("-")) clean.remove(clean.length() - 1);
  if (clean.length() == 0) clean = "unit";
  return "sigas-" + clean;
}

void enterOtaSafetyCutOff() {
  // Putuskan katup gas & bisukan sirine agar aman 100% selama penulisan flash OTA
  setSolenoid(false);
  setBuzzer(false);
  detachInterrupt(digitalPinToInterrupt(PIN_ROTARY_CLK));
  detachInterrupt(digitalPinToInterrupt(PIN_ROTARY_DT));
}

void renderConfigPortalOled() {
  if (!oledFound) return;
  display.clearDisplay();
  display.setTextSize(1);
  display.setTextWrap(false);
  drawOledBanner(true, "SETUP & OTA PORTAL");

  display.setTextColor(SSD1306_WHITE);
  display.setCursor(2, 16);
  display.print("AP  : " AP_SETUP_SSID);
  display.setCursor(2, 26);
  display.print("Pass: " AP_SETUP_PASSWORD);
  display.setCursor(2, 36);
  display.print("Web : 192.168.4.1");
  display.setCursor(2, 46);
  if (portalStaActive && WiFi.status() == WL_CONNECTED) {
    display.print("STA : " + WiFi.localIP().toString());
  } else {
    display.print("OTA : Port " + String(OTA_PORT));
  }
  display.setCursor(2, 55);
  display.print("FW " FW_VERSION " [" + storedDeviceId + "]");
  display.display();
}

void renderOtaProgressOled(const String& sourceLabel, size_t progress, size_t total, bool force) {
  if (!oledFound) return;
  int pct = (total > 0) ? (int)((uint64_t)progress * 100ULL / (uint64_t)total) : -1;
  if (pct > 100) pct = 100;

  unsigned long now = millis();
  if (!force) {
    if (total > 0) {
      if (pct == lastOtaOledPct) return;
      if (pct < 100 && (pct % 5 != 0) && (now - lastOtaOledMillis < 500)) return;
    } else {
      if (now - lastOtaOledMillis < 500) return;
    }
  }
  lastOtaOledPct = pct;
  lastOtaOledMillis = now;

  display.clearDisplay();
  display.setTextSize(1);
  display.setTextWrap(false);
  drawOledBanner(true, "UPDATE FIRMWARE OTA");

  display.setTextColor(SSD1306_WHITE);
  display.setCursor(2, 18);
  display.print("Sumber : " + sourceLabel);

  display.setCursor(2, 29);
  if (total > 0) {
    display.printf("Progres: %3d%% (%u KB)", pct, (unsigned)(progress / 1024));
  } else {
    display.printf("Progres: %u KB", (unsigned)(progress / 1024));
  }

  display.drawRect(4, 41, 120, 10, SSD1306_WHITE);
  if (total > 0) {
    int fillW = (116 * pct) / 100;
    if (fillW > 0) {
      display.fillRect(6, 43, fillW, 6, SSD1306_WHITE);
    }
  } else {
    int animX = 6 + (int)((now / 80) % 90);
    display.fillRect(animX, 43, 24, 6, SSD1306_WHITE);
  }

  drawOledCentered(55, "Jangan matikan daya!");
  display.display();
}

void renderOtaResultOled(bool success, const String& msg) {
  if (!oledFound) return;
  display.clearDisplay();
  display.setTextSize(1);
  display.setTextWrap(false);
  drawOledBanner(success, success ? "OTA UPDATE SUKSES" : "! OTA UPDATE GAGAL !");
  display.setTextColor(SSD1306_WHITE);
  drawOledCentered(24, msg);
  drawOledCentered(44, success ? "Memulai ulang ESP32.." : "Silakan coba lagi");
  display.display();
}

void setupArduinoOta() {
  otaHostname = buildOtaHostname(storedDeviceId);
  ArduinoOTA.setPort(OTA_PORT);
  ArduinoOTA.setHostname(otaHostname.c_str());
  ArduinoOTA.setPassword(OTA_PASSWORD);
  ArduinoOTA.setRebootOnSuccess(true);

  ArduinoOTA.onStart([]() {
    String kind = (ArduinoOTA.getCommand() == U_FLASH) ? "Firmware" : "Filesystem";
    otaUpdateInProgress = true;
    lastOtaOledPct = -1;
    lastOtaOledMillis = 0;
    enterOtaSafetyCutOff();
    Serial.printf("\n[OTA] Memulai update %s via ArduinoOTA (Katup ditutup aman)...\n", kind.c_str());
    renderOtaProgressOled("ArduinoOTA", 0, 100, true);
  });

  ArduinoOTA.onEnd([]() {
    Serial.println("\n[OTA] Update ArduinoOTA selesai! Memulai ulang perangkat...");
    renderOtaResultOled(true, "Firmware Terpasang!");
    for (int i = 0; i < 2; i++) {
      digitalWrite(PIN_RELAY_BUZZER, RELAY_ACTIVE);
      delay(70);
      digitalWrite(PIN_RELAY_BUZZER, RELAY_INACTIVE);
      delay(70);
    }
  });

  ArduinoOTA.onProgress([](unsigned int progress, unsigned int total) {
    static int lastSerialPct = -1;
    int pct = (total > 0) ? (int)((uint64_t)progress * 100ULL / (uint64_t)total) : 0;
    if (pct != lastSerialPct && (pct % 10 == 0 || pct == 100)) {
      lastSerialPct = pct;
      Serial.printf("[OTA] Progres: %u%%\n", pct);
    }
    renderOtaProgressOled("ArduinoOTA", progress, total, false);
  });

  ArduinoOTA.onError([](ota_error_t error) {
    otaUpdateInProgress = false;
    const char* errText = "Error Tidak Diketahui";
    if (error == OTA_AUTH_ERROR) errText = "Password Salah (Auth)";
    else if (error == OTA_BEGIN_ERROR) errText = "Begin Gagal (Partisi)";
    else if (error == OTA_CONNECT_ERROR) errText = "Koneksi Terputus";
    else if (error == OTA_RECEIVE_ERROR) errText = "Gagal Terima Data";
    else if (error == OTA_END_ERROR) errText = "Finalisasi Flash Gagal";
    Serial.printf("[OTA ERROR %u] %s\n", (unsigned)error, errText);
    renderOtaResultOled(false, String(errText));
    delay(2500);
  });

  ArduinoOTA.begin();
  MDNS.addService("http", "tcp", 80);
  Serial.printf("  [OTA] ArduinoOTA Aktif  : %s.local:%d (Auth: %s)\n",
                otaHostname.c_str(), OTA_PORT, OTA_PASSWORD);
}

void startConfigPortal() {
  configPortalActive = true;
  otaUpdateInProgress = false;
  currentState = STATE_CONFIG_PORTAL;

  // Safety: tutup katup gas & matikan buzzer saat memasuki Mode Setup / OTA
  setSolenoid(false);
  setBuzzer(false);
  Firebase.reconnectWiFi(false);

  // Pertahankan koneksi Wi-Fi router tanpa auto-scan jika sebelumnya sudah terhubung,
  // agar OTA bisa lewat Hotspot SIGAS-Setup (192.168.4.1) MAUPUN jaringan Wi-Fi yang sama.
  portalStaActive = (WiFi.status() == WL_CONNECTED);
  if (portalStaActive) {
    int32_t staChan = WiFi.channel();
    if (staChan < 1 || staChan > 13) staChan = 6;
    WiFi.setAutoReconnect(false);
    WiFi.mode(WIFI_AP_STA);
    WiFi.softAP(AP_SETUP_SSID, AP_SETUP_PASSWORD, staChan);
  } else {
    WiFi.disconnect(true);
    delay(100);
    WiFi.mode(WIFI_AP);
    WiFi.softAP(AP_SETUP_SSID, AP_SETUP_PASSWORD);
  }

  IPAddress apIP = WiFi.softAPIP();
  dnsServer.start(DNS_PORT, "*", apIP); // Captive Portal Redirect

  Serial.println("==================================================");
  Serial.printf("  HOTSPOT RESMI AKTIF : %s\n", AP_SETUP_SSID);
  Serial.printf("  PASSWORD HOTSPOT    : %s\n", AP_SETUP_PASSWORD);
  Serial.printf("  BUKA BROWSER HP KE  : http://%s\n", apIP.toString().c_str());
  if (portalStaActive && WiFi.status() == WL_CONNECTED) {
    Serial.printf("  IP ROUTER WI-FI STA : http://%s\n", WiFi.localIP().toString().c_str());
  }
  Serial.printf("  FIRMWARE AKTIF      : v%s (Slot OTA: %u KB)\n",
                FW_VERSION, (unsigned)(ESP.getFreeSketchSpace() / 1024));
  Serial.println("==================================================");

  server.on("/", HTTP_GET, handleWebRoot);
  server.on("/save", HTTP_POST, handleWebSave);
  server.on("/update", HTTP_GET, handleWebUpdatePage);
  server.on("/update", HTTP_POST, handleWebUpdateDone, handleWebUpdateUpload);
  server.on("/test", HTTP_GET, handleWebTestValve);
  server.on("/cal", HTTP_GET, handleWebCalibrate);
  server.on("/exit", HTTP_GET, handleWebExit);
  server.onNotFound(handleWebRoot); // Redirect captive portal
  server.begin();

  setupArduinoOta();
  renderConfigPortalOled();
}

String htmlEscape(const String& raw) {
  String out;
  out.reserve(raw.length() + 8);
  for (size_t i = 0; i < raw.length(); i++) {
    char c = raw[i];
    if (c == '&') out += "&amp;";
    else if (c == '<') out += "&lt;";
    else if (c == '>') out += "&gt;";
    else if (c == '"') out += "&quot;";
    else if (c == '\'') out += "&#39;";
    else out += c;
  }
  return out;
}

void sendWebStatusPage(int httpCode, const String& title, const String& heading,
                       const String& bodyHtml, bool isAccentTeal, bool showBackLink) {
  const char* accent = isAccentTeal ? "#10A88A" : "#0B4F9C";
  String page;
  page.reserve(900);
  page = "<!DOCTYPE html><html lang='id'><head><meta charset='utf-8'>"
    "<meta name='viewport' content='width=device-width,initial-scale=1'>"
    "<title>" + htmlEscape(title) + "</title>"
    "<style>"
    "*{box-sizing:border-box}"
    "body{font-family:system-ui,-apple-system,sans-serif;background:#F1F6FC;margin:0;padding:24px;color:#1F2937}"
    ".card{max-width:380px;margin:40px auto;background:#FFFFFF;border:1px solid #E2ECF7;border-radius:14px;padding:24px;text-align:center}"
    ".tag{display:inline-block;padding:4px 10px;border-radius:99px;font-size:11px;font-weight:700;letter-spacing:.4px;color:#FFFFFF;background:" + String(accent) + "}"
    "h2{margin:12px 0 8px;font-size:18px;color:" + String(accent) + "}"
    "p{margin:6px 0;font-size:13px;line-height:1.5;color:#4B5563}"
    "a{display:inline-block;margin-top:14px;padding:10px 18px;border-radius:10px;background:#0B4F9C;color:#FFFFFF;text-decoration:none;font-size:13px;font-weight:600}"
    "</style></head><body><div class='card'>"
    "<span class='tag'>" + String(isAccentTeal ? "SIGAS OK" : "SIGAS INFO") + "</span>"
    "<h2>" + htmlEscape(heading) + "</h2>" + bodyHtml +
    (showBackLink ? "<a href='/'>Kembali ke Portal</a>" : "") +
    "</div></body></html>";
  server.send(httpCode, "text/html; charset=utf-8", page);
}

void handleWebRoot() {
  size_t maxOtaKb = ESP.getFreeSketchSpace() / 1024;
  String safeDev = htmlEscape(storedDeviceId);
  String safeSsid = htmlEscape(storedSsid);
  String safePass = htmlEscape(storedPassword);
  String safePin = htmlEscape(storedPairingPin);
  String staInfoLine = (portalStaActive && WiFi.status() == WL_CONNECTED)
    ? ("<div class='kv'><span>IP Wi-Fi</span><b>" + WiFi.localIP().toString() + " (" + otaHostname + ".local)</b></div>")
    : "";

  String html;
  html.reserve(6200);
  html = "<!DOCTYPE html><html lang='id'><head><meta charset='utf-8'>"
    "<meta name='viewport' content='width=device-width,initial-scale=1'>"
    "<title>SIGAS Setup - " + safeDev + "</title>"
    "<style>"
    "*{box-sizing:border-box}"
    "body{font-family:system-ui,-apple-system,sans-serif;background:#F1F6FC;margin:0;padding:14px;color:#1F2937}"
    ".wrap{max-width:420px;margin:0 auto;background:#FFFFFF;border:1px solid #E2ECF7;border-radius:14px;padding:18px}"
    ".hdr{display:flex;justify-content:space-between;align-items:center;padding-bottom:12px;border-bottom:1px solid #E2ECF7}"
    ".hdr h1{margin:0;font-size:17px;color:#0B4F9C;font-weight:700}"
    ".meta{font-size:11px;font-weight:700;color:#10A88A}"
    ".box{background:#F1F6FC;border:1px solid #E2ECF7;border-radius:10px;padding:10px 12px;margin-top:12px}"
    ".kv{display:flex;justify-content:space-between;font-size:12px;padding:3px 0}"
    ".kv span{color:#4B5563}.kv b{color:#1F2937}"
    ".sec{margin-top:16px;padding-top:14px;border-top:1px solid #E2ECF7}"
    ".stitle{font-size:12px;font-weight:700;color:#0B4F9C;margin:0 0 8px;letter-spacing:.3px}"
    "label{display:block;font-size:11px;font-weight:600;color:#4B5563;margin:10px 0 4px}"
    "input,select{width:100%;padding:10px;border:1px solid #E2ECF7;border-radius:8px;font-size:13px;color:#1F2937;background:#FFFFFF;outline:none}"
    "input:focus,select:focus{border-color:#0B4F9C}"
    ".btn{width:100%;padding:11px 12px;border:none;border-radius:9px;font-size:13px;font-weight:600;cursor:pointer;margin-top:12px;background:#0B4F9C;color:#FFFFFF}"
    ".btn:disabled{opacity:.55;cursor:not-allowed}"
    ".btn-teal{background:#10A88A;color:#FFFFFF;margin-top:0}"
    ".btn-line{background:#FFFFFF;color:#1F2937;border:1px solid #E2ECF7;margin-top:0}"
    ".row{display:flex;gap:8px;margin-top:6px}"
    ".row a{flex:1;text-decoration:none}"
    ".note{font-size:11px;color:#4B5563;margin:6px 0 0;line-height:1.45}"
    ".pw{display:none;margin-top:10px;background:#F1F6FC;border:1px solid #E2ECF7;border-radius:99px;height:10px;overflow:hidden}"
    ".pb{height:100%;width:0%;background:#10A88A;transition:width .15s}"
    ".om{display:none;margin-top:8px;font-size:12px;font-weight:600;color:#1F2937}"
    "code{font-size:11px;color:#0B4F9C}"
    "</style></head><body><div class='wrap'>"
    "<div class='hdr'><h1>SIGAS Setup</h1><span class='meta'>" + safeDev + " &middot; v" FW_VERSION "</span></div>"
    "<div class='box'>"
    "<div class='kv'><span>Sensor Gas</span><b>" + String((int)filteredGasPpm) + " PPM (R0 " + String(sensorR0, 2) + "k)</b></div>"
    "<div class='kv'><span>Suhu / Katup</span><b>" + String(temperatureC, 1) + "&deg;C &middot; " + (valveIsOpen ? "BUKA" : "TUTUP") + "</b></div>"
    + staInfoLine +
    "</div>"
    "<form method='POST' action='/save'>"
    "<label>Nama Wi-Fi (SSID)</label>"
    "<input type='text' name='ssid' value='" + safeSsid + "' required placeholder='SSID Wi-Fi'>"
    "<label>Kata Sandi Wi-Fi</label>"
    "<input type='password' name='pass' value='" + safePass + "' placeholder='Kosongkan jika terbuka'>"
    "<label>ID Unit</label>"
    "<input type='text' name='dev_id' value='" + safeDev + "' required placeholder='Contoh: U-01'>"
    "<label>Zona Waktu</label>"
    "<select name='tz_off_sec'>"
    "<option value='25200'" + String(timezoneOffsetSec == 25200 ? " selected" : "") + ">WIB (UTC+7)</option>"
    "<option value='28800'" + String(timezoneOffsetSec == 28800 ? " selected" : "") + ">WITA (UTC+8)</option>"
    "<option value='32400'" + String(timezoneOffsetSec == 32400 ? " selected" : "") + ">WIT (UTC+9)</option>"
    "</select>"
    "<p class='note'>PIN Pairing Permanen: <b>" + safePin + "</b></p>"
    "<button type='submit' class='btn'>Simpan &amp; Mulai Ulang</button>"
    "</form>"
    "<div class='sec' id='ota'>"
    "<p class='stitle'>UPDATE FIRMWARE (OTA)</p>"
    "<p class='note'>Slot maksimal: <b>" + String((unsigned long)maxOtaKb) + " KB</b> &middot; PlatformIO OTA: <code>192.168.4.1:" + String(OTA_PORT) + "</code> (Auth: <code>" OTA_PASSWORD "</code>)</p>"
    "<form id='otaForm' method='POST' action='/update' enctype='multipart/form-data'>"
    "<input type='file' id='fwFile' name='firmware' accept='.bin' required style='margin-top:8px;padding:8px'>"
    "<button type='submit' id='otaBtn' class='btn'>Upload &amp; Update Firmware</button>"
    "</form>"
    "<div class='pw' id='otaProgWrap'><div class='pb' id='otaProgBar'></div></div>"
    "<div class='om' id='otaStatus'></div>"
    "<p class='note'>Jika pilih file tidak muncul di pop-up hotspot, buka <b>192.168.4.1</b> di browser.</p>"
    "</div>"
    "<div class='sec'>"
    "<p class='stitle'>KONTROL &amp; PEMELIHARAAN</p>"
    "<div class='row'>"
    "<a href='/test?pos=open'><button type='button' class='btn btn-teal'>Buka Katup</button></a>"
    "<a href='/test?pos=close'><button type='button' class='btn btn-line'>Putus Katup</button></a>"
    "</div>"
    "<div class='row' style='margin-top:8px'>"
    "<a href='/cal'><button type='button' class='btn btn-line'>Kalibrasi R0</button></a>"
    "<a href='/exit'><button type='button' class='btn btn-line'>Keluar Setup</button></a>"
    "</div></div></div>"
    "<script>"
    "(function(){"
    "var f=document.getElementById('otaForm'),fi=document.getElementById('fwFile'),"
    "btn=document.getElementById('otaBtn'),pw=document.getElementById('otaProgWrap'),"
    "pb=document.getElementById('otaProgBar'),st=document.getElementById('otaStatus');"
    "if(!f)return;"
    "f.addEventListener('submit',function(e){"
    "e.preventDefault();"
    "var file=fi.files&&fi.files[0];"
    "if(!file){alert('Pilih file .bin dahulu.');return;}"
    "var fd=new FormData();fd.append('firmware',file);"
    "var x=new XMLHttpRequest();"
    "btn.disabled=true;btn.textContent='Mengunggah...';"
    "pw.style.display='block';st.style.display='block';st.style.color='#1F2937';"
    "pb.style.width='0%';st.textContent='Mengirim '+Math.round(file.size/1024)+' KB... Jangan matikan alat.';"
    "x.upload.onprogress=function(ev){"
    "if(ev.lengthComputable){var p=Math.round((ev.loaded/ev.total)*100);"
    "pb.style.width=p+'%';st.textContent='Progres: '+p+'% ('+Math.round(ev.loaded/1024)+'/'+Math.round(ev.total/1024)+' KB)';}"
    "};"
    "x.onload=function(){"
    "var msg='Gagal memproses firmware.';"
    "try{var j=JSON.parse(x.responseText);if(j&&j.ok){"
    "pb.style.width='100%';st.style.color='#10A88A';"
    "st.textContent=j.message+' Memuat ulang...';"
    "setTimeout(function(){location.reload();},9000);return;"
    "}else if(j&&j.error){msg=j.error;}}catch(err){if(x.status===200){st.style.color='#10A88A';st.textContent='Update selesai, unit restart.';return;}}"
    "st.style.color='#0B4F9C';st.textContent='Gagal: '+msg;btn.disabled=false;btn.textContent='Upload & Update Firmware';"
    "};"
    "x.onerror=function(){st.style.color='#0B4F9C';st.textContent='Koneksi terputus saat upload.';btn.disabled=false;btn.textContent='Upload & Update Firmware';};"
    "x.open('POST','/update?ajax=1&size='+encodeURIComponent(file.size),true);"
    "x.send(fd);"
    "});"
    "})();"
    "</script></body></html>";

  server.send(200, "text/html; charset=utf-8", html);
}

void handleWebUpdatePage() {
  server.sendHeader("Location", "/#ota");
  server.send(303);
}

void handleWebUpdateUpload() {
  HTTPUpload& upload = server.upload();

  if (upload.status == UPLOAD_FILE_START) {
    webOtaUploadOk = false;
    webOtaErrorMsg = "";
    webOtaWritten = 0;
    lastOtaOledPct = -1;
    lastOtaOledMillis = 0;
    String szArg = server.arg("size");
    webOtaExpectedSize = (szArg.length() > 0) ? (size_t)szArg.toInt() : 0;

    if (upload.filename.length() == 0) {
      webOtaErrorMsg = "Tidak ada file firmware .bin yang dipilih.";
      return;
    }

    enterOtaSafetyCutOff();
    otaUpdateInProgress = true;

    size_t maxSpace = ESP.getFreeSketchSpace();
    Serial.printf("\n[WEB-OTA] Mulai unggah: %s | Ekspektasi: %u byte | Slot Maks: %u byte\n",
                  upload.filename.c_str(), (unsigned)webOtaExpectedSize, (unsigned)maxSpace);

    if (webOtaExpectedSize > 0 && webOtaExpectedSize > maxSpace) {
      webOtaErrorMsg = "Ukuran file (" + String((unsigned)(webOtaExpectedSize / 1024)) +
                       " KB) melebihi kapasitas partisi OTA (" + String((unsigned)(maxSpace / 1024)) +
                       " KB).";
      renderOtaResultOled(false, "File > Partisi OTA");
      return;
    }

    size_t targetSize = (webOtaExpectedSize > 0) ? webOtaExpectedSize : UPDATE_SIZE_UNKNOWN;
    if (!Update.begin(targetSize, U_FLASH)) {
      webOtaErrorMsg = String("Update.begin gagal: ") + Update.errorString();
      Serial.printf("[WEB-OTA ERROR] %s\n", webOtaErrorMsg.c_str());
      renderOtaResultOled(false, "Begin OTA Gagal");
      return;
    }

    renderOtaProgressOled("Web Browser", 0, webOtaExpectedSize, true);
  } else if (upload.status == UPLOAD_FILE_WRITE) {
    if (webOtaErrorMsg.length() > 0 || Update.hasError()) return;

    // Validasi header image ESP32 (byte pertama wajib 0xE9) pada chunk pertama
    if (webOtaWritten == 0 && upload.currentSize > 0 && upload.buf[0] != 0xE9) {
      webOtaErrorMsg = "File bukan firmware ESP32 valid (magic byte != 0xE9). Pastikan upload file .bin.";
      Serial.printf("[WEB-OTA ERROR] %s (got 0x%02X)\n", webOtaErrorMsg.c_str(), upload.buf[0]);
      Update.abort();
      renderOtaResultOled(false, "Bukan File .bin!");
      return;
    }

    size_t written = Update.write(upload.buf, upload.currentSize);
    if (written != upload.currentSize) {
      webOtaErrorMsg = String("Gagal menulis flash: ") + Update.errorString();
      Serial.printf("[WEB-OTA ERROR] %s\n", webOtaErrorMsg.c_str());
      Update.abort();
      renderOtaResultOled(false, "Write Flash Gagal");
      return;
    }
    webOtaWritten += written;
    renderOtaProgressOled("Web Browser", webOtaWritten, webOtaExpectedSize, false);
  } else if (upload.status == UPLOAD_FILE_END) {
    if (webOtaErrorMsg.length() == 0 && !Update.hasError()) {
      bool allowRemaining = (webOtaExpectedSize == 0);
      if (webOtaExpectedSize > 0 && webOtaWritten != webOtaExpectedSize) {
        webOtaErrorMsg = "Jumlah byte tidak cocok (" + String((unsigned)webOtaWritten) +
                         " / " + String((unsigned)webOtaExpectedSize) + ").";
        Update.abort();
      } else if (Update.end(allowRemaining)) {
        webOtaUploadOk = true;
        Serial.printf("[WEB-OTA] Update sukses total %u byte! Siap restart...\n", (unsigned)webOtaWritten);
        renderOtaResultOled(true, "Firmware Terpasang!");
        for (int i = 0; i < 2; i++) {
          digitalWrite(PIN_RELAY_BUZZER, RELAY_ACTIVE);
          delay(70);
          digitalWrite(PIN_RELAY_BUZZER, RELAY_INACTIVE);
          delay(70);
        }
      } else {
        webOtaErrorMsg = String("Finalisasi OTA gagal: ") + Update.errorString();
        Serial.printf("[WEB-OTA ERROR] %s\n", webOtaErrorMsg.c_str());
        renderOtaResultOled(false, "Verify OTA Gagal");
      }
    }
    if (!webOtaUploadOk) {
      otaUpdateInProgress = false;
    }
  } else if (upload.status == UPLOAD_FILE_ABORTED) {
    Update.abort();
    webOtaUploadOk = false;
    otaUpdateInProgress = false;
    webOtaErrorMsg = "Unggahan dibatalkan atau koneksi terputus.";
    Serial.println("[WEB-OTA] Unggahan dibatalkan klien.");
    renderOtaResultOled(false, "Upload Terputus");
  }
}

void handleWebUpdateDone() {
  bool isAjax = (server.arg("ajax") == "1");
  server.sendHeader("Connection", "close");

  if (webOtaUploadOk) {
    if (isAjax) {
      server.send(200, "application/json; charset=utf-8",
                  "{\"ok\":true,\"message\":\"Firmware berhasil diperbarui! ESP32 sedang restart...\"}");
    } else {
      sendWebStatusPage(
        200,
        "SIGAS OTA Berhasil",
        "Update Firmware Berhasil",
        "<p>Total <b>" + String((unsigned)(webOtaWritten / 1024)) +
          " KB</b> terpasang. Perangkat sedang memulai ulang otomatis.</p>",
        true,
        false
      );
    }
    delay(1200);
    ESP.restart();
  } else {
    otaUpdateInProgress = false;
    String safeErr = webOtaErrorMsg.length() > 0 ? webOtaErrorMsg : String("Update gagal tanpa pesan.");
    safeErr.replace("\"", "'");
    safeErr.replace("\n", " ");
    if (isAjax) {
      server.send(500, "application/json; charset=utf-8", "{\"ok\":false,\"error\":\"" + safeErr + "\"}");
    } else {
      sendWebStatusPage(
        500,
        "SIGAS OTA Gagal",
        "Update Firmware Gagal",
        "<p>" + htmlEscape(safeErr) + "</p>",
        false,
        true
      );
    }
  }
}

void handleWebSave() {
  String newSsid = server.arg("ssid");
  String newPass = server.arg("pass");
  String newDevId = server.arg("dev_id");
  String newTzStr = server.arg("tz_off_sec");
  newDevId.trim();
  if (newDevId.length() == 0) newDevId = DEFAULT_DEVICE_ID;

  saveWiFiPreferences(newSsid, newPass, newDevId);
  if (newTzStr.length() > 0) {
    saveTimezoneOffsetPreference(newTzStr.toInt());
  }

  sendWebStatusPage(
    200,
    "SIGAS Pengaturan Tersimpan",
    "Pengaturan Berhasil Disimpan",
    "<p>ESP32 sedang memulai ulang dan akan tersambung ke <b>" + htmlEscape(newSsid) + "</b>.</p>"
    "<p style='font-size:12px;color:#4B5563;'>Hubungkan kembali ponsel Anda ke Wi-Fi toko untuk membuka aplikasi SIGAS.</p>",
    true,
    false
  );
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
  sendWebStatusPage(
    200,
    "SIGAS Keluar Setup",
    "Memulai Ulang Perangkat",
    "<p>Mode Setup ditutup. ESP32 kembali ke mode operasi normal.</p>",
    false,
    false
  );
  delay(800);
  ESP.restart();
}

// ============================================================================
// KONEKSI WI-FI & FIREBASE REALTIME DATABASE (NON-BLOCKING)
// ============================================================================
void clearStoredFirebaseAuth() {
  storedFbRefreshToken = "";
  storedFbUid = "";
  prefs.begin("sigas", false);
  prefs.remove("fb_rtok");
  prefs.remove("fb_uid");
  prefs.end();
}

void persistFirebaseAuthIfChanged() {
#if ENABLE_FIREBASE_ANON_AUTH
  if (fbConfig.signer.test_mode || fbAuth.token.uid.length() == 0) return;
  const char* rtokPtr = Firebase.getRefreshToken();
  if (!rtokPtr || rtokPtr[0] == '\0') return;
  String latestRtok = String(rtokPtr);
  String latestUid = String(fbAuth.token.uid.c_str());
  if (latestRtok == storedFbRefreshToken && latestUid == storedFbUid) return;

  prefs.begin("sigas", false);
  size_t wTok = prefs.putString("fb_rtok", latestRtok);
  size_t wUid = prefs.putString("fb_uid", latestUid);
  prefs.end();
  if (wTok > 0 && wUid > 0) {
    storedFbRefreshToken = latestRtok;
    storedFbUid = latestUid;
    Serial.printf("[NVS] Refresh token & UID Firebase tersimpan permanen (UID: %s).\n",
                  storedFbUid.c_str());
  }
#endif
}

void configureAndStartFirebase() {
  String dbUrl = FIREBASE_DATABASE_URL;
  if (dbUrl.startsWith("https://")) dbUrl = dbUrl.substring(8);
  if (dbUrl.startsWith("http://")) dbUrl = dbUrl.substring(7);
  while (dbUrl.endsWith("/")) dbUrl = dbUrl.substring(0, dbUrl.length() - 1);

  fbConfig.database_url = dbUrl;
  fbConfig.api_key = FIREBASE_API_KEY;
  fbConfig.timeout.serverResponse = 1500; // Timeout respons cepat agar safety loop tidak delay
  fbConfig.signer.test_mode = false;

#if ENABLE_FIREBASE_ANON_AUTH
  bool authEstablished = false;

  if (storedFbRefreshToken.length() > 0) {
    Serial.println("[FIREBASE] Memulihkan sesi Anonymous Auth persisten dari NVS...");
    Firebase.setIdToken(&fbConfig, "", 0, storedFbRefreshToken.c_str());
    Firebase.begin(&fbConfig, &fbAuth);
    if (fbConfig.signer.tokens.status == token_status_ready && fbAuth.token.uid.length() > 0) {
      authEstablished = true;
      persistFirebaseAuthIfChanged();
      Serial.printf("[FIREBASE] Sesi Anonymous Auth dipulihkan (UID tetap: %s).\n", fbAuth.token.uid.c_str());
    } else {
      int errCode = fbConfig.signer.tokens.error.code;
      Serial.printf("[FIREBASE] Pemulihan token NVS gagal (code=%d, msg=%s).\n",
                    errCode, fbConfig.signer.tokens.error.message.c_str());
      if (errCode >= 400) {
        // Refresh token ditolak server -> hapus token lama agar dapat membuat UID baru
        clearStoredFirebaseAuth();
      } else {
        // Error jaringan sementara: pertahankan refresh_token di NVS & coba ulang nanti
        lastFbAuthRetryMillis = millis();
        firebaseReady = false;
        return;
      }
    }
  }

  if (!authEstablished) {
    if (Firebase.signUp(&fbConfig, &fbAuth, "", "")) {
      Serial.printf("[FIREBASE] Autentikasi Anonymous Auth baru aktif (UID: %s).\n", fbAuth.token.uid.c_str());
      persistFirebaseAuthIfChanged();
      Firebase.begin(&fbConfig, &fbAuth);
    } else {
      int errCode = fbConfig.signer.signupError.code;
      Serial.printf("[FIREBASE] Anonymous Auth gagal (code=%d, %s).\n",
                    errCode, fbConfig.signer.signupError.message.c_str());
      if (errCode < 0) {
        lastFbAuthRetryMillis = millis();
        firebaseReady = false;
        return;
      }
      fbConfig.signer.test_mode = true;
      Firebase.begin(&fbConfig, &fbAuth);
    }
  }
#else
  fbConfig.signer.test_mode = true;
  Firebase.begin(&fbConfig, &fbAuth);
#endif

  Firebase.reconnectWiFi(true);
  firebaseReady = true;
  Serial.printf("[FIREBASE] Siap terhubung ke %s (mode: %s)\n",
                dbUrl.c_str(),
                fbConfig.signer.test_mode ? "TEST_MODE" : "AUTH_UID");
}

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
    configTime(timezoneOffsetSec, 0, "pool.ntp.org", "time.google.com");
    ntpSyncTriggered = true;
    configureAndStartFirebase();
  } else {
    Serial.println("\n[WIFI] Belum terhubung. Beroperasi dalam Failsafe Autonomous Mode.");
  }
}

void retryWiFiNonBlocking() {
  if (WiFi.status() == WL_CONNECTED) {
    if (!ntpSyncTriggered) {
      configTime(timezoneOffsetSec, 0, "pool.ntp.org", "time.google.com");
      ntpSyncTriggered = true;
    }
    if (!firebaseReady) {
      unsigned long now = millis();
      if (lastFbAuthRetryMillis == 0 || (now - lastFbAuthRetryMillis >= 10000)) {
        lastFbAuthRetryMillis = now;
        configureAndStartFirebase();
      }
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
  persistFirebaseAuthIfChanged();

  if (!cloudSessionRegistered) {
    String hwUidPath = "/devices/" + storedDeviceId + "/auth/hardware_uid";
    String authHashPath = "/devices/" + storedDeviceId + "/auth/pin_hash";
    String authPlainPath = "/devices/" + storedDeviceId + "/auth/pin";
    String infoPath = "/devices/" + storedDeviceId + "/info/device_name";
    String cmdPath = "/devices/" + storedDeviceId + "/commands";

    bool hwRegOk = true;
    if (!fbConfig.signer.test_mode && fbAuth.token.uid.length() > 0) {
      hwRegOk = Firebase.RTDB.setString(&fbdoTelemetry, hwUidPath.c_str(), fbAuth.token.uid.c_str());
    }

    String expectedPinHash = computePinHash(storedDeviceId, storedPairingPin);
    bool pinOk = Firebase.RTDB.getString(&fbdoTelemetry, authHashPath.c_str()) &&
                 fbdoTelemetry.stringData() == expectedPinHash;
    if (!pinOk) {
      pinOk = Firebase.RTDB.setString(&fbdoTelemetry, authHashPath.c_str(), expectedPinHash.c_str());
    }

    // Hapus plaintext auth/pin bila masih ada agar PIN tidak terbaca terbuka di RTDB
    Firebase.RTDB.deleteNode(&fbdoTelemetry, authPlainPath.c_str());
    Firebase.RTDB.setString(&fbdoTelemetry, infoPath.c_str(), ("SIGAS Unit " + storedDeviceId).c_str());

    FirebaseJson cleanCmd;
    cleanCmd.set("valve_action", "IDLE");
    cleanCmd.set("timer_action", "IDLE");
    cleanCmd.set("buzzer_mute", false);
    cleanCmd.set("calibrate_mq6", false);
    cleanCmd.set("system_reset", false);
    Firebase.RTDB.updateNode(&fbdoTelemetry, cmdPath.c_str(), &cleanCmd);

    if (hwRegOk && pinOk) {
      cloudSessionRegistered = true;
      Serial.println("[FIREBASE] Identitas hardware, SHA-256 PIN hash & antrean perintah bersih terdaftar di RTDB.");
    } else {
      static unsigned long lastRegErrMillis = 0;
      if (millis() - lastRegErrMillis >= 10000) {
        lastRegErrMillis = millis();
        Serial.printf("[FIREBASE ERROR] Registrasi unit ditolak RTDB: %s\n",
                      fbdoTelemetry.errorReason().c_str());
      }
    }
  }

  String path = "/devices/" + storedDeviceId + "/telemetry";
  FirebaseJson json;

  String safetyStr = "NORMAL";
  if (currentState == STATE_WARNING) safetyStr = "WARNING";
  else if (currentState == STATE_EMERGENCY) safetyStr = "DANGER";
  else if (currentState == STATE_SCHEDULED_LOCK) safetyStr = "SCHEDULE_LOCKED";
  else if (currentState == STATE_MANUAL_OVERRIDE) safetyStr = "MANUAL_OVERRIDE";
  else if (currentState == STATE_TIMER_LOCK) safetyStr = "TIMER_LOCK";

  json.set("gas_ppm", (double)filteredGasPpm);
  json.set("raw_adc", latestRawAdc);
  json.set("mq6_mv", (double)latestMq6Mv);
  json.set("sensor_r0", (double)sensorR0);
  json.set("mq6_valid", mq6SignalValid);
  json.set("temperature", (double)temperatureC);
  json.set("humidity", (double)humidityPercent);
  json.set("dht_valid", dhtValid);
  json.set("rtc_valid", rtcFound);
  json.set("valve_state", valveIsOpen ? "OPEN" : "CLOSED");
  json.set("safety_state", safetyStr);
  json.set("buzzer_active", (buzzerIsActive || (timerExpiredLock && (millis() - timerAlarmStartMillis < TIMER_ALARM_DURATION_MS))) && !isBuzzerMuted);
  json.set("is_buzzer_muted", isBuzzerMuted);
  json.set("timer_active", timerActive);
  json.set("timer_paused", timerPaused);
  json.set("timer_remaining_sec", timerRemainingSec);
  json.set("timer_target_sec", timerTargetSec);
  json.set("timer_expired", timerExpiredLock);
  json.set("tz_offset_sec", (int)timezoneOffsetSec);
  json.set("is_online", true);
  json.set("last_seen", (int)millis());
  json.set("server_ts/.sv", "timestamp");

  if (!Firebase.RTDB.updateNode(&fbdoTelemetry, path.c_str(), &json)) {
    static unsigned long lastTelErrMillis = 0;
    if (millis() - lastTelErrMillis >= 10000) {
      lastTelErrMillis = millis();
      Serial.printf("[FIREBASE ERROR] Gagal push telemetri: %s\n",
                    fbdoTelemetry.errorReason().c_str());
    }
  }
  flushPendingHardwareLogs();
}

// ============================================================================
// POLLING PERINTAH REMOTE KONTROL DARI APLIKASI MOBILE (HP)
// ============================================================================
void pollFirebaseCommands() {
  if (WiFi.status() != WL_CONNECTED || !Firebase.ready() || !cloudSessionRegistered) return;

  String path = "/devices/" + storedDeviceId + "/commands";
  if (Firebase.RTDB.getJSON(&fbdoCmd, path.c_str())) {
    FirebaseJson &json = fbdoCmd.jsonObject();
    FirebaseJsonData data;
    bool stateChanged = false;

    // 1. Eksekusi Perintah Katup Solenoid
    if (json.get(data, "valve_action")) {
      String action = data.to<String>();

      if (action == "CLOSE_MANUAL") {
        Serial.println("\n📲 [REMOTE] Perintah Diterima: TUTUP MANUAL dari Aplikasi.");
        manualOverrideActive = true;
        scheduleManualOverrideOpen = false;
        timerActive = false;
        timerPaused = false;
        setSolenoid(false);
        setBuzzer(false);
        Firebase.RTDB.setString(&fbdoCmd, (path + "/valve_action").c_str(), "IDLE");
        stateChanged = true;
      } else if (action == "OPEN_MANUAL" || action == "OPEN_RESTORE") {
        bool emergencyHazard = (filteredGasPpm >= GAS_EMERGENCY_THRESHOLD) ||
                               (dhtValid && temperatureC >= TEMP_EMERGENCY_THRESHOLD);
        if (emergencyHazard) {
          Serial.println("\n🚫 [REMOTE] PERINTAH BUKA KATUP DITOLAK: Kadar gas/suhu masih di ambang bahaya!");
          setSolenoid(false);
        } else {
          Serial.println("\n📲 [REMOTE] Perintah Diterima: RESET & BUKA KEMBALI KATUP dari Aplikasi.");
          manualOverrideActive = false;
          timerExpiredLock = false;
          scheduleManualOverrideOpen = true;
          currentState = STATE_NORMAL;
          isBuzzerMuted = false;
          setSolenoid(true);
          setBuzzer(false);
        }
        Firebase.RTDB.setString(&fbdoCmd, (path + "/valve_action").c_str(), "IDLE");
        stateChanged = true;
      } else if (action == "CLOSE_EMERGENCY") {
        Serial.println("\n🚨 [REMOTE] Perintah Diterima: TUTUP KATUP DARURAT dari Aplikasi!");
        currentState = STATE_EMERGENCY;
        timerActive = false;
        timerPaused = false;
        setSolenoid(false);
        setBuzzer(true);
        isBuzzerMuted = false;
        Firebase.RTDB.setString(&fbdoCmd, (path + "/valve_action").c_str(), "IDLE");
        stateChanged = true;
      }
    }

    // 2. Eksekusi Perintah Smart Cooking Timer dari Aplikasi Mobile
    if (json.get(data, "timer_action")) {
      String tAction = data.to<String>();
      if (tAction != "IDLE" && tAction.length() > 0 && currentState != STATE_EMERGENCY) {
        int reqDurationSec = timerRemainingSec;
        if (json.get(data, "timer_duration_sec")) {
          reqDurationSec = data.to<int>();
        }
        reqDurationSec = constrain(reqDurationSec, 0, TIMER_MAX_SECONDS);

        if (tAction == "START" && reqDurationSec > 0) {
          timerRemainingSec = reqDurationSec;
          timerTargetSec = reqDurationSec;
          timerActive = true;
          timerPaused = false;
          timerExpiredLock = false;
          timerLastTickMillis = millis();
          rotaryOverlayUntilMillis = millis() + TIMER_OVERLAY_SHOW_MS;
          manualOverrideActive = false;
          scheduleManualOverrideOpen = true;
          currentState = STATE_NORMAL;
          setSolenoid(true);
          triggerShortBeep(45);
          Serial.printf("\n📲 [REMOTE TIMER] Timer Masak DIMULAI dari Aplikasi: %02d:%02d (%d detik)\n",
                        timerRemainingSec / 60, timerRemainingSec % 60, timerRemainingSec);
          stateChanged = true;
        } else if (tAction == "PAUSE") {
          if (!timerActive && reqDurationSec > 0) {
            timerRemainingSec = reqDurationSec;
            if (reqDurationSec > timerTargetSec) timerTargetSec = reqDurationSec;
            timerActive = true;
          }
          timerPaused = true;
          rotaryOverlayUntilMillis = millis() + TIMER_OVERLAY_SHOW_MS;
          triggerShortBeep(35);
          Serial.println("\n📲 [REMOTE TIMER] Timer Masak DIJEDA dari Aplikasi.");
          stateChanged = true;
        } else if (tAction == "RESUME") {
          if (timerRemainingSec <= 0 && reqDurationSec > 0) {
            timerRemainingSec = reqDurationSec;
            if (reqDurationSec > timerTargetSec) timerTargetSec = reqDurationSec;
          }
          if (timerRemainingSec > 0) {
            timerActive = true;
            timerPaused = false;
            timerExpiredLock = false;
            manualOverrideActive = false;
            scheduleManualOverrideOpen = true;
            currentState = STATE_NORMAL;
            setSolenoid(true);
            timerLastTickMillis = millis();
            rotaryOverlayUntilMillis = millis() + TIMER_OVERLAY_SHOW_MS;
            triggerShortBeep(35);
            Serial.println("\n📲 [REMOTE TIMER] Timer Masak DILANJUTKAN dari Aplikasi.");
            stateChanged = true;
          }
        } else if (tAction == "CANCEL") {
          timerActive = false;
          timerPaused = false;
          timerRemainingSec = 0;
          timerTargetSec = 0;
          timerExpiredLock = false;
          rotaryOverlayUntilMillis = millis() + TIMER_OVERLAY_SHOW_MS;
          triggerShortBeep(70);
          Serial.println("\n📲 [REMOTE TIMER] Timer Masak DIBATALKAN / RESET dari Aplikasi.");
          stateChanged = true;
        } else if (tAction == "ACK_EXPIRED") {
          timerActive = false;
          timerPaused = false;
          timerRemainingSec = 0;
          timerTargetSec = 0;
          timerExpiredLock = false;
          isBuzzerMuted = false;
          manualOverrideActive = true;
          scheduleManualOverrideOpen = false;
          setSolenoid(false);
          setBuzzer(false);
          rotaryOverlayUntilMillis = millis() + TIMER_OVERLAY_SHOW_MS;
          triggerShortBeep(50);
          Serial.println("\n📲 [REMOTE TIMER] Alarm Timer Selesai Diakui (Katup Tetap Terkunci Tutup).");
          stateChanged = true;
        } else if (tAction == "SET_DURATION") {
          timerRemainingSec = reqDurationSec;
          if (!timerActive || reqDurationSec > timerTargetSec) {
            timerTargetSec = reqDurationSec;
          }
          if (reqDurationSec == 0) {
            timerActive = false;
            timerPaused = false;
          }
          timerExpiredLock = false;
          timerLastTickMillis = millis();
          rotaryOverlayUntilMillis = millis() + TIMER_OVERLAY_SHOW_MS;
          Serial.printf("\n📲 [REMOTE TIMER] Durasi Timer Diubah dari Aplikasi: %02d:%02d\n",
                        timerRemainingSec / 60, timerRemainingSec % 60);
          stateChanged = true;
        }

        Firebase.RTDB.setString(&fbdoCmd, (path + "/timer_action").c_str(), "IDLE");
      }
    }

    // 3. Eksekusi Perintah Mute Buzzer
    if (json.get(data, "buzzer_mute")) {
      if (data.to<bool>()) {
        isBuzzerMuted = true;
        digitalWrite(PIN_RELAY_BUZZER, RELAY_INACTIVE);
        Serial.println("[REMOTE] Sirine Buzzer dibisukan dari aplikasi mobile.");
        Firebase.RTDB.setBool(&fbdoCmd, (path + "/buzzer_mute").c_str(), false);
        stateChanged = true;
      }
    }

    // 4. Eksekusi Perintah Kalibrasi Ulang MQ-6 Jarak Jauh
    if (json.get(data, "calibrate_mq6")) {
      if (data.to<bool>()) {
        Serial.println("\n📲 [REMOTE] Perintah Kalibrasi Ulang MQ-6 diterima.");
        Firebase.RTDB.setBool(&fbdoCmd, (path + "/calibrate_mq6").c_str(), false);
        calibrateMQ6(true);
        stateChanged = true;
      }
    }

    // 5. Bersihkan bendera system_reset setelah dievaluasi
    if (json.get(data, "system_reset")) {
      if (data.to<bool>()) {
        Firebase.RTDB.setBool(&fbdoCmd, (path + "/system_reset").c_str(), false);
      }
    }

    // 6. PIN unit bersifat tetap bawaan pabrik; bersihkan antrean set_pin usang bila ada tanpa mengubah PIN
    if (json.get(data, "set_pin")) {
      Firebase.RTDB.deleteNode(&fbdoCmd, (path + "/set_pin").c_str());
    }

    if (stateChanged) {
      sendTelemetryToFirebase();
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

    // 0. Sinkronisasi Zona Waktu Dinamis dari Ponsel Pengguna (WIB/WITA/WIT/Internasional)
    if (json.get(data, "tz_offset_sec")) {
      int32_t newOff = (int32_t)data.to<long>();
      saveTimezoneOffsetPreference(newOff);
    }

    // 0b. Catat Parent Log ID Jadwal untuk keterkaitan Sub-Histori Otonom
    if (json.get(data, "setting_log_id")) {
      String logId = data.to<String>();
      logId.trim();
      if (logId.length() > 0) {
        saveScheduleLogIdPreference(logId);
      }
    }

    // 1. Sinkronisasi Jam Real-Time ke Modul RTC DS3231 & Fallback Soft Clock Sesuai Zona Waktu
    if (json.get(data, "sync_rtc_epoch")) {
      time_t epoch = (time_t)data.to<long>();
      if (epoch > 1700000000) {
        int64_t localEpoch = (int64_t)epoch + (int64_t)timezoneOffsetSec;
        setSystemDateTime(DateTime((uint32_t)localEpoch), true);
        Serial.printf("⏰ [RTC] Jam sistem disinkronkan ke %s: %ld\n",
                      formatTimezoneLabel(timezoneOffsetSec).c_str(), (long)localEpoch);
        Firebase.RTDB.deleteNode(&fbdoCmd, (path + "/sync_rtc_epoch").c_str());
      }
    }

    // 2. Baca Bitmask Hari Aktif jika tersedia (Bit 0=Minggu .. Bit 6=Sabtu)
    if (json.get(data, "active_days_mask")) {
      int mask = data.to<int>();
      if (mask >= 0 && mask <= 0x7F) {
        if (scheduleActiveDaysMask != (uint8_t)mask) {
          scheduleActiveDaysMask = (uint8_t)mask;
          prefs.begin("sigas", false);
          prefs.putUChar("sch_days_mask", scheduleActiveDaysMask);
          prefs.end();
        }
      }
    }

    // 3. Baca Jam Buka & Jam Tutup Kios lalu Simpan ke NVS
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
          scheduleManualOverrideOpen = false;
          saveSchedulePreferences(oH, oM, cH, cM, en);
        }
      }
    }
  }
}
