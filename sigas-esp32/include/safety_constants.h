#ifndef SAFETY_CONSTANTS_H
#define SAFETY_CONSTANTS_H

// ============================================================================
// AMBANG BATAS KESELAMATAN SENSOR GAS MQ-6 (Sesuai Proposal Bab 3 & 6)
// ============================================================================
// Nilai PPM (Parts Per Million) Gas LPG:
#define GAS_CLEAN_AIR_MAX_PPM   200.0f  // < 200 PPM: Kondisi Dapur Bersih / Normal
#define GAS_WARNING_THRESHOLD   200.0f  // >= 200 PPM: Waspada Rembesan Halus
#define GAS_EMERGENCY_THRESHOLD 400.0f  // >= 400 PPM: Bahaya Kebocoran (Pemicu Potong Aliran)
#define GAS_CRITICAL_ACTION     1000.0f // 1.000 PPM: Ambang Tindakan Mutlak (~5% LEL LPG)

// Waktu Persistensi (Filter Matematika Pencegah False Alarm Uap Dapur):
// Kadar gas harus berada di atas ambang selama minimal 5000 ms (5 detik) berturut-turut
#define PERSISTENCE_DURATION_MS 5000

// Jumlah sampel rata-rata bergerak (Moving Average Window):
#define MOVING_AVG_WINDOW_SIZE  10

// ============================================================================
// POSISI SUDUT MEKANIS SERVO TD8120MG (Tuas Regulator LPG)
// ============================================================================
#define SERVO_ANGLE_OPEN        0       // 0 Derajat: Aliran Gas Terbuka
#define SERVO_ANGLE_CLOSED      90      // 90 Derajat: Tuas Regulator Diputar Menutup Penuh

// Jeda Chirp Peringatan Sebelum Katup Dibuka Kembali (Pre-Activation Chirp)
#define PRE_OPEN_CHIRP_MS       3000    // Bunyi sirine bip peringatan 3 detik di lokasi

// ============================================================================
// INTERVAL SINKRONISASI TELEMETRI KE FIREBASE
// ============================================================================
#define TELEMETRY_INTERVAL_MS   2000    // Kirim data sensor tiap 2 detik

#endif // SAFETY_CONSTANTS_H
