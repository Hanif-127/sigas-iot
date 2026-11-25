# SIGAS — SPESIFIKASI TEKNIS, BILL OF MATERIALS (BOM) & WIRING PINOUT
**Lampiran Rekayasa Elektronik & Rencana Anggaran Biaya (RAB)**  
**Standar Produk:** Hardware SIGAS V3.0 — SMK Telkom Purwokerto  

---

## 1. Bill of Materials (BOM) & Rincian Harga Pokok Produksi (HPP)

Tabel berikut adalah rincian biaya komponen nyata (*real purchasing cost*) untuk 1 unit lengkap **SIGAS V3.0** sesuai desain 3D & skematik elektronik final:

| No | Nama Komponen & Spesifikasi Aktual | Jumlah | Harga Satuan Ritel | Subtotal Ritel | Estimasi Grosir (50+ Unit) | Keterangan Sumber / Posisi Pasang |
|:---|:---|:---:|:---:|:---:|:---:|:---|
| **A. Komponen Aktuasi Mekanis & Gas** | | | | | | |
| 1 | **Katup Solenoid Kuningan 2W-025-08** (1/4'' BSP, 12V DC, Normal Close, 0–8 bar, Diafragma NBR) | 1 pcs | Rp 75.000 | Rp 75.000 | Rp 63.000 | Zona Gas (dudukan Floor Counterbore) |
| 2 | **Nepel Kuningan Selang Gas LPG** (Drat Luar 1/4'' ke Selang Duri 3/8'' / 10 mm, Hex 16 mm) | 2 pcs | Rp 7.500 | Rp 15.000 | Rp 13.000 | Port Inlet/Outlet kiri–kanan Zona Gas |
| 3 | **Klem Selang Stainless Steel 5/8''** (Klem pengunci selang regulator) | 2 pcs | Rp 2.500 | Rp 5.000 | Rp 4.000 | Pengunci luar nepel kiri–kanan |
| **B. Mikrokontroler, Sensor, Antarmuka & PCB** | | | | | | |
| 4 | **ESP32 DevKit V1 30-Pin** (WiFi + BLE, Dual-Core 240 MHz, 4 MB Flash) | 1 pcs | Rp 45.000 | Rp 45.000 | Rp 38.000 | Terpasang di PCB Pertinak Zona Kanan |
| 5 | **Modul Relay 2-Channel 5V Optocoupler** (Pemicu Solenoid 12V & Sirine SFM-27 terisolasi) | 1 pcs | Rp 12.000 | Rp 12.000 | Rp 9.500 | Zona Kanan PCB Pertinak (`+ 4× standoff M3×6 mm`) |
| 6 | **Modul Sensor Gas MQ-6 LPG/Propane** (Analog Output ADC1 terkalibrasi) | 1 pcs | Rp 18.000 | Rp 18.000 | Rp 14.000 | Dalam **Pod Satelit MQ-6** (kabel 1.5 m) |
| 7 | **Sensor Suhu & Kelembaban DHT22 (AM2302)** (1-Wire digital akurasi $\pm 0.5^\circ\text{C}$) | 1 pcs | Rp 22.000 | Rp 22.000 | Rp 17.000 | Jendela *flush* rata tutup atas (`X=72.0, Y=38.0` $\rightarrow$ `GPIO 27`) |
| 8 | **Modul Layar OLED 0.96'' I2C SSD1306 (GME12864-10)** (`28.80±0.50×27.00±0.50×1.2 mm`, kaca+COF `26.70×19.26`, aktif `21.74×10.86`, tebal `2.80 MAX`) | 1 pcs | Rp 20.000 | Rp 20.000 | Rp 16.000 | Jendela sebaris (`X=108.0, Y_win=38.0`) + `SIGAS_OLED_Back_Clamp` tanpa baut |
| 9 | **Modul RTC DS3231 I2C + Baterai CR2032** (Pewaktu jadwal tutup toko presisi TCXO) | 1 pcs | Rp 15.000 | Rp 15.000 | Rp 12.000 | Zona Kanan PCB Pertinak (`GPIO 21/22`) |
| 10 | **Active Piezo Siren SFM-27 Ø 22.7 mm 12V** ($>95\text{ dB}$, continuous beep) | 1 pcs | Rp 10.000 | Rp 10.000 | Rp 8.000 | Baris ATAS tutup (`X=108.0, Y=69.5`, dinding `9.50 mm`) + `SIGAS_Buzzer_Back_Clamp` |
| 11 | **Rotary Encoder Bare EC11 Non-PCB (`12.25×12.25 mm`) + Kenop 3D-Print Rok + `2×` Kapasitor Milar `103` (`10 nF`)** (*Kontrol `"CONTROL"` / `"↺ OK ↻"` & Filter Hardware Debounce*) | 1 set | Rp 8.000 | Rp 8.000 | Rp 6.000 | Sebaris OLED–DHT22 (`X=143.0, Y=38.0`), kotakan `12.30×12.30×4.00 mm`, kenop `SIGAS_Rotary_Knob_15mm/20mm.stl`, & `2× Milar 103` ke `GND` |
| 12 | **Tombol Sakelar Logam Push Button 12 mm Momentary** (*Override / Mute / AP WiFi*) | 1 pcs | Rp 7.000 | Rp 7.000 | Rp 5.500 | Dinding belakang `+Y` seberang GX12-3 (`X=120.0, Y=88.0, Z=45.0, Ø 12.30 mm`, `45 mm` dari `+X=165`) |
| 13 | **DC Step-Down Buck Converter LM2596 / Mini360** (12V $\rightarrow$ 5V stabil untuk ESP32 & sensor) | 1 pcs | Rp 8.000 | Rp 8.000 | Rp 6.000 | Zona Kanan PCB Pertinak |
| 14 | **Socket DC Barrel Gold 2.1 × 5.5 mm (M8×1 Double-Flat)** (Input daya 12V) | 1 pcs | Rp 3.500 | Rp 3.500 | Rp 2.500 | Dinding samping kanan `+X` (`X=165.0, Y=44.0, Z=45.0`, Label `"12V DC"`) |
| 15 | **Konektor Aviation Plug 3-Pin 12 mm (GX12-3 Male–Female Set)** (*Plug-and-Play* kabel sensor MQ-6) | 1 set | Rp 8.000 | Rp 8.000 | Rp 6.500 | Dinding depan `-Y` Zona Kanan (`X=88.0, Z=45.0`, Label `"SENSOR"`) |
| 16 | **PCB Bolong Single-Side Pertinak 9,2 × 7,0 cm** ($\frac{1}{2}$ potong papan `18,4 × 7,0 cm`, pitch **`68,00 × 57,80 mm`**) | $\frac{1}{2}$ papan | Rp 4.000 | Rp 4.000 | Rp 3.500 | Di atas 4 spacer M3 `15.0 mm` (`X=62.0/130.0, Y=15.10/72.90`) |
| **C. Casing 3D Print PETG, Suction Cup, Fastener & Komponen Pasif** | | | | | | |
| 17 | **Filamen 3D Printing PETG Solid** (Base, Tutup, Braket Universal, Pod MQ-6, 2 Back Clamp, Kenop EC11 Rok) | 350 g | Rp 100.000 / kg | Rp 35.000 | Rp 28.000 | Tahan suhu dapur ($\approx 80^\circ\text{C}$ HDT) |
| 18 | **Suction Cup Kop Karet Ø 40 mm + Baut M4 & Mur Knurling Ø 13 mm** (4× Braket Universal + 1× Pod MQ-6, lepas-pasang/ganti skrup) | 5 pcs | Rp 2.500 | Rp 12.500 | Rp 10.000 | Tempel keramik/kaca atau copot $\rightarrow$ skrup/mur M4 |
| 19 | **Paket Baut L, Mur & Sekrup Presisi Lengkap** (`4× Baut L M3×30`, `4× Baut L M3×16`, `4× M3×10`, `2× Baut L M5×12`, `5× M2,5×6`, `2× M2/2,2×8`, `4× Standoff M3×6`, sekrup/fischer dinding) | 1 set | Rp 7.000 | Rp 7.000 | Rp 5.500 | Kit rakit penuh sesuai seluruh lubang CAD 3D (rincian pada Sub-bab 1B) |
| 20 | **Kabel 3-Core GX12-3 (`AWG24 / LiYCY 3×0,25 mm²`, OD `~3,45 mm`, 1.5 m), `1×` Dioda Flyback `1N4007`, Heatshrink, Pin Header & Timah** | 1 set | Rp 8.000 | Rp 8.000 | Rp 6.500 | Termasuk `1× 1N4007` anti Back-EMF solenoid + proteksi *ripple* `Elco/104` (Sub-bab 1B) |
| **D. Adaptor & Kemasan Produk** | | | | | | |
| 21 | **Adaptor Daya Switching 12V 2A Standar SNI** (Jack DC 2.1 × 5.5 mm) | 1 pcs | Rp 20.000 | Rp 20.000 | Rp 16.000 | Catu daya utama boks SIGAS |
| 22 | **Kardus Kemasan Sablon + Buku Panduan Bergambar + Stiker QR Onboarding** | 1 set | Rp 10.000 | Rp 10.000 | Rp 8.000 | Siap distribusi & aktivasi aplikasi |
| **TOTAL HARGA POKOK PRODUKSI (HPP / COGS) PER UNIT** | | | | **`Rp 368.000`** | **`Rp 298.500`** | Ritel 1 unit vs Produksi Grosir ($\ge$ 50 unit) |
| **HARGA JUAL RITEL RESMI (RRP)** | | | | **`Rp 499.000`** | **`Rp 499.000`** | Paket lengkap *plug-and-play* |
| **MARGIN KOTOR PENJUALAN PER UNIT** | | | | **`Rp 131.000` (26,3%)** | **`Rp 200.500` (40,2%)** | **Margin sehat 40,2% pada skala produksi** |

### 1B. Daftar Lengkap Baut, Sekrup, Kabel & Komponen Pasif (1:1 Sesuai Lubang Model 3D CAD)

Tabel ini merinci seluruh komponen kecil pengikat (*fastener*) dan proteksi elektronik yang dibutuhkan untuk merakit **1 unit lengkap SIGAS V3.0**:

| Kategori | Nama Komponen & Ukuran Eksak | Jumlah Pakai | Saran Beli (Cadangan) | Titik Pasang & Kecocokan Lubang CAD 3D |
| :--- | :--- | :---: | :---: | :--- |
| **Baut L (SHCS)** | **Baut L M3 × 30 mm** *(Socket Head Cap Screw)* | **4 pcs** | 6 pcs | Penyatuan **Tutup Atas ↔ Bodi Main Box** (`ceruk Ø 6,2 mm`, tembus `Ø 3,4 × 15,5 mm` + pilot bodi `Ø 2,8 × 26 mm`) |
| **Baut L (SHCS)** | **Baut L M3 × 16 mm** *(Socket Head Cap Screw)* | **4 pcs** | 6 pcs | Penyatuan **Tutup Pod ↔ Bodi Pod Sensor MQ-6** (`ceruk Ø 6,0 mm`, tembus `Ø 3,4 × 8,4 mm` + pilot pod `Ø 2,6 × 14 mm`) |
| **Baut L (SHCS)** | **Baut L M5 × 12 mm** *(atau `M5 × 10 mm`, `dK 8,5 × k 5,0 mm`)* | **2 pcs** | 4 pcs | Pengunci bawah **Solenoid `2W-025-08` ↔ Lantai Main Box** (`slot Ø 5,4 mm`, jepit `3,5 mm` + ceruk kepala `Ø 9,4 mm`) |
| **Baut / Sekrup M3** | **Baut / Sekrup Pan Head M3 × 10 mm** *(atau `M3 × 8 mm`)* | **4 pcs** | 6 pcs | Pengunci **PCB Pertinak `9,2 × 7,0 cm` ↔ 4 Tiang Spacer 15 mm** (`lubang PCB Ø 3,0 mm`, pilot `Ø 2,8 × 12,5 mm`) |
| **Standoff Relay** | **Standoff M3 × 6 mm + Baut/Mur M3 × 6 mm** | **4 set** | 4 set | Penyangga **Modul Relay 2-Channel** di atas PCB Pertinak *(opsional jika tidak langsung disolder ke pin header)* |
| **Sekrup / Baut M2,5** | **Sekrup / Baut M2,5 × 6 mm** | **5 pcs** | 8 pcs | **4×** pengunci **PCB Modul MQ-6 FC-22** pada standoff Pod (`pilot Ø 2,2 × 6 mm`) + **1×** kuping **DHT22** di tutup (`pilot Ø 2,2 × 4,3 mm`, **maks 6 mm agar tidak tembus plafon tutup**) |
| **Sekrup Kecil M2** | **Sekrup Tapping M2 × 8 mm** *(atau `Ø 2,2 × 8 mm`)* | **2 pcs** | 4 pcs | Pengunci kuping **Buzzer SFM-27 + `SIGAS_Buzzer_Back_Clamp`** di tutup dalam (`lubang pilot Ø 2,0 mm`) |
| **Fastener Dinding** | **Sekrup Kayu/Tembok `Ø 3,5–4 × 25 mm` + Fischer S6** | **7 set** | 8 set | **Opsional mode pasang dinding** jika 5× *suction cup* dicopot (`4×` kuping braket + `2×` lubang tengah braket + `1×` kuping Pod MQ-6, `lubang Ø 4,5 mm`) |
| **Kapasitor Debounce** | **Kapasitor Milar `103` (`10 nF / 0,01 µF`, 100V)** | **2 pcs** | 4 pcs | Filter *hardware RC debounce* **Rotary Encoder EC11** (`Pin A/GPIO 25 → GND C` & `Pin B/GPIO 26 → GND C`) |
| **Dioda Proteksi** | **Dioda Flyback `1N4007` (`1000V 1A` atau `1N5404`)** | **1 pcs** | 3 pcs | **Wajib paralel kabel koil Solenoid 12V** (*gelang putih/Katoda ke `+12V NO relay`, polos/Anoda ke `GND`*) pencegah *Back-EMF restart* ESP32 |
| **Kapasitor Peredam** | **Elco `470–1000 µF / 25V` + Milar/Keramik `104` (`100 nF`)** | **1 + 2 pcs** | 2 + 4 pcs | **Rekomendasi kestabilan:** Elco + `104` di rel `VIN/5V–GND` & `104` (atau `1 µF`) di `EN–GND` ESP32 untuk meredam percikan relay & *ripple* |
| **Kabel Sensor MQ-6** | **Kabel 3-Core *Shielded* Bulat (`AWG24 isi 3` / `LiYCY 3×0,25 mm²`, OD `~3,45 mm`)** | **1,5 m** | 2 m | Dari soket **GX12-3** Main Box masuk langsung ke **Pod MQ-6 (`Ø 3,50 mm`)**; selipkan di tiang *S-curve* (`3,97 mm`); sambung *shield* hanya ke `Pin 2 (GND)` sisi Main Box |
| **Pelengkap Rakit** | **Heatshrink `Ø 2–6 mm` (~0,5 m), Pin Header Female 15-Pin (`2×`), Kabel Hookup `AWG22`** | **1 set** | — | Pelindung leher lubang Pod `Ø 3,50 mm` (grommet `6 mm` tidak dibutuhkan lagi), isolator solderan `GX12-3` & dioda `1N4007`, serta soket ESP32 |

---

## 2. Diagram Skematik Pengkabelan (*Wiring Pinout Table*)

Semua pinout dirancang agar tidak tumpang tindih dan kompatibel dengan mikrokontroler ESP32 DevKit V1:

### A. Komunikasi I2C (Bus Bersama Layar OLED 0.96'' & RTC DS3231)
| Perangkat | Pin Modul | Pin ESP32 DevKit V1 | Keterangan Fungsi |
| :--- | :---: | :---: | :--- |
| **OLED SSD1306** | `VCC` | `3.3V` / `5V` | Tegangan operasi display OLED |
| | `GND` | `GND` | Ground bersama |
| | `SCL` | `GPIO 22` | I2C Hardware Clock |
| | `SDA` | `GPIO 21` | I2C Hardware Data |
| **RTC DS3231** | `VCC` | `3.3V` / `5V` | Tegangan operasi modul pewaktu |
| | `GND` | `GND` | Ground bersama |
| | `SCL` | `GPIO 22` | Paralel dengan SCL OLED |
| | `SDA` | `GPIO 21` | Paralel dengan SDA OLED |

### B. Sensor Gas MQ-6 & DHT22 (Kabel Panjang 1.5 Meter)
| Pin Sensor | Pin ESP32 DevKit V1 | Keterangan Sinyal |
| :---: | :---: | :--- |
| `MQ-6 VCC / GND` | `5V / GND` | Pemanas heater sensor MQ-6 ($5\text{V} \pm 0.1\text{V}$) |
| `MQ-6 AOUT` | `GPIO 34` (ADC1 Channel 6) | Input sinyal analog konsentrasi gas LPG (aman saat WiFi aktif) |
| `DHT22 DATA` | `GPIO 27` | Sensor suhu & kelembaban lingkungan dapur |

### C. Aktuator, Rotary Encoder EC11 Bare (+ 2× Kapasitor Milar `103`) & Tombol Override Belakang (`+Y`)
| Perangkat | Pin Komponen | Pin ESP32 (`config.h`) / Jalur | Keterangan Sirkuit & Filter Hardware |
| :--- | :---: | :---: | :--- |
| **Relay Ch 1 (Sirine Buzzer 12V)** | `IN1` | `GPIO 18` | Pemicu *Active LOW* membunyikan Piezo SFM-27 ($>95\text{ dB}$) |
| **Relay Ch 2 (Solenoid 12V NC)** | `IN2` | `GPIO 19` | Pemicu *Active LOW* membuka katup solenoid 12V (`HIGH` = tutup putus gas) |
| **Rotary Encoder Bare EC11 (Tutup Atas)** | `Kaki A (CLK)` | `GPIO 25` *(+ Milar `103` ke `GND`)* | Input pulsa putar A (`INPUT_PULLUP`) + **Kapasitor Milar `103` (`10 nF`) ke `GND`** (*hardware debounce*) |
| | `Kaki B (DT)` | `GPIO 26` *(+ Milar `103` ke `GND`)* | Input arah putar B (`INPUT_PULLUP`) + **Kapasitor Milar `103` (`10 nF`) ke `GND`** (*hardware debounce*) |
| | `Kaki C ( Tengah )` | `GND` | Ground referensi encoder & titik temu kedua kaki negatif Kapasitor Milar `103` |
| | `Kaki SW1 (Push)` | `GPIO 32` | *Active-LOW* (`INPUT_PULLUP`): Klik singkat = Start/Pause/OK \| Tahan 2s = Reset Timer |
| | `Kaki SW2` | `GND` | Ground sakelar tekan kenop encoder |
| **Push Button OVERRIDE (Belakang `+Y`)** | `Kaki 1 / Kaki 2` | `GPIO 4` / `GND` | *Active-LOW* (`INPUT_PULLUP`): `<2.5s` mute, `2.5-8s` toggle katup, `>8s` AP portal |

> **Detail Rangkaian Filter Debounce `2× Kapasitor Milar 103 (10 nF / 0.01 µF, 100V)` pada Encoder:**
> - **Kapasitor Milar `103` #1:** dipasang paralel antara **`Pin A (CLK / GPIO 25)`** dan **`Pin C (GND)`**.
> - **Kapasitor Milar `103` #2:** dipasang paralel antara **`Pin B (DT / GPIO 26)`** dan **`Pin C (GND)`**.
> - **Cara Kerja:** Membentuk filter *low-pass RC* perangkat keras bersama resistor `INPUT_PULLUP` internal ESP32 ($\approx 45\text{ k}\Omega$, konstanta waktu $\tau = R \cdot C \approx 0,45\text{ ms}$) untuk meredam getaran kontak mekanis (*contact bounce / chatter*) pada encoder bare non-PCB agar pembacaan putaran `CW / CCW` mulus dan bebas loncatan angka.

### D. Konektor Eksternal Boks Utama (`GX12-3` Depan, `12V DC` Kanan, `OVERRIDE` Belakang) & Distribusi Daya
| Konektor / Bus Daya | Pin / Terminal | Tujuan Jalur Internal | Fungsi Pengkabelan |
| :--- | :---: | :---: | :--- |
| **GX12-3 Aviation Plug 12 mm** *(Depan `-Y`, Label `SENSOR`, `X=88.0, Z=45`)* | `Pin 1` | `+5V` (Output Buck LM2596) | Catu daya pemanas sensor gas MQ-6 satelit |
| | `Pin 2` | `GND` | Ground referensi sensor satelit |
| | `Pin 3` | `GPIO 34` (`PIN_MQ6_ANALOG`) | Sinyal analog `AOUT` MQ-6 menuju ADC1 ESP32 |
| **Socket DC Barrel Gold 2.1×5.5 mm** *(Kanan `+X`, Label `12V DC`, `Y=44, Z=45`)* | `Center Pin (+)` | `+12V` Input Buck + Terminal Hijau `12V` | Catu utama `+12V DC` (*Center-Positive*) dari Adaptor SNI / Aki 12V |
| | `Outer Sleeve (-)` | `GND` Utama Sistem | Ground bersama untuk Buck, Relay, Solenoid `2W-025-08`, & Sirine `SFM-27` |
| **Terminal Block Hijau 4-Pin (`G\|12\|G\|12`)** *(Zona Kanan PCB Pertinak)* | `Jalur 12V & GND` | `NO/COM` Relay Ch 1 & Ch 2 | Distribusi daya `12V` terisolasi ke Koil Solenoid (`Ch 2`) & Sirine Buzzer (`Ch 1`) |
| **Buck Step-Down LM2596 / Mini360** | `IN+ / IN-` $\rightarrow$ `OUT+ / OUT-` | `12V DC` $\rightarrow$ `5.0V DC` Stabil | Menyuplai pin `5V/VIN` ESP32, `VCC` Relay 2-Ch, Heater MQ-6 (`Pin 1 GX12`), OLED, DHT22, & RTC |

---

## 3. Analisa Kebutuhan Daya & Multi-Opsi Catu Daya (Adaptor PLN, Aki 12V, & Baterai Backup)

### A. Rincian Konsumsi Daya Aktual per Komponen
| Komponen | Tegangan Jalur | Arus Jalur | Beban Setara di Input `12V` | Daya (Watt) | Status Operasi |
| :--- | :---: | :---: | :---: | :---: | :--- |
| **Katup Solenoid `2W-025-08` (1/4" NC)** | `12V DC` | `950 – 1.150 mA` *(inrush ~1,4 A)* | **`950 – 1.150 mA`** | **`11,5 – 13,8 W`** | **ON saat katup TERBUKA** (jam masak). **OFF (`0 W`)** saat terkunci/bocor |
| **Sensor Gas `MQ-6` (Heater $\text{SnO}_2$)** | `5V DC` | `150 – 160 mA` | **`~75 mA`** | **`~0,90 W`** | Kontinu 24 jam (pemantauan gas) |
| **ESP32 DevKit V1 (Wi-Fi + Firebase)** | `5V / 3.3V` | `80 – 140 mA` *(peak TX 250 mA)* | **`~55 mA`** *(peak 120 mA)* | **`~0,65 W`** | Kontinu 24 jam |
| **Modul Relay 2-Channel `5V`** | `5V DC` | `~70 mA` / channel aktif | **`~35 mA`** | **`~0,40 W`** | 1 Ch aktif saat masak (Solenoid) atau saat alarm (Buzzer) |
| **OLED `GME12864-10`, `DHT22`, `RTC`, `EC11`** | `5V / 3.3V` | `~18 – 22 mA` gabungan | **`~10 mA`** | **`~0,12 W`** | Kontinu (RTC dilengkapi baterai koin `CR2032` mandiri) |
| **Sirine Piezo `SFM-27` ($>95\text{ dB}$)** | `12V DC` | `~20 – 25 mA` | **`~25 mA`** | **`~0,30 W`** | Hanya menyala saat darurat bocor / timer selesai |

### B. Total Konsumsi Daya dalam 3 Mode Kerja Sistem
1. **Mode Memasak Aktif (`STATE_NORMAL` — Katup Solenoid Terbuka):**
   * **Arus & Daya Kontinu:** **`~1,12 A – 1,32 A @ 12V` (`13,5 W – 15,8 W`)**.
   * **Arus Puncak Sesaat (*Inrush* `< 50 ms`):** **`~1,60 A – 1,75 A @ 12V` (`~20 W`)**.
2. **Mode Siaga Malam / Toko Tutup / Timer Habis (`STATE_SCHEDULED_LOCK` / `STATE_TIMER_LOCK` — Katup Tertutup):**
   * Solenoid & Relay Solenoid mati total (`0 W`), sedangkan ESP32 + MQ-6 + OLED tetap aktif mengawasi dapur.
   * **Arus & Daya Siaga:** hanya **`~140 mA @ 12V` (`~1,7 W`)**.
3. **Mode Darurat Gas Bocor (`STATE_EMERGENCY` — Katup Diputus & Sirine Menyala):**
   * Solenoid mati (`0 W`) dan Sirine `SFM-27` berbunyi.
   * **Arus & Daya Darurat:** hanya **`~200 mA @ 12V` (`~2,4 W`)**.

### C. Kompatibilitas 3 Sumber Catu Daya (`12V DC`)
1. **Opsi 1 — Adaptor Listrik PLN (`12V 2A` / `12V 3A` Switching SNI, Jack `2.1 × 5.5 mm`):**
   * Beban kerja kontinu `~1,25 A` berada pada **~62% kapasitas adaptor `12V 2A` (`24 W`)** sehingga memiliki margin aman (*headroom* `~38%`). Untuk operasional dapur `12–16 jam` nonstop, disarankan adaptor `12V 2A` murni berstandar SNI atau `12V 3A` (`36 W`).
   * **Keamanan *Fail-Safe* Mati Lampu:** Saat listrik PLN padam, katup solenoid *Normally Closed* otomatis menutup rapat jalur gas dalam `< 0,2 detik`, sementara waktu jam di `RTC DS3231` tetap berjalan berkat baterai `CR2032` dan jadwal tersimpan di memori `NVS` ESP32.
2. **Opsi 2 — Aki Eksternal `12V` (`Lead-Acid / VRLA / LiFePO4` via Jack DC `2.1 × 5.5 mm` untuk PKL / Lapak Outdoor):**
   * **100% *Plug-and-Play* Tanpa Ubah Rangkaian:** Rentang tegangan aki `12V` (`11,5V – 13,8V`) langsung ditoleransi oleh koil solenoid `2W-025-08` serta *Buck Converter* `LM2596 / Mini360` (input `7V – 35V` $\rightarrow$ output tetap `5,0V` stabil).
   * **Estimasi Ketahanan Aki:**
     * **Aki Motor Kering (`12V 5Ah – 7Ah`):** tahan **`4 – 5,5 jam`** mode masak aktif (`~1,25 A`), atau **`35 – 50 jam`** mode jaga malam (`~0,14 A`).
     * **Aki Sprayer / UPS (`12V 12Ah – 20Ah`):** tahan **`9,5 – 16 jam`** mode masak aktif (cukup untuk 1 hari penuh operasional gerobak kuliner *off-grid*).
   * **Pengaman Wajib:** Pastikan polaritas jack **Center-Positive** (`+12V` di pin tengah) dan pasang **Sekering (*Fuse*) `2A – 3A`** pada kabel positif aki.
3. **Opsi 3 — Backup Baterai / Mini-UPS:**
   * **Mini DC-UPS `12V` Eksternal (Direkomendasikan untuk Menopang Solenoid + ESP32):** Dipasang secara *inline* di antara adaptor `12V` dan soket `12V DC` boks SIGAS; mampu menopang seluruh sistem (termasuk katup terbuka) selama `2 – 3 jam` saat listrik padam tanpa memanaskan ruang dalam boks.
   * **Baterai Li-Po Gepeng Internal di Kolong PCB `15 mm` (Khusus Backup Otak & Alarm `5V`):** Kolong bawah PCB (`tinggi bersih 15,0 mm`) dapat memuat `1×` sel *pouch* Li-Po `3.7V 1500 mAh` (tebal `9 mm`) + modul *charger/boost* `5V` yang di-*bypass* dioda ke jalur `5V` ESP32. Saat listrik `12V` padam, katup solenoid otomatis menutup gas (*fail-safe*), sementara baterai internal menjaga **ESP32, sensor MQ-6, OLED, dan alarm tetap aktif selama `~3 – 4 jam` (`~1,7 W`)**.

---

## 4. Parameter Rekomendasi Cetak 3D (*3D Printing Slicer Settings*)

Agar boks SIGAS memiliki kekuatan mekanis tinggi, tahan panas dapur, dan kedap gas:

* **Material Pilihan:** **PETG** (*Polyethylene Terephthalate Glycol*) atau **ABS/ASA**.  
  *(Hindari PLA biasa karena PLA melunak pada suhu $55^\circ\text{C}$ dan rawan meleleh dekat kompor).*
* **Tinggi Lapisan (*Layer Height*):** `0.20 mm` (keseimbangan optimal antara kecepatan dan detail ulir/chamfer).
* **Ketebalan Dinding (*Perimeters / Wall Loops*):** `4 Dinding Keliling` ($\approx 1.6\text{ mm}$ solid wall perimeter).
* **Kerapatan Infill (*Infill Density*):** `25% - 30% Gyroid Infill` (memberikan kekuatan seragam di segala arah benturan mekanis).
* **Suhu Nozzle / Bed:**
  * Nozzle: $235^\circ\text{C} - 245^\circ\text{C}$ (PETG)
  * Heated Bed: $75^\circ\text{C} - 80^\circ\text{C}$
* **Orientasi Bed & Support (V3.0):**
  * **Bodi Bawah (`SIGAS_Base_External_Nepel.stl`):** Letakkan lantai boks mendatar di atas bed (`Z = 0`). **Zero Support Needed** (seluruh kaki rel slide `45°` tanpa jendela *lock*, lubang baut L M5 `2.0 mm`, dan ceruk klep bersudut `45°` *self-bridging*).
  * **Tutup Atas (`SIGAS_Lid_External_Nepel.stl`, `MODE = 2`):** Cetak terbalik mendatar di atas bed agar permukaan atas rata (*smooth textured finish*). Arch visor `45°` & ujung chamfer bilah slide solid `45°` menghadap ke atas sehingga **Zero Support Needed**.
  * **Braket Tunggal Universal (`SIGAS_Universal_Bracket.stl`, `MODE = 4`):** Cetak telentang mendatar (`213.0 x 97.7 mm`, muat aman di bed `220 x 220 mm`). Plat dasar `3.50 mm` + parit mengambang `1.50 mm` + 2 ceruk baut L M5 `1.65 mm`, 4 kuping *suction cup* simetris (`pitch 45.0 mm`), 4 menara pengepas tirus, 8 rusuk penopang (termasuk 2 rusuk sudut kiri), dan 2 tuas klep samping **Zero Support Needed**.

---

## 5. Varian Produksi PCB Custom 1-Blok (KiCad `SIGAS_Mainboard_V4` — `90 × 68 mm`)

Untuk produksi massal/manufaktur pabrik (*PCB FAB + SMT/THT Assembly*), seluruh rangkaian kendali utama pada PCB bolong Pertinak digabung menjadi **1 papan PCB 2-Layer FR4 `90 × 68 mm`** di folder [`sigas-pcb-kicad`](file:///c:/Users/HP/Documents/Lomba/sigas-stempreneur/sigas-pcb-kicad):
- **Arsitektur Terintegrasi:** `ESP32-WROOM-32E (ESP-32S)` + Buck `LM2596S-5.0` (`12V → 5V`) + LDO `AMS1117-3.3` (`5V → 3.3V`) + RTC `DS3231MZ` & baterai `CR1220` + **2× Relay `5V` (`SRD-05VDC-SL-C`)** dengan driver optocoupler terisolasi `PC817C + SS8050 + Dioda M7`, serta `2× Dioda Flyback 1N4007` THT pada output beban.
- **Pemrograman Hemat Tanpa CH340:** Header UART `1×6 Pin 2.54 mm` (`J2`: `+3V3, GND, TXD0, RXD0, EN, IO0`) + tombol taktil `SW1 (RST)` & `SW2 (BOOT)` untuk *flashing* awal via modul USB-TTL eksternal (dan pembaruan lanjutan via OTA Wi-Fi).
- **Konektor *Plug-and-Play* ke Komponen Beli Jadi & Panel Boks:**
  - `J1` (**Terminal Block `5.08 mm 2-Pin`**): `+12V_IN` & `GND` (dari Socket DC Barrel / Adaptor 12V).
  - `J8` (**Terminal Block `2.54 mm 2-Pin`**): `BUZ_12V` & `GND` (ke Piezo Buzzer `SFM-27`).
  - `J9` (**Terminal Block `2.54 mm 2-Pin`**): `SOL_12V` & `GND` (ke Koil Solenoid `2W-025-08`).
  - `J3` (**`JST-XH 3-Pin`**): `DHT22` (`+3V3, DATA/GPIO27, GND` + *pull-up* `4.7kΩ` `R6`).
  - `J4` (**`JST-XH 3-Pin`**): `MQ-6` via `GX12-3` (`+5V, GND, AOUT/GPIO34` + filter `100nF` `C12`).
  - `J5` (**`JST-XH 4-Pin`**): `OLED 0.96"` (`GND, +3V3, SCL/GPIO22, SDA/GPIO21`).
  - `J6` (**`JST-XH 5-Pin`**): `Rotary Encoder EC11` (`CLK/GPIO25, DT/GPIO26, GND, SW/GPIO32, GND`) + **2× Kapasitor Milar `103J` (`C13, C14`)** & *pull-up* `10kΩ` (`R7–R9`).
  - `J7` (**`JST-XH 2-Pin`**): `Tombol Override Belakang 12 mm` (`GPIO4, GND` + *debounce RC* `10kΩ/100nF`).
- **Daftar Komponen Manufaktur & Kelengkapan:** Lihat [`SIGAS_Mainboard_V4_BOM.csv`](file:///c:/Users/HP/Documents/Lomba/sigas-stempreneur/sigas-pcb-kicad/exports/SIGAS_Mainboard_V4_BOM.csv), [`SIGAS_Mainboard_V4_CPL.csv`](file:///c:/Users/HP/Documents/Lomba/sigas-stempreneur/sigas-pcb-kicad/exports/SIGAS_Mainboard_V4_CPL.csv), [`SIGAS_Mainboard_V4_Gerbers_JLCPCB.zip`](file:///c:/Users/HP/Documents/Lomba/sigas-stempreneur/sigas-pcb-kicad/gerbers/SIGAS_Mainboard_V4_Gerbers_JLCPCB.zip), dan *sheet* **`HPP_PCB_V4_KiCad`** pada [`SIGAS_Analisa_HPP_Produksi.xlsx`](file:///c:/Users/HP/Documents/Lomba/sigas-stempreneur/SIGAS_Konteks_PitchDeck_BMC/SIGAS_Analisa_HPP_Produksi.xlsx).
