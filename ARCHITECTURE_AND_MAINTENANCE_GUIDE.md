# 📘 DOKUMENTASI PENGEMBANGAN SISTEM SIGAS (Sistem Proteksi Gas IoT)
> **Standar Arsitektur, Maintenance, Penambahan Fitur, dan Panduan UI/UX**  
> *Target Pengembang: Rekan Pengembang Aplikasi Mobile (Flutter), Firmware (ESP32), & UI/UX Designer*

---

## 📑 Daftar Isi
1. [Ringkasan Eksekutif & Prinsip Desain](#1-ringkasan-eksekutif--prinsip-desain)
2. [Arsitektur Sistem Terintegrasi](#2-arsitektur-sistem-terintegrasi)
3. [Arsitektur Kode & Direktori (Mobile App)](#3-arsitektur-kode--direktori-mobile-app)
4. [Manajemen State & Aliran Data Realtime](#4-manajemen-state--aliran-data-realtime)
5. [Skema Database Firebase & Model Data](#5-skema-database-firebase--model-data)
6. [Panduan Maintenance Rutin & Troubleshooting](#6-panduan-maintenance-rutin--troubleshooting)
7. [Panduan Penambahan Fitur Baru (Step-by-Step)](#7-panduan-penambahan-fitur-baru-step-by-step)
8. [Panduan Modifikasi UI/UX & Design System](#8-panduan-modifikasi-uiux--design-system)
9. [Panduan Pemasangan Aset & Logo SIGAS](#9-panduan-pemasangan-aset--logo-sigas)
10. [Panduan Build, Testing, & Deployment](#10-panduan-build-testing--deployment)
11. [Pinout Hardware & Pengkabelan SIGAS V3.0](#11-pinout-hardware--pengkabelan-sigas-v30)

---

## 1. Ringkasan Eksekutif & Prinsip Desain

Aplikasi ini dibangun untuk memantau keselamatan kompor/regulator gas UMKM secara komersial dan nyata (industri-grade). Prinsip utama yang wajib dipegang teguh oleh seluruh kontributor:

1. **Safety First (Fail-Safe Interlock)**:  
   Aplikasi dan ESP32 tidak boleh mengizinkan katup dibuka kembali jika konsentrasi gas masih berada di ambang bahaya (`gasLevel >= 400 PPM`) atau suhu ruang overheat (`temp >= 55°C`).
2. **Zero "AI Slop" Design**:  
   Hindari tampilan generik (seperti card polos, teks `U-01` tanpa konteks, angka bulat mentah `1, 2, 3`, warna ungu/neon tabrakan). Gunakan visual berkarakter industri (avatar ikon peralatan kompor/dapur, status badge terstandarisasi, dan palet warna kohesif).
3. **Harmonisasi Warna**:  
   - **Warna Utama**: Emerald & Forest Green (`#00A86B`, `#059669`) untuk status normal, aman, dan tombol aksi utama.
   - **Warna Netral**: Slate & Cool Charcoal (`#1E293B`, `#334155`, `#F8FAFC`) untuk background dan typography.
   - **Warna Aksentuasi Khusus (Hanya untuk Indikator)**:
     - 🔴 Carmine Red (`#EF4444` / `#DC2626`): Bahaya darurat / kebocoran gas.
     - 🟡 Amber Warm (`#F59E0B`): Peringatan rembesan gas ringan / sensor pre-heating.

---

## 2. Arsitektur Sistem Terintegrasi

```mermaid
graph TD
    A[Kompor / Regulator Gas UMKM] -->|Pod Satelit MQ-6 via GX12-3 & DHT22| B[ESP32 DevKit V1 Microcontroller]
    B -->|Relay 2-Ch Autocut <1 Detik| C[Solenoid Valve 2W-025-08 12V NC & Sirine SFM-27]
    T[Rotary Encoder KY-040 Timer Masak + Tombol Override 12mm] -->|GPIO 25/26/32 & GPIO 4| B
    B -->|Sinkronisasi Jadwal Tutup Toko| D[Hardware RTC DS3231 & OLED SSD1306]
    B -->|Telemetry & Status Via WiFi| E[(Firebase Realtime Database)]
    E <-->|Sync State & Realtime Stream| F[SigasService State Manager]
    F <-->|UI Consumer / Animated Builders| G[Flutter Mobile App Material 3]
```

### 3 Lapis Proteksi (Safety Hierarchy)
1. **Lapis 1 - Proteksi Fisik Otonom (< 1 Detik)**:  
   ESP32 langsung memutus relay solenoid valve 12V NC (*Normally Closed*) secara mandiri jika MQ-6 mendeteksi kebocoran gas `>= 400 PPM` maupun saat timer masak `KY-040` habis (`00:00`), tanpa menunggu instruksi cloud/aplikasi.
2. **Lapis 2 - Penguncian Jadwal RTC DS3231**:  
   Katup gas otomatis terkunci saat jam tutup toko (contoh: 21:00) berbasis waktu presisi hardware RTC, aman saat ditinggal malam hari.
3. **Lapis 3 - Kendali Jarak Jauh IoT & Pemantauan**:  
   Pengguna dapat membuka/menutup katup dari aplikasi smartphone selama kondisi Lapis 1 & Lapis 2 aman (*Interlock Check*).

---

## 3. Arsitektur Kode & Direktori (Mobile App)

```text
sigas-mobile/
├── android/                   # Konfigurasi native Android & google-services.json
├── assets/
│   └── images/                # Folder logo & aset gambar (sigas_logo.png)
├── lib/
│   ├── constants/
│   │   ├── app_colors.dart    # Token warna (Emerald, Slate, Alert, Status)
│   │   └── app_config.dart    # Ambang batas sensor, konstanta bisnis & safety
│   ├── models/
│   │   ├── kitchen_unit.dart  # Model unit perangkat, status katup, ikon PP
│   │   ├── incident_log.dart  # Model riwayat insiden keselamatan
│   │   └── schedule_model.dart# Model jadwal operasional & auto-lock
│   ├── services/
│   │   └── sigas_service.dart # State management terpusat (ChangeNotifier)
│   └── ui/
│       ├── screens/
│       │   ├── auth_screen.dart           # Login, Register, OTP Email, Profil UMKM
│       │   ├── main_navigation_screen.dart# Host BottomNav & AppBar Logo
│       │   ├── home_tab.dart              # Beranda telemetri, switch unit, pairing
│       │   ├── schedule_tab.dart          # Pengaturan jam operasional & RTC
│       │   ├── history_tab.dart           # Grafik telemetri 60s & log insiden
│       │   └── settings_tab.dart          # Diagnostik hardware, SOP, & profil
│       └── widgets/
│           ├── circular_gas_gauge.dart    # CustomPainter gauge radial 270°
│           ├── hierarchy_card.dart        # Kartu 3 lapis proteksi industri
│           ├── sensor_metrics_row.dart    # Kartu suhu & kelembapan dapur
│           ├── telemetry_chart_widget.dart# Grafik smoothed bezier 60 detik
│           └── valve_control_card.dart    # Sakelar katup & safety interlock
└── pubspec.yaml               # Dependensi & registrasi aset
```

---

## 4. Manajemen State & Aliran Data Realtime

Aplikasi menggunakan pola **Provider / ChangeNotifier** yang terpusat di [`SigasService`](file:///c:/Users/HP/Documents/Lomba/sigas-stempreneur/sigas-mobile/lib/services/sigas_service.dart).

### Tanggung Jawab Utama `SigasService`:
1. **Autentikasi & Akun**:
   - `isLoggedIn`: Status login pengguna asli vs Mode Tamu Demo.
   - `signInWithEmailAndPassword(...)`, `registerWithProfile(...)`, `verifyOtp(...)`.
2. **Multi-Unit Devices & Pairing**:
   - Mengelola daftar unit di `devices` (contoh: `U-01`, `U-02`).
   - `activeUnit`: Unit yang sedang aktif dipantau di layar beranda.
   - `pairDeviceWithPin(...)`: Menautkan unit baru dengan verifikasi PIN keamanan, nama kustom, dan ikon pilihan.
3. **Aliran Data Realtime**:
   - **Mode Akun Nyata**: Berlangganan langsung ke stream Firebase RTDB pada path `devices/{unitId}/telemetry`.
   - **Mode Tamu Demo**: Menjalankan internal ticker (`Timer.periodic`) untuk mensimulasikan fluktuasi sensor kompor secara realistis.
4. **Safety Interlock**:
   - Metode `toggleValve(...)` akan mengevaluasi kondisi sensor sebelum mengubah status katup solenoid:
     ```dart
     if (targetState == ValveState.open && activeUnit.isDanger) {
       // Tolak pembukaan katup demi keselamatan!
       return false;
     }
     ```

---

## 5. Skema Database Firebase & Model Data

### Struktur Realtime Database (RTDB):
```json
{
  "devices": {
    "U-01": {
      "pin": "1234",
      "telemetry": {
        "gas_ppm": 86,
        "temperature": 28.5,
        "humidity": 65.0,
        "valve_open": true,
        "buzzer_active": false,
        "timestamp": 1729524000000
      },
      "schedule": {
        "open_time": "08:00",
        "close_time": "21:00",
        "auto_lock_enabled": true
      }
    }
  },
  "users": {
    "<UID>": {
      "profile": {
        "full_name": "Budi Santoso",
        "phone": "08123456789",
        "business_name": "Warung Rames Bahari",
        "business_address": "Jl. Merdeka No. 12"
      },
      "devices": {
        "U-01": {
          "custom_name": "Kompor Wok Utama",
          "icon_key": "wok",
          "paired_at": 1729524000000
        }
      }
    }
  }
}
```

### Kamus Ikon Perangkat (`iconKey`):
Tersedia di [`KitchenUnit`](file:///c:/Users/HP/Documents/Lomba/sigas-stempreneur/sigas-mobile/lib/models/kitchen_unit.dart):
- `'stove'`: `Icons.table_restaurant_rounded` (Kompor Standard)
- `'wok'`: `Icons.soup_kitchen_rounded` (Kompor Wok / Kuali)
- `'grill'`: `Icons.outdoor_grill_rounded` (Pemanggang / Grill)
- `'store'`: `Icons.storefront_rounded` (Warung / Kios)
- `'bakery'`: `Icons.bakery_dining_rounded` (Oven / Bakery)
- `'cafe'`: `Icons.coffee_rounded` (Kafe / Boiler Kopi)
- `'tank'`: `Icons.propane_tank_rounded` (Tabung Central)

---

## 6. Panduan Maintenance Rutin & Troubleshooting

### Skenario 1: Aplikasi Blank / Crash Saat Pertama Kali Dibuka
1. Periksa file `android/app/google-services.json` apakah sudah terpasang dengan benar.
2. Pastikan paket Android sesuai: `com.sigas.app`.
3. Jalankan pembersihan build:
   ```powershell
   cd sigas-mobile
   flutter clean
   flutter pub get
   ```

### Skenario 2: Data Sensor Tidak Mengalir dari ESP32
1. Periksa serial monitor ESP32 (baud rate `115200`).
2. Pastikan SSID WiFi & sandi di ESP32 sudah benar dan dapat mengakses internet.
3. Cek Firebase Realtime Database Rules di Firebase Console:
   ```json
   {
     "rules": {
       ".read": true,
       ".write": true
     }
   }
   ```
   *(Untuk produksi, batasi write hanya untuk perangkat terotentikasi).*

### Skenario 3: Katup Tidak Mau Terbuka di Aplikasi
- **Penyebab**: Fitur *Safety Interlock* sedang aktif karena sensor membaca gas `>= 400 PPM` atau tombol darurat terpicu.
- **Solusi**: Turunkan nilai gas kompor ke level aman (`< 200 PPM`) atau klik tombol *Reset Sistem* di safety banner beranda.

---

## 7. Panduan Penambahan Fitur Baru (Step-by-Step)

### Contoh A: Menambahkan Sensor Baru (Contoh: Sensor Tekanan Tabung / Pressure Sensor)
1. **Perbarui Model Data**:
   - Buka [`lib/models/kitchen_unit.dart`](file:///c:/Users/HP/Documents/Lomba/sigas-stempreneur/sigas-mobile/lib/models/kitchen_unit.dart).
   - Tambahkan properti `final double gasPressure;` di kelas `KitchenUnit`.
   - Perbarui konstruktor, `copyWith`, `fromJson`, dan `toJson`.
2. **Perbarui Ingesti Data**:
   - Buka [`lib/services/sigas_service.dart`](file:///c:/Users/HP/Documents/Lomba/sigas-stempreneur/sigas-mobile/lib/services/sigas_service.dart).
   - Tambahkan mapping `gasPressure` dari payload realtime database di fungsi listener.
3. **Tampilkan di UI**:
   - Buka [`lib/ui/widgets/sensor_metrics_row.dart`](file:///c:/Users/HP/Documents/Lomba/sigas-stempreneur/sigas-mobile/lib/ui/widgets/sensor_metrics_row.dart).
   - Tambahkan kartu metrik ketiga berdampingan dengan Suhu dan Kelembapan.

### Contoh B: Menambahkan Pilihan Ikon Perangkat Baru
1. Di [`kitchen_unit.dart`](file:///c:/Users/HP/Documents/Lomba/sigas-stempreneur/sigas-mobile/lib/models/kitchen_unit.dart):
   - Tambahkan opsi baru pada switch `iconData`, misalnya:
     ```dart
     case 'fryer': return Icons.dinner_dining_rounded;
     ```
2. Di [`home_tab.dart`](file:///c:/Users/HP/Documents/Lomba/sigas-stempreneur/sigas-mobile/lib/ui/screens/home_tab.dart):
   - Tambahkan entri baru di list chip pemilih dialog pairing:
     ```dart
     {'key': 'fryer', 'label': 'Deep Fryer', 'icon': Icons.dinner_dining_rounded},
     ```

---

## 8. Panduan Modifikasi UI/UX & Design System

### Aturan Mengubah Tampilan:
1. **Gunakan Token Warna Terpusat**:  
   Jangan gunakan warna hardcoded seperti `Colors.green` atau `Color(0xFF...)` langsung di widget. Selalu panggil:
   - `AppColors.primaryGreen`
   - `AppColors.cardBackground`
   - `AppColors.textDark`
   - `AppColors.dangerRed`
2. **Typography**:  
   Gunakan skala bawaan Material 3 dengan font sans-serif modern:
   - Judul Tab: `titleLarge` / `titleMedium` dengan `FontWeight.w700` atau `w800`.
   - Label & Badge: `labelMedium` / `labelSmall` dengan `letterSpacing: 0.5`.
   - Body & Penjelasan: `bodyMedium` dengan warna sekunder (`AppColors.textMuted`).
3. **Corner Radius (Border Radius)**:
   - Kartu Utama / Hero Card: `BorderRadius.circular(24)`
   - Kartu Standar: `BorderRadius.circular(18)`
   - Tombol & Badge Pill: `BorderRadius.circular(12)` sampai `BorderRadius.circular(30)`

---

## 9. Panduan Pemasangan Aset & Logo SIGAS

Aplikasi telah disiapkan agar dapat memuat logo resmi tanpa crash:

### Lokasi File:
Letakkan file logo PNG atau JPG di direktori:
```
sigas-mobile/assets/images/sigas_logo.png
```

### Rekomendasi Format Logo:
- **Format**: PNG dengan latar belakang transparan (Alpha Channel).
- **Resolusi**: Minimal `512 x 512 px` (Rasio 1:1) atau `1024 x 1024 px`.
- **Warna Logo**: Disarankan memiliki aksen hijau daun / emerald agar serasi dengan tema aplikasi.

### Komponen Pemanggil:
Logo sudah dipanggil di Header [`main_navigation_screen.dart`](file:///c:/Users/HP/Documents/Lomba/sigas-stempreneur/sigas-mobile/lib/ui/screens/main_navigation_screen.dart):
```dart
Image.asset(
  'assets/images/sigas_logo.png',
  width: 28,
  height: 28,
  errorBuilder: (context, error, stackTrace) =>
      const Icon(Icons.shield_rounded, color: Colors.white, size: 22),
)
```
*(Jika file logo belum dimasukkan, otomatis digantikan ikon perisai putih tanpa menimbulkan pesan error di layar).*

---

## 10. Panduan Build, Testing, & Deployment

### Menjalankan Debugging di Emulator / Device Fisik:
```powershell
flutter run
```

### Memeriksa Analisis Kode (Linter Check):
```powershell
flutter analyze
```

### Membangun Paket APK Rilis (Siap Instal):
```powershell
flutter build apk --release
```
Hasil file APK berada di:
`sigas-mobile/build/app/outputs/flutter-apk/app-release.apk`

### Build & Update Firmware ESP32 (USB & OTA Mode Setup `> 8 Detik`):
```powershell
cd sigas-esp32
# 1. Build / Flash awal via USB (mengaktifkan skema partisi min_spiffs.csv: 1.9 MB x 2 slot OTA)
pio run -e esp32doit-devkit-v1 -t upload

# 2. Flash nirkabel (ArduinoOTA) saat alat dalam Mode Setup (> 8s tahan tombol GPIO 4):
#    Hubungkan laptop ke hotspot "SIGAS-Setup" (sandi: sigas123, IP: 192.168.4.1)
pio run -e esp32doit-devkit-v1-ota -t upload
```
- **Web Browser OTA (`.bin`):** Saat berada di Mode Setup (`SIGAS-Setup`), buka `http://192.168.4.1` (atau `http://<hostname>.local` bila unit sebelumnya sudah tersambung router Wi-Fi), pilih file `.pio/build/esp32doit-devkit-v1/firmware.bin`, lalu klik **Upload & Update Firmware**.
- **Keamanan & Progres:** Katup solenoid otomatis ditutup (`OFF`) & sirine dibisukan selama proses flash OTA; progres persentase dan bar grafis tampil langsung di layar OLED serta halaman web.

---

## 11. Pinout Hardware & Pengkabelan SIGAS V3.0

Seluruh definisi pin resmi tersimpan di [`sigas-esp32/include/config.h`](file:///c:/Users/HP/Documents/Lomba/sigas-stempreneur/sigas-esp32/include/config.h) untuk perakitan di **PCB Bolong Pertinak 9,2 × 7,0 cm** (`pitch spacer 68 × 58 mm`):

| Fungsi Komponen | Konstanta (`config.h`) | GPIO ESP32 | Jalur Fisik / Keterangan |
| :--- | :--- | :---: | :--- |
| **Sensor Gas MQ-6 (AOUT)** | `PIN_MQ6_ANALOG` | **GPIO 34** | ADC1_CH6 (aman saat WiFi aktif), masuk via **GX12-3 Pin 3** |
| **Sensor Suhu/Kelembaban DHT22** | `PIN_DHT` | **GPIO 27** | Data 1-Wire (+ pull-up) pantau overheat dapur |
| **Relay Ch 1 — Sirine Buzzer SFM-27** | `PIN_RELAY_BUZZER` | **GPIO 18** | Output Active ke Optocoupler IN1, beban 12V |
| **Relay Ch 2 — Solenoid Valve NC** | `PIN_RELAY_SOLENOID` | **GPIO 19** | Output Active ke Optocoupler IN2, katup 2W-025-08 12V DC |
| **Tombol Override Belakang 12mm** | `PIN_BUTTON` | **GPIO 4** | Active-LOW (`INPUT_PULLUP`), dinding belakang `+Y = 88.0, X = 120.0`: Mute (<2.5s), Override (2.5–8s), AP Setup & OTA (>8s) |
| **I2C Data (OLED 0.96" & RTC DS3231)** | `PIN_I2C_SDA` | **GPIO 21** | Bus I2C bersama (OLED GME12864-10 `0x3C`, RTC DS3231 `0x68`) |
| **I2C Clock (OLED 0.96" & RTC DS3231)**| `PIN_I2C_SCL` | **GPIO 22** | Bus I2C bersama |
| **Rotary Encoder EC11 — CLK (A)** | `PIN_ROTARY_CLK` | **GPIO 25** | Kanal A (`INPUT_PULLUP`) + **Kapasitor Milar `103` (`10 nF`) ke `GND (C)`** (*hardware debounce*) |
| **Rotary Encoder EC11 — DT (B)** | `PIN_ROTARY_DT` | **GPIO 26** | Kanal B (`INPUT_PULLUP`) + **Kapasitor Milar `103` (`10 nF`) ke `GND (C)`** (*hardware debounce*) |
| **Rotary Encoder EC11 — SW (Push)** | `PIN_ROTARY_SW` | **GPIO 32** | Active-LOW (`INPUT_PULLUP`, `SW2` ke `GND`), tekan kenop Start/Pause/OK & tahan 2s Reset Timer |

### Pengkabelan Konektor Luar Boks Utama & Filter Debounce Encoder
- **Rotary Encoder Bare EC11 (Tutup Atas `X = 143.0, Y = 38.0`, Label `"CONTROL"` & `"↺ OK ↻"`):**
  - `Kaki A (CLK)` $\rightarrow$ `GPIO 25` + paralel **Kapasitor Milar `103` (`10 nF / 0.01 µF`) ke `GND`**
  - `Kaki B (DT)` $\rightarrow$ `GPIO 26` + paralel **Kapasitor Milar `103` (`10 nF / 0.01 µF`) ke `GND`**
  - `Kaki C (Tengah)` & `Kaki SW2` $\rightarrow$ `GND`
  - `Kaki SW1` $\rightarrow$ `GPIO 32`
- **Soket Aviation Plug 3-Pin `GX12-3` (`12 mm` Dinding Depan `-Y`, `X = 88.0, Z = 45.0`, label `SENSOR`):**
  - `Pin 1`: `+5V` (dari keluaran Buck Converter LM2596/Mini360 ke pemanas MQ-6)
  - `Pin 2`: `GND` (Ground bersama)
  - `Pin 3`: `SIGNAL (AOUT)` $\rightarrow$ `GPIO 34`
- **Soket DC Barrel Gold `2.1×5.5 mm` (`M8×1` Dinding Samping Kanan `+X = 165.0`, `Y = 44.0, Z = 45.0`, label `12V DC`):**
  - Pin Tengah (*Center Positive*): `+12V` (dari Adaptor SNI `12V 2A/3A` atau Aki `12V`) $\rightarrow$ input Buck Converter 5V (ESP32/sensor) + jalur `COM` Relay Solenoid 12V & Buzzer SFM-27
  - Selongsong Luar (*Outer Sleeve*): `GND`
- **Proteksi Back-EMF Koil Solenoid `2W-025-08` (Wajib):**
  - Pasang **1× Dioda Flyback `1N4007`** paralel langsung pada kabel koil solenoid (`ujung bergelang putih/Katoda -> +12V NO relay`, `ujung polos/Anoda -> GND solenoid`) untuk meredam lonjakan induktif agar ESP32 tidak *restart* saat katup menutup; disarankan menambah **Elco `470–1000 µF / 25V`** + **`104` (`100 nF`)** pada rel `VIN/5V–GND` & `EN–GND` ESP32.

---

> **Catatan Pengembang**:  
> Seluruh kode telah diuji secara menyeluruh di emulator Android dengan status kelulusan 100%. Untuk pertanyaan teknis lebih lanjut, telusuri alur logika di [`sigas_service.dart`](file:///c:/Users/HP/Documents/Lomba/sigas-stempreneur/sigas-mobile/lib/services/sigas_service.dart).
