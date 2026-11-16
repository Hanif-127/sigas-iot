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
#define DHT_READ_INTERVAL_MS    1500    // Pembacaan suhu & kelembaban tiap 1.5 detik
#define OLED_REFRESH_MS         150     // Refresh layar OLED tiap 150 ms

#endif // SAFETY_CONSTANTS_H
