# SIGAS — SPESIFIKASI TEKNIS, BILL OF MATERIALS (BOM) & WIRING PINOUT
**Lampiran Rekayasa Elektronik & Rencana Anggaran Biaya (RAB)**  
**Standar Produk:** Hardware SIGAS V3.0 — SMK Telkom Purwokerto  

---

## 1. Bill of Materials (BOM) & Rincian Harga Pokok Produksi (HPP)

Tabel berikut adalah rincian biaya komponen nyata (*real purchasing cost*) per 1 unit perangkat SIGAS:

| No | Nama Komponen & Spesifikasi | Jumlah | Estimasi Harga Satuan | Subtotal | Keterangan Sumber / Pemasok |
|:---|:---|:---:|:---:|:---:|:---|
| **A. Komponen Aktuasi Mekanis & Gas** | | | | | |
| 1 | **Katup Solenoid Kuningan 2W-025-08** (1/4'' BSP, 12V DC, Normal Close, Tekanan 0-8 bar, Diafragma NBR) | 1 pcs | Rp 75.000 | Rp 75.000 | Tokopedia / Distributor Valve |
| 2 | **Nepel Kuningan Selang Gas LPG** (Drat Luar 1/4'' ke Selang Duri 3/8'' / 10 mm) | 2 pcs | Rp 7.500 | Rp 15.000 | Toko Teknik / Hardware Store |
| 3 | **Klem Selang Stainless Steel 5/8''** (Klem kuping putar manual) | 2 pcs | Rp 2.500 | Rp 5.000 | Toko Perkakas Kompor |
| **B. Komponen Mikrokontroler & Elektronik** | | | | | |
| 4 | **ESP32 DevKit V1 30-Pin** (WiFi + Bluetooth, Dual-Core 240MHz, 4MB Flash) | 1 pcs | Rp 45.000 | Rp 45.000 | Marketplace Elektronik |
| 5 | **Modul Relay 2-Channel 5V Optocoupler** (Pemicu Solenoid 12V terisolasi) | 1 pcs | Rp 12.000 | Rp 12.000 | Toko Robotika / IoT |
| 6 | **Modul Sensor Gas MQ-6 LPG/Propane** (Analog Out + Digital Out terkalibrasi) | 1 pcs | Rp 18.000 | Rp 18.000 | Toko Sensor IoT |
| 7 | **Modul Layar OLED 0.96'' I2C SSD1306** (128x64 Pixel, Biru/Putih, 4-Pin) | 1 pcs | Rp 20.000 | Rp 20.000 | Toko Elektronik Display |
| 8 | **Modul RTC DS3231 I2C + Baterai CR2032** (Jam presisi tinggi dengan osilator TCXO) | 1 pcs | Rp 15.000 | Rp 15.000 | Toko Modul Mikrokontroler |
| 9 | **Active Piezo Siren SFM-27 Ø 22.7 mm 12V** (Suara keras $>95\text{ dB}$, continuous beep) | 1 pcs | Rp 10.000 | Rp 10.000 | Distributor Alarm Elektronik |
| 10 | **Tombol Sakelar Push Button Logam 12 mm Momentary** (Dipasang di dinding samping kanan — Override/Mute) | 1 pcs | Rp 7.000 | Rp 7.000 | Toko Sakelar Elektronik |
| 10B | **Modul Rotary Encoder Switch KY-040 + Knob Topi** (Dipasang di tutup atas — Interactive Cooking Timer) | 1 pcs | Rp 8.000 | Rp 8.000 | Toko Modul Arduino / IoT |
| 11 | **DC Step-Down Buck Converter LM2596 / Mini360** (Konversi 12V ke 5V 2A untuk ESP32) | 1 pcs | Rp 8.000 | Rp 8.000 | Toko Modul Daya |
| 12 | **DC Power Jack Female Gold 2.1 x 5.5 mm (M8×1 Panel Mount)** (Input daya 12V di dinding depan) | 1 pcs | Rp 3.500 | Rp 3.500 | Toko Komponen Pasif |
| 12B | **Konektor Aviation Plug 3-Pin 12 mm (GX12-3 Male-Female Set)** (Konektor logam ulir PnP lepas-pasang kabel sensor gas) | 1 set | Rp 8.000 | Rp 8.000 | Toko Konektor Industri |
| **C. Casing & Aksesori Mekanis 3D Printing** | | | | | |
| 13 | **Bahan Filamen 3D Printing PETG Solid (350 gram)** (Bodi boks, tutup, braket, clamp) | 350 g | Rp 100.000 / kg | Rp 35.000 | Brand Lokal (eSun / Sunlu PETG) |
| 14 | **Paket Baut & Mur Logam** (4 Mur M4, 4 Baut M4x16mm, 4 Baut M3x25/30mm tutup, 4 Sekrup M3x10/12mm spacer PCB 1.5cm, 2 Baut M4/M5 countersunk solenoid, 4 Baut M2.5x8mm) | 1 set | Rp 6.000 | Rp 6.000 | Toko Baut Mur Teknik |
| 15 | **Kabel Harness JST-XH & DuPont 4-Pin** (Konektor kabel sensor gantung 1.5 meter) | 1 set | Rp 6.000 | Rp 6.000 | Toko Perkabelan |
| **D. Pengemasan & Kelengkapan Produk** | | | | | |
| 16 | **Adaptor Daya Switching 12V 2A Standar SNI** (Catu daya utama listrik boks) | 1 pcs | Rp 20.000 | Rp 20.000 | Distributor Adaptor |
| 17 | **Kardus Kemasan Sablon + Buku Panduan Bergambar + Stiker QR** | 1 set | Rp 10.000 | Rp 10.000 | Percetakan Lokal Purwokerto |
| **TOTAL HARGA POKOK PRODUKSI (HPP / COGS)** | | | | **`Rp 305.000`** *(Pembelian Ritel)*<br>**`Rp 275.000`** *(Pembelian Grosir 50+ unit)* |
| **HARGA JUAL RITEL RESMI (RECOMMENDED RETAIL PRICE)** | | | | **`Rp 499.000,-`** |
| **MARGIN KOTOR PENJUALAN PER UNIT** | | | | **`Rp 224.000,-` (44.9% Margin)** |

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

### C. Aktuator, Rotary Cooking Timer (KY-040) & Tombol Override Samping
| Perangkat | Pin Komponen | Pin ESP32 (`config.h`) | Keterangan Sirkuit |
| :--- | :---: | :---: | :--- |
| **Relay Ch 1 (Sirine Buzzer 12V)** | `IN1` | `GPIO 18` | Pemicu *Active LOW* membunyikan Piezo SFM-27 ($>95\text{ dB}$) |
| **Relay Ch 2 (Solenoid 12V NC)** | `IN2` | `GPIO 19` | Pemicu *Active LOW* membuka katup solenoid 12V (`HIGH` = tutup putus gas) |
| **Rotary Encoder KY-040 (Atas)** | `CLK / DT / SW` | `GPIO 25 / 26 / 32` | Putar: Set durasi timer masak | Klik `SW`: Start/Pause/Reset Timer |
| **Push Button OVERRIDE (Samping)** | `Kaki 1 / Kaki 2` | `GPIO 4` / `GND` | *Active-LOW* (`INPUT_PULLUP`): `<2.5s` mute, `2.5-8s` toggle katup, `>8s` AP portal |

---

## 3. Parameter Rekomendasi Cetak 3D (*3D Printing Slicer Settings*)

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
  * **Bodi Bawah (`SIGAS_Base_External_Nepel.stl`):** Letakkan lantai boks mendatar di atas bed (`Z = 0`). **Zero Support Needed** (seluruh kaki rel C-channel `45°`, jendela klik rel, dan ceruk klep bersudut `45°` *self-bridging*).
  * **Tutup Atas (`SIGAS_Lid_External_Nepel.stl`, `MODE = 2`):** Cetak terbalik mendatar di atas bed agar permukaan atas rata (*smooth textured finish*). Arch visor `45°` & gigi klip rel menghadap ke atas sehingga **Zero Support Needed**.
  * **Braket Tunggal Universal (`SIGAS_Universal_Bracket.stl`, `MODE = 4`):** Cetak telentang mendatar (`213.0 x 93.9 mm`, muat aman di bed `220 x 220 mm`). Lantai punggung datar solid `5.0 mm`, 4 menara pengepas tirus, 8 rusuk penopang, dan 2 tuas klep samping **Zero Support Needed**.
