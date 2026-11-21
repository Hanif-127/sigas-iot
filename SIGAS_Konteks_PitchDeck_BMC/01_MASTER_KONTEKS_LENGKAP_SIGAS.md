# SIGAS — MASTER KONTEKS LENGKAP & BLUEPRINT INOVASI
**Proyek Rekayasa & Bisnis:** SIGAS (Sistem Integrasi Gas Aman)  
**Asal Sekolah:** SMK Telkom Purwokerto  
**Target Kompetisi:** STEAMPreneur SMK Tingkat Nasional 2026 / Seleksi APICTA 2026  
**Status Produk:** Hardware V3.0 (Siap Cetak & Validasi Manifold) + IoT Firmware ESP32 + Mobile App Flutter  

---

## 1. Executive Summary (Ringkasan Eksekutif)
**SIGAS (Sistem Integrasi Gas Aman)** adalah ekosistem keselamatan gas LPG berbasis *Internet of Things* (IoT) dan katup aktuasi elektromekanis cerdas yang dirancang khusus untuk memproteksi dapur usaha mikro, kecil, dan menengah (UMKM) kuliner serta sentra makanan terpadu dari bahaya kebakaran dan ledakan gas.

SIGAS menggabungkan:
1. **Pod Sensor Satelit MQ-6 (Floor-Level Gas Sensing):** Ditempatkan menggantung dekat lantai (ketinggian 10–15 cm) karena massa jenis gas LPG (propana & butana) lebih berat daripada udara ($1.5 - 2.0\times$ udara), sehingga akumulasi gas bocor terdeteksi dalam $< 1.2\text{ detik}$ sebelum gas naik ke permukaan sumber api.
2. **Boks Pengendali Utama Wall-Mount (External Solenoid Enclosure):** Menggunakan katup solenoid kuningan padat $1/4''$ (2W-025-08) berstandar industri dengan waktu pemutusan aliran gas seketika ($< 1.0\text{ detik}$) begitu terdeteksi kebocoran, dilengkapi mikrokontroler ESP32, layar OLED 0.96'', sirine piezo SFM-27 ($>95\text{ dB}$), dan tombol darurat *RESET / MUTE*.
3. **Aplikasi Seluler & Cloud Telemetri (Flutter & Firebase):** Memungkinkan pemantauan konsentrasi gas secara *real-time* (satuan PPM), notifikasi darurat *push notification* via FCM, penjadwalan pemutusan otomatis di luar jam operasional dapur (*automatic night cutoff* via RTC DS3231), dan log audit insiden.

---

## 2. Masalah Nyata di Lapangan (The Problem)

### A. Realitas Dapur UMKM Kuliner Tradisional
Di Indonesia, lebih dari **4,5 juta UMKM kuliner** (warung makan, pedagang kaki lima, gerobak martabak, kios pujasera, kantin sekolah) bergantung sepenuhnya pada tabung gas LPG 3 kg bersubsidi. Mereka memasak selama 10 hingga 16 jam tanpa henti di ruang kios yang sangat sempit dan minim ventilasi udara.

### B. Hasil Wawancara Lapangan (Studi Kasus Purwokerto)
Berdasarkan wawancara lapangan langsung dengan para pedagang kuliner di Purwokerto Selatan:
* **100% Pedagang** pernah mengalami masalah kebocoran gas: karet *seal* tabung getas/longgar, regulator mendesis, atau selang berlubang digigit tikus.
* **Kebiasaan Berbahaya Malam Hari:** Saat warung tutup pada malam hari, pedagang **hanya mematikan kenop kompor, tetapi membiarkan regulator tetap terpasang dan bertekanan penuh pada tabung**.
* **Akumulasi Gas Senyap:** Jika terjadi retak mikro pada selang atau kebocoran seal di malam hari, gas LPG akan mengalir keluar perlahan dan mengendap di lantai kios yang terkunci rapat. Satu percikan listrik kecil dari kulkas atau stopkontak di pagi hari saat kios dibuka akan langsung memicu ledakan dahsyat.
* **Kerugian Finansial:** Satu kejadian kebakaran kios rata-rata memusnahkan aset senilai **Rp 15.000.000 s/d Rp 35.000.000**, belum termasuk risiko korban jiwa dan tuntutan ganti rugi dari kios-kios tetangga.

---

## 3. Kegagalan Solusi yang Ada di Pasar (The Gap)

Mengapa alat keselamatan yang beredar saat ini tidak efektif untuk UMKM?

| Jenis Solusi | Cara Kerja | Kelemahan Fatal di Lapangan |
| :--- | :--- | :--- |
| **Alarm Gas Portabel Murah (Rp 50rb - 100rb)** | Hanya mendeteksi gas dan membunyikan buzzer kecil. | **Hanya "berteriak" ke ruangan kosong!** Alat ini tidak punya kemampuan mekanis untuk memutus aliran gas. Jika kios kosong di malam hari, alarm berbunyi sia-sia sementara gas terus mengalir sampai terbakar. |
| **Sistem Katup Solenoid Industri Pabrik (Rp 2jt - 5jt)** | Menggunakan solenoid pipa besi industri dengan panel kontrol PLC/komersial. | **Sangat Mahal & Rumit!** Memerlukan perombakan pipa tembaga/besi permanen oleh teknisi bersertifikat. Tidak terjangkau oleh UMKM dan tidak fleksibel untuk tabung LPG 3 kg fleksibel. |
| **Regulator Pengaman Bola Baja Otomatis** | Menggunakan gotri/bola baja di dalam leher regulator. | **Hanya menutup jika selang putus total (debit ekstrem).** Untuk kebocoran mikro (retak selang kecil, sambungan kompor longgar), perbedaan tekanan tidak cukup kuat menggerakkan gotri, sehingga kebocoran tetap berlangsung terus. |

---

## 4. Solusi SIGAS: Proteksi Tiga Tingkat (Triple-Tier Protection)

SIGAS hadir menjembatani jurang pemisah tersebut dengan menawarkan sistem otomatisasi pemutus gas fisik dengan harga terjangkau UMKM, mudah dipasang mandiri (*plug-and-play*), dan terhubung ke smartphone.

```mermaid
flowchart TD
    subgraph Dapur Lantai
        MQ6["Pod Sensor Satelit MQ-6\n(Ketinggian 10-15 cm Lantai)"]
    end
    
    subgraph Boks Utama Dinding [Boks Kontrol Wall-Mount SIGAS]
        ESP32["Mikrokontroler ESP32\n(Edge-Autonomous Brain)"]
        RTC["Hardware RTC DS3231\n(Jadwal Toko Offline)"]
        OLED["Layar OLED 0.96'' SSD1306\n(PPM, Status Katup, IP)"]
        BUZZER["Piezo Siren SFM-27\n(Alarm Lokal > 95 dB)"]
        BUTTON["Tombol Fisik\n(RESET / MUTE 12.3mm)"]
        RELAY["Modul Relay 2-Channel"]
        SOLENOID["Katup Solenoid Kuningan 2W-025-08\n(Pemutus Gas Fisik < 1.0s)"]
    end
    
    subgraph Pengguna & Cloud
        FIREBASE["Firebase Realtime Database\n& Cloud Messaging (FCM)"]
        APP["Aplikasi Flutter Mobile\n(Pemantauan & Remote Cutoff)"]
    end

    MQ6 -->|Sinyal Analog Gas| ESP32
    RTC -->|Sinkronisasi Jam Presisi| ESP32
    ESP32 -->|Logika Ambang Bahaya > 400 PPM| RELAY
    RELAY -->|Putus Arus 12V| SOLENOID
    ESP32 -->|Bunyikan Alarm Darurat| BUZZER
    ESP32 -->|Tampilkan Visual Real-time| OLED
    BUTTON -->|Matikan Sirine / Buka Katup| ESP32
    ESP32 -->|WiFi / MQTT Telemetri| FIREBASE
    FIREBASE -->|Push Alert & Data Grafis| APP
```

---

## 5. Keunggulan Unik Produk (Unique Selling Points - USP)

1. **Edge-Autonomous Safety (Aman Tanpa Internet):**
   Keputusan keselamatan dan penutupan katup 100% diproses di mikroprosesor lokal ESP32. Jika koneksi internet mati atau WiFi kios putus, katup solenoid tetap **pasti menutup dalam $< 1.2\text{ detik}$** saat gas terdeteksi.
2. **Dual-Zone Physical Isolation & Hex-Sejajar Wrench Bay (V3.0):**
   Boks bertingkat dengan firewall bulkhead `3,0 mm` (+ U-notch kabel `16×16 mm`) mengisolasi koil solenoid ($50-55^\circ\text{C}$) dari ESP32. Dinding ruang gas sejajar muka hex kuningan `16 mm` dengan pipi pengapit `7,00 mm` kiri-kanan (jendela hex pas **`24,0 mm`**) & **celah *ngetrep*** horizontal di puncak pipi `Z = 22,35..24,35 mm` (visor turun rapat di `Z_asm = 24,55..26,35 mm` bebas *lock*) di atas lantai `4,50 mm` serta sepasang rel penahan struktur menerus depan–belakang (`Y = 22..66 mm`).
3. **Pemasangan Plug-and-Play Tanpa Modifikasi Pipa:**
   Menggunakan nepel selang gas standar kuningan $1/4'' \times 3/8''$ yang cocok langsung dengan selang karet LPG SNI kompor gas rumah tangga.
4. **1 Braket Tunggal Universal Quick-Release (Anti-Nyangkut, Tanpa Lubang Tembus):**
   Baik untuk instalasi di lantai keramik maupun ditempel ke dinding/kayu, unit cukup memakai **1 braket tunggal (`SIGAS_Universal_Bracket.stl`)** berpelat punggung solid `5.0 mm` dan `8` rusuk sayap penguat. Pasang 4 *suction cup* Ø 40 mm M4 untuk lantai, atau tinggal copot kop baut *suction cup*-nya lalu sekrup langsung ke dinding/kayu (plus 2 sekrup tersembunyi di tengah). Boks cukup ditekan turun ke braket hingga mengklik rigid lewat **4 menara pin tirus pembagi beban (soket kedap interior)**, **2 klep ngetrep samping cepat-lepas**, dan **4 sudut penahan `4.5 mm`** — serta bisa langsung diangkat lepas dalam 1 detik dengan menarik ringan tuas samping tanpa khawatir tersangkut.
5. **Night Auto-Lockout via RTC DS3231:**
   Katup solenoid otomatis tertutup saat jam operasional toko berakhir (misal jam 21:00 malam), memastikan tidak ada gas bertekanan yang mengalir di dapur selama toko ditinggal tidur.

---

## 6. Target Pasar (Market Sizing & Segments)

### A. Total Addressable Market (TAM)
* **Seluruh UMKM Sektor Makanan dan Minuman di Indonesia:**
* Jumlah: **$\pm 4.500.000\text{ unit usaha}$** (BPS & Kemenkop UKM). Nilai potensi pasar mencapai **Rp 2,25 Triliun**.

### B. Serviceable Available Market (SAM)
* **UMKM Kuliner di Wilayah Perkotaan & Sentra Kuliner Terpadu Pulau Jawa:**
* Jumlah: **$\pm 650.000\text{ unit usaha}$** (khususnya pedagang di ruko, food court, sentra PKL, dan kantin instansi). Potensi pasar: **Rp 325 Miliar**.

### C. Serviceable Obtainable Market (SOM) - Target 3 Tahun
* **Sentra Kuliner, Food Court, dan Kantin Sekolah/Kampus di Jawa Tengah (Banyumas, Purwokerto, Cilacap, Purbalingga):**
* Target adopsi 3 tahun pertama: **$3.500\text{ unit boks SIGAS}$** dengan proyeksi pendapatan kotor **Rp 1,75 Miliar**.

---

## 7. Model Bisnis (Monetization & Strategy)

1. **Direct Hardware Sales (B2C & B2B):**
   * Penjualan 1 Paket Lengkap SIGAS (Boks Utama + Sensor Satelit MQ-6 + Braket + Adaptor 12V 2A + Selang Nepel) seharga **Rp 499.000,-**.
2. **B2B Cluster Deployment (Paket Sentra Kuliner / Food Court):**
   * Penjualan paket multi-unit (10–30 unit) untuk pengelola pujasera dengan dashboard monitoring terpusat untuk supervisor keamanan gedung.
3. **Layanan Purna Jual & Kalibrasi Sensor Berkala:**
   * Penggantian pod sensor MQ-6 tahunan (sensor gas memiliki masa pakai optimal 18–24 bulan) seharga **Rp 45.000,- / pod pengganti**.
4. **Kemitraan Koperasi & Asosiasi Pedagang:**
   * Skema cicilan mikro melalui koperasi pedagang pasar/paguyuban UMKM seharga **Rp 45.000,- / bulan selama 12 bulan**.

---

## 8. Ringkasan Finansial Unit (Unit Economics V3.0)

* **Harga Pokok Produksi (HPP / COGS):** **`Rp 298.500,-`** per unit *(skala produksi grosir $\ge 50$ unit; pembelian eceran prototipe ritel **`Rp 368.000,-`** sudah termasuk Rotary Encoder EC11 Bare, DHT22, GX12-3, DC Barrel M8×1, PCB Pertinak `9,2×7,0 cm` pitch `68,0×57,8 mm`, Pod MQ-6 kompak `40×55×36 mm` kabel langsung, dan 5 suction cup Ø 40 mm).*
* **Harga Jual Ritel (Selling Price):** **`Rp 499.000,-`** per unit *(B2B Klaster 10+ unit: `Rp 450.000,-`)*.
* **Margin Kotor per Unit (Skala Produksi):** **`Rp 200.500,-` (40,2% Gross Margin)** *(margin ritel eceran: `Rp 131.000,-` / `26,3%`)*.
* **Break-Even Point (BEP):** Operasional bulanan impas pada **7 unit/bulan** (biaya tetap `Rp 1.200.000/bln`), dan pengembalian modal investasi awal farm 3D printer + ruang kalibrasi ($\approx \text{Rp 25 juta}$) tercapai pada penjualan **127 unit**.
