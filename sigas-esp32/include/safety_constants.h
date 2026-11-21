#ifndef SAFETY_CONSTANTS_H
#define SAFETY_CONSTANTS_H

// ============================================================================
// AMBANG BATAS KESELAMATAN SENSOR GAS MQ-6 (Sesuai Proposal Bab 3 & 6)
// ============================================================================
// Nilai PPM (Parts Per Million) Gas LPG:
#define GAS_CLEAN_AIR_MAX_PPM   200.0f  // < 200 PPM: Kondisi Dapur Bersih / Normal
#define GAS_WARNING_THRESHOLD   200.0f  // >= 200 PPM: Waspada Rembesan Halus (Chirp alarm)
#define GAS_EMERGENCY_THRESHOLD 400.0f  // >= 400 PPM: Bahaya Kebocoran (Pemicu Potong Aliran Instan)
#define GAS_CRITICAL_ACTION     1000.0f // 1.000 PPM: Ambang Tindakan Mutlak (~5% LEL LPG)

// Waktu Persistensi (Filter Matematika Pencegah False Alarm Uap Dapur):
// Kadar gas harus berada di atas ambang selama minimal 2000 ms (2 detik) berturut-turut
#define PERSISTENCE_DURATION_MS 2000

// Jumlah sampel rata-rata bergerak (Moving Average Window):
#define MOVING_AVG_WINDOW_SIZE  10

// Parameter Fisika & Batas Aman Kalibrasi Sensor Gas MQ-6:
#define MQ6_VCC_MV               5000.0f // Tegangan referensi pembagi RL sensor MQ-6 (5.0V)
#define MQ6_RL_KOHM              10.0f   // Nilai resistor beban RL modul MQ-6 (kOhm)
#define MQ6_CLEAN_AIR_RATIO      10.0f   // Rasio Rs/R0 di udara bersih sesuai datasheet MQ-6
#define MQ6_MV_MIN_VALID         160.0f  // Di bawah 160 mV = zona mati ADC1 ESP32 / kabel lepas
#define MQ6_R0_DEFAULT_KOHM      10.0f   // Nilai awal aman R0 sebelum kalibrasi NVS
#define MQ6_R0_MIN_KOHM          0.5f    // Batas bawah wajar R0 tersimpan di NVS
#define MQ6_R0_MAX_KOHM          50.0f   // Batas atas wajar R0 tersimpan di NVS
#define MQ6_WARMUP_GRACE_MS      45000UL // Jeda aman sebelum adaptasi drift R0 aktif
#define MQ6_DRIFT_INTERVAL_MS    5000UL  // Interval cek adaptasi drift ringan udara bersih
#define DHT_MAX_FAIL_STREAK      3       // Toleransi gagal baca 1-Wire beruntun sebelum NaN

// ============================================================================
// AMBANG BATAS KESELAMATAN SUHU LINGKUNGAN DAPUR (DHT22)
// ============================================================================
#define TEMP_WARNING_THRESHOLD   45.0f  // >= 45.0 C: Waspada Panas Ekstrem Dapur
#define TEMP_EMERGENCY_THRESHOLD 55.0f  // >= 55.0 C: Bahaya Kebakaran Kompor (Auto Cut-Off)

// ============================================================================
// KONSTANTA SMART TIMER MASAK (ROTARY ENCODER KY-040 & APLIKASI MOBILE)
// ============================================================================
#define TIMER_MAX_SECONDS        86400  // Maksimal 24 jam agar fleksibel
#define TIMER_ALARM_DURATION_MS  10000  // Durasi bunyi penanda selesai masak (10 detik)
#define TIMER_OVERLAY_SHOW_MS    2500   // Tampilkan overlay setel timer di OLED selama 2.5 detik

// ============================================================================
// WAKTU RESPON AKTUATOR SOLENOID VALVE 12V NC (Normally Closed)
// ============================================================================
// Katup Solenoid menutup seketika via gaya pegas mekanis saat daya diputus (< 0.2 detik)
#define VALVE_RESPONSE_TIME_MS  200     // 200 ms: Kecepatan potong aliran gas

// ============================================================================
// INTERVAL SINKRONISASI TELEMETRI KE FIREBASE & LOOP TIMING
// ============================================================================
#define TELEMETRY_INTERVAL_MS   2000    // Kirim data sensor ke Firebase tiap 2 detik
#define COMMAND_CHECK_MS        1000    // Cek perintah kontrol jarak jauh tiap 1 detik
#define SETTINGS_CHECK_MS       5000    // Cek perubahan jadwal / pengaturan tiap 5 detik
#define SENSOR_READ_INTERVAL_MS 100     // Pembacaan sampel ADC gas tiap 100 ms
#define DHT_READ_INTERVAL_MS    2500    // Pembacaan suhu & kelembaban tiap 2.5 detik (min datasheet 2s)
#define OLED_REFRESH_MS         150     // Refresh layar OLED tiap 150 ms

#endif // SAFETY_CONSTANTS_H
