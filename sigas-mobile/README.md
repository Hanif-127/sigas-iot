# SIGAS Mobile (Sistem Integrasi Gas Aman)
### Inovasi Lomba STEAMPreneur SMK Tingkat Nasional 2026

Aplikasi Android berbasis **Flutter Material 3** untuk pemantauan kebocoran gas LPG dan kendali katup otomatis regulator kompor UMKM Kuliner secara terpusat dan real-time.

---

## 📱 Fitur Utama Aplikasi Mobile

1. **Tab Beranda (Monitoring & Telemetri Real-time)**:
   - **Profil Kios & Multi-Unit**: Memantau beberapa unit sentra kuliner (`U-01 Warung Rames`, `U-02 Warung Ayam Goreng`, `U-03 Kios Mie`).
   - **Dynamic Safety Banner**: Menampilkan status *Aman & Terkendali* atau *PERINGATAN KEBOCORAN GAS* dengan tombol *Bisukan Buzzer* & *Reset Sistem*.
   - **Radial Gas Gauge 270°**: Visualisasi responsif konsentrasi gas LPG dari sensor MQ-6 (0–1.200 PPM) dengan status pill (*Normal*, *Waspada*, *Bahaya*).
   - **Metrik Lingkungan**: Pembacaan suhu dapur (°C) dan kelembapan ruang (%).
   - **Kendali Katup Gas Manual**: Sakelar buka/tutup katup regulator dengan konfirmasi dialog aman dan **Safety Interlock** (katup dilarang dibuka saat gas masih bahaya).
   - **3 Tingkat Perlindungan Otomatis**: Visualisasi hirarki (*Level 1 Darurat > Level 2 Jadwal > Level 3 Manual*).

2. **Tab Jadwal (Operating Hours & Auto-Lock)**:
   - Sinkronisasi jam operasional buka dan tutup toko ke modul RTC DS3231.
   - TimePicker intuitif untuk jam buka dan jam kunci gas malam hari.
   - Pemilih hari operasional (Senin – Minggu).

3. **Tab Riwayat (Incident & Telemetry Logs)**:
   - **Grafik Rekaman Gas 60 Detik**: Kurva smoothed bezier realtime dengan penanda ambang tindakan kritis (1.000 PPM).
   - Filter kategori kejadian (*Semua, Darurat, Jadwal, Manual*) dan pencarian cepat.
   - **Ekspor CSV**: Generate laporan insiden keselamatan lengkap dengan timestamp dan status katup.

4. **Tab Pengaturan & Pitch Deck Juri**:
   - Status kesehatan perangkat (ESP32, MQ-6, DHT22, Servo TD8120MG 20 kg, RTC DS3231).
   - Tombol **Uji Mandiri (Self-Diagnostic)** pengujian sistem.
   - Modal **Integrasi 5 Pilar STEAM** (Sains, Teknologi, Rekayasa, Seni, Matematika).
   - Modal **Kalkulator Numerasi Bisnis & BEP Simulator** (HPP Rp549.780, Harga Jual Rp850.000, BEP 2 Unit, rasio proteksi aset 6,8%).
   - **Sandbox Skenario Juri**: Menguji 5 skenario instan (*🟢 Normal, 🟡 Rembesan Gas 275 PPM, 🔴 Darurat Kebocoran Gas 680 PPM, 🔥 Overheat 68°C, 🌙 Mode Tutup Toko*).

---

## 🛠️ Struktur Direktori Proyek

```text
lib/
├── main.dart                          # Titik masuk aplikasi & konfigurasi tema Material 3
├── constants/
│   ├── app_colors.dart                # Palet warna Emerald, Alert Red, & Amber
│   └── app_config.dart                # Ambang batas parameter, konstanta HPP & BEP
├── models/
│   ├── kitchen_unit.dart              # Model kios UMKM & status telemetri
│   ├── incident_log.dart              # Model riwayat insiden
│   ├── schedule_model.dart            # Model jadwal operasional
│   └── steam_pillar.dart              # Model penjelasan 5 Pilar STEAM
├── services/
│   └── sigas_service.dart             # Logika hirarki 3 lapis, multi-unit, & telemetri ticker
└── ui/
    ├── screens/
    │   ├── main_navigation_screen.dart # Host navigasi bawah & toast notifikasi
    │   ├── home_tab.dart               # Tampilan beranda telemetri
    │   ├── schedule_tab.dart           # Tampilan jadwal buka/tutup
    │   ├── history_tab.dart            # Tampilan grafik 60s & log insiden
    │   └── settings_tab.dart           # Tampilan kesehatan alat & pitch deck
    └── widgets/
        ├── circular_gas_gauge.dart     # CustomPainter radial gauge 270 derajat
        ├── telemetry_chart_widget.dart # CustomPainter grafik rekaman gas 60 detik
        ├── valve_control_card.dart     # Kartu sakelar katup & safety interlock
        ├── sensor_metrics_row.dart     # Kartu metrik suhu & kelembapan
        ├── hierarchy_card.dart         # Panduan 3 lapis perlindungan
        ├── steam_dialog.dart           # Modal interaktif 5 Pilar STEAM
        ├── bep_calculator_dialog.dart  # Modal kalkulator HPP & simulator BEP
        └── scenario_selector_sheet.dart# Bottom sheet uji skenario dewan juri
```

---

## 🚀 Cara Menjalankan Aplikasi

Pastikan Flutter SDK terpasang di komputer Anda.

1. **Jalankan dependensi**:
   ```bash
   flutter pub get
   ```

2. **Jalankan aplikasi (Emulator / HP Fisik)**:
   ```bash
   flutter run
   ```

3. **Build APK Android Produksi**:
   ```bash
   flutter build apk --release
   ```
   File `.apk` siap diinstal di perangkat pengelola UMKM atau smartphone dewan juri.
