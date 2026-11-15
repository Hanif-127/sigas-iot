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
| 10 | **Tombol Sakelar Push Button Logam 12 mm Momentary** (Stainless steel flush) | 1 pcs | Rp 7.000 | Rp 7.000 | Toko Sakelar Elektronik |
| 11 | **DC Step-Down Buck Converter LM2596 / Mini360** (Konversi 12V ke 5V 2A untuk ESP32) | 1 pcs | Rp 8.000 | Rp 8.000 | Toko Modul Daya |
| 12 | **DC Power Jack Female 5.5 x 2.1 mm** (Input daya dari adaptor 12V) | 1 pcs | Rp 2.000 | Rp 2.000 | Toko Komponen Pasif |
| **C. Casing & Aksesori Mekanis 3D Printing** | | | | | |
| 13 | **Bahan Filamen 3D Printing PETG Solid (350 gram)** (Bodi boks, tutup, braket, clamp) | 350 g | Rp 100.000 / kg | Rp 35.000 | Brand Lokal (eSun / Sunlu PETG) |
| 14 | **Paket Baut & Mur Logam** (4 Mur M4, 4 Baut M4x16mm, 4 Baut M3x20mm, 4 Baut M2.5x8mm) | 1 set | Rp 5.000 | Rp 5.000 | Toko Baut Mur Teknik |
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

### B. Sensor Gas MQ-6 Pod Satelit (Kabel Panjang 1.5 Meter ke Lantai)
| Pin Modul MQ-6 | Pin ESP32 DevKit V1 | Keterangan Sinyal |
| :---: | :---: | :--- |
| `VCC` | `5V` (dari Buck Converter) | Pemanas heater sensor MQ-6 ($5\text{V} \pm 0.1\text{V}$) |
| `GND` | `GND` | Ground bersama |
| `AOUT` | `GPIO 34` (ADC1 Channel 6) | Input sinyal analog konsentrasi gas (0–3.3V) |
| `DOUT` | `GPIO 35` (Input Only) | Input sinyal digital komparator threshold cadangan |

### C. Aktuator & Kontrol Antarmuka Tutup
| Perangkat | Pin Komponen | Pin ESP32 | Keterangan Sirkuit |
| :--- | :---: | :---: | :--- |
| **Modul Relay Solenoid** | `IN1` | `GPIO 19` | Pemicu *Active LOW* membuka katup solenoid 12V |
| | `VCC` & `GND` | `5V` & `GND` | Catu daya koil relay optocoupler |
| **Piezo Buzzer SFM-27** | `Kabel Merah (+)` | Melalui Transistor / Relay Ch2 | Diberi tegangan 12V saat alarm aktif ($>95\text{ dB}$) |
| | `Kabel Hitam (-)` | `GND` | Ground daya 12V |
| **Push Button RESET** | `Kaki 1` | `GPIO 18` (Internal Pull-Up) | Ditekan $\rightarrow$ membaca sinyal `LOW` (GND) |
| | `Kaki 2` | `GND` | Ground penarik sinyal sakelar |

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
* **Orientasi Bed & Support:**
  * **Bodi Bawah (Base):** Letakkan lantai boks mendatar di atas bed ($Z = 0$ menghadap bed). **Zero Support Needed** (tanpa penyangga karena U-slot dan saku nepel dirancang bersudut $45^\circ$ self-bridging).
  * **Tutup Atas (Lid):** Cetak terbalik mendatar di atas bed (`MODE = 2` sudah otomatis membalik tutup $180^\circ$ di OpenSCAD) sehingga permukaan luar boks memiliki tekstur rata (*smooth textured bed finish*).
  * **Braket Dinding:** Cetak telentang mendatar (`MODE = 4`). Rel dovetail menghadap ke atas. **Zero Support Needed**.
