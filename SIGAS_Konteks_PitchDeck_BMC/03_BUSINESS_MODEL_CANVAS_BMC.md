# SIGAS — BUSINESS MODEL CANVAS (BMC) LENGKAP & TERVALIDASI
**Kompetisi:** STEAMPreneur SMK Nasional 2026 / APICTA 2026  
**Inovasi:** SIGAS (Sistem Integrasi Gas Aman) — SMK Telkom Purwokerto  

Berikut adalah analisis mendalam **9 Blok Business Model Canvas (BMC)** produk SIGAS, dirancang khusus dengan argumentasi logis, data lapangan, dan proyeksi keuangan yang kokoh untuk memukau dewan juri kompetisi bisnis dan kewirausahaan teknologi.

---

```
+-----------------------------------------------------------------------------------------------------------------------+
| 8. KEY PARTNERS         | 7. KEY ACTIVITIES      | 2. VALUE PROPOSITIONS  | 4. CUSTOMER RELATIONS  | 1. CUSTOMER SEGMENTS   |
| • Supplier Komponen     | • Produksi & Kalibrasi | • Deteksi Cepat <1.2s  | • Edukasi & Pelatihan  | • UMKM Kuliner Mikro   |
|   (Kuningan & Elektronik)|   Hardware Boks SIGAS  |   di Lantai (Pod Satelit)|   Pemasangan Aman      |   (Warung, PKL, Kios)  |
| • Asosiasi Pedagang     | • Pemeliharaan Cloud   | • Pemutusan Fisik      | • Layanan Purna Jual & | • Pengelola Food Court |
|   Pasar & Paguyuban     |   & Aplikasi Flutter   |   Otomatis <1.0s       |   Penggantian Sensor   |   & Pujasera Terpadu   |
| • Koperasi Simpan Pinjam| • Pemasaran Klaster B2B| • Isolasi Termal Solid | • Garansi Unit 1 Tahun | • Pengelola Kantin     |
|   (Skema Cicilan Murah) | • Uji Standar K3       | • Bebas Internet       |                        |   Sekolah & Kampus     |
| • Dinas Koperasi & UKM  |                        |   (Edge-Autonomous)    |                        | • Cloud Kitchen        |
|   serta Damkar Daerah   |                        | • Jadwal Tutup Toko    |                        |   Clusters             |
|-------------------------+------------------------|   Otomatis (RTC DS3231)|------------------------+------------------------|
| 6. KEY RESOURCES                                 | • Harga Terjangkau     | 3. CHANNELS                                     |
| • Desain Parametrik CAD & Mesin 3D Printer 3D FDM|   (< Rp 500.000)       | • Kemitraan Koperasi Pasar & Asosiasi UMKM      |
| • Firmware ESP32 Edge & Arsitektur Cloud Firebase|                        | • Penjualan Langsung Direct B2B ke Pengelola    |
| • Tim Rekayasa IoT & Mentor SMK Telkom Purwokerto|                        | • Marketplace Online (Shopee, Tokopedia)       |
| • Laboratorium Perakitan & Kalibrasi Gas        |                        | • Demo Lapangan Bersama Dinas Pemadam Kebakaran |
+--------------------------------------------------+------------------------+-------------------------------------------------+
| 9. COST STRUCTURE                                                         | 5. REVENUE STREAMS                              |
| • HPP Hardware Grosir Rp 298.500/unit (Ritel Eceran Rp 368.000/unit)      | • Penjualan Hardware Utama Unit Baru (Rp 499.000) |
| • Biaya Operasional Cloud Server Firebase & Domain                       | • Penjualan Paket Klaster B2B Food Court (Diskon Grosir)|
| • Biaya R&D, Pengujian & Sertifikasi Uji Mutu K3                          | • Jasa Instalasi & Pemasangan Lapangan (Rp 50.000) |
| • Biaya Pemasaran, Brosur Edukasi & Komisi Mitra Koperasi                | • Penggantian & Kalibrasi Pod Sensor Tahunan (Rp 45.000) |
+-----------------------------------------------------------------------------------------------------------------------+
```

---

## 1. Customer Segments (Segmen Pelanggan)
SIGAS membagi target konsumen menjadi dua tingkatan (*B2C Direct* dan *B2B Cluster*):

### A. Primary Users — Segmen Mikro B2C (Grassroots MSMEs)
* **Profil:** Pemilik warung makan tradisional (Warung Tegal, Warung Padang, Warung Rames, Pecel Lele, Nasi Goreng).
* **Karakteristik:** Memasak menggunakan tabung LPG 3 kg selama 10–14 jam setiap hari, ruang dapur sempit (ukuran kios $2 \times 3\text{ meter}$), memiliki kebiasaan membiarkan regulator terpasang bertekanan di malam hari.
* **Pain Points:** Takut kebakaran saat warung ditinggal tutup, takut selang digigit tikus, cemas dengan karet seal tabung yang sering bocor dan mendesis.

### B. Decision Makers / Paying Entities — Segmen B2B Produksi Pangan, Dapur MBG & Kawasan Industri
* **Dapur Satuan Pelayanan Pemenuhan Gizi (SPPG) — Program Makan Bergizi Gratis (MBG):** Memasak 2.500–3.000 porsi/hari mulai pukul 02.00 dini hari; membutuhkan *Rotary Batch Timer* anti-lupa dan pengawasan kebocoran multi-tungku.
* **UMKM Produksi & Pengolahan Pangan Kompleks:** Produsen selai buah, dodol/jenang, gula aren/semut, pasteurisasi susu LTLT (30 menit presisi), pabrik tahu-tempe (rawan *foam boil-over flameout*), perebusan kaldu bakso 4–8 jam, *roastery* kopi, dan *bakery deck oven*.
* **Pengelola Sentra Kuliner, Pujasera, Cloud Kitchen & Kantin Sekolah/Kampus:** Menaungi 20–50 kios dalam satu atap bersama dan membutuhkan *RTC Night Auto-Lockout* serta audit log keselamatan K3 untuk menekan risiko kebakaran & premi asuransi.
*(Lihat analisa lengkap skalabilitas UMKM kompleks & industri besar di [`07_ANALISA_BMC_SKALABILITAS_UMKM_KOMPLEKS_DAN_INDUSTRI.md`](./07_ANALISA_BMC_SKALABILITAS_UMKM_KOMPLEKS_DAN_INDUSTRI.md)).*

---

## 2. Value Propositions (Proporsi Nilai)
Mengapa konsumen harus memilih SIGAS dibandingkan solusi lain?

1. **Physical Auto-Cutoff $< 0,2\text{ Detik}$ & Pemutus Segitiga Api ($1.400^\circ\text{C}$):**
   Katup solenoid kuningan padat 2W-025-08 memutus suplai gas secara fisik seketika saat bocor atau *flameout*, sekaligus langsung memadamkan api kompor aktif ($1.400^\circ\text{C}$) dan mengunci *lock-up pressure* ($\le 41\text{ mbar}$ SNI 7369:2012) bahkan ketika rembesan berasal dari karet seal bawah regulator.
2. **Interactive Rotary Batch Cooking Timer (EC11 Bare — *Safety + Daily Productivity*):**
   Kenop putar interaktif di permukaan atas boks untuk menyetel timer masakan (1 menit – 8 jam) yang otomatis mematikan kompor saat waktu habis (`00:00`), mencegah lupa mematikan kompor (*unattended cooking / boil-dry*) dan mencegah adonan selai/dodol/susu/roti hangus.
3. **Floor-Level Satellite Sensing (Akurat Sesuai Sains Gas):**
   Sensor satelit MQ-6 ditempatkan di dekat lantai (ketinggian 10–15 cm) karena gas LPG lebih berat daripada udara, mendeteksi akumulasi kebocoran jauh sebelum gas naik ke permukaan sumber api.
3. **Edge-Autonomous Safety (Mandiri Tanpa Ketergantungan Internet):**
   Sistem interlock pemutusan gas 100% diproses di mikrokontroler lokal ESP32. Jika WiFi kios mati atau kuota internet habis, katup tetap bekerja memutus gas.
4. **Night Auto-Lockout via Hardware RTC DS3231:**
   Katup gas otomatis tertutup saat jam tutup warung (misal jam 21:00 malam), menghilangkan risiko gas mengalir tanpa pengawasan di malam hari.
5. **Pemasangan Mandiri (*Plug-and-Play*) Tanpa Potong Pipa:**
   Desain nepel gas eksternal standar kuningan $1/4'' \times 3/8''$ langsung cocok dengan selang regulator kompor gas SNI tanpa perlu panggil tukang pipa.
6. **Harga Terjangkau untuk Usaha Mikro:**
   Dengan harga **Rp 499.000,-**, UMKM mendapatkan proteksi sekelas sistem industri bernilai jutaan rupiah.

---

## 3. Channels (Saluran Distribusi & Penjualan)
Bagaimana SIGAS menjangkau dan mengirimkan nilai kepada pelanggan?

1. **Kemitraan Koperasi Pedagang Pasar & Paguyuban UMKM:**
   Menjadikan koperasi pasar sebagai distributor resmi di tingkat sentra kuliner, di mana anggota koperasi dapat membeli SIGAS dengan sistem potong saldo / cicilan harian yang ringan.
2. **Direct B2B Sales ke Pengelola Sentra Kuliner:**
   Pendekatan langsung (*B2B pitching*) kepada pengelola sentra UMKM dan pengelola kantin yayasan pendidikan dengan menawarkan paket klaster lengkap dashboard terpusat.
3. **E-Commerce & Digital Storefront:**
   Toko resmi di Shopee dan Tokopedia untuk melayani pesanan pemilik warung perorangan dari luar kota.
4. **Sosialisasi & Workshop K3 Bersama Dinas Damkar Daerah:**
   Mengadakan demo keselamatan kebakaran gas gratis bersama Dinas Pemadam Kebakaran dan BPBD kota setempat untuk membangun *brand trust* dan kesadaran bahaya gas.

---

## 4. Customer Relationships (Hubungan Pelanggan)
Bagaimana SIGAS mempertahankan dan merawat kepercayaan pelanggan?

1. **Edukasi & Pendampingan Pemasangan:**
   Menyediakan buku panduan bergambar, video tutorial pemasangan di YouTube/TikTok, dan stiker QR Code bantuan langsung di atas boks bodi SIGAS.
2. **Layanan Purna Jual & Garansi:**
   Garansi tukar unit baru 1 tahun untuk kerusakan hardware pabrik.
3. **Layanan Pengingat Kalibrasi Sensor Otomatis:**
   Aplikasi mobile secara otomatis memberikan notifikasi pengingat servis setelah 18 bulan penggunaan untuk mengganti pod sensor satelit MQ-6 demi menjaga akurasi sensor.
4. **Komunitas Pedagang Aman Gas (SIGAS Safety Community):**
   Grup WhatsApp/Telegram antar pemilik kios untuk berbagi tips perawatan kompor dan bantuan teknis darurat.

---

## 5. Revenue Streams (Arus Pendapatan)
Dari mana saja aliran pemasukan SIGAS berasal?

| No | Sumber Pendapatan | Deskripsi | Estimasi Harga / Margin |
|:---|:---|:---|:---|
| 1 | **Penjualan Unit Utama (B2C)** | 1 Paket Lengkap Boks SIGAS V3.0 + Sensor Pod MQ-6 Kompak (GX12-3) + Adaptor 12V 2A + Braket Universal | **Rp 499.000 / unit** (Margin Grosir 40,2% / Rp 200.500) |
| 2 | **Paket Klaster B2B (Multi-Unit)** | Pembelian bundel 10–30 unit untuk pengelola food court dengan diskon volume 10% | **Rp 450.000 / unit** (Margin Grosir 33,7% / Rp 151.500) |
| 3 | **Penjualan Pod Sensor Pengganti** | Pod sensor MQ-6 siap colok untuk penggantian berkala setiap 1.5 - 2 tahun | **Rp 45.000 / pod** (Margin Kotor 55.0%) |
| 4 | **Jasa Pemasangan & Pengujian K3** | Layanan pasang di tempat dan pengujian kebocoran pipa bagi yang tidak ingin pasang sendiri | **Rp 50.000 / titik pasang** |
| 5 | **Skema Cicilan Koperasi** | Kemitraan bagi hasil bunga cicilan ringan dengan koperasi pedagang | **Rp 45.000 / bulan $\times$ 12 bulan** |

---

## 6. Key Resources (Sumber Daya Kunci)

1. **Aset Intelektual & Desain Fisik:**
   * Desain parametrik 3D CAD (*OpenSCAD*) boks tahan panas dan braket universal tunggal terdaftar HKI desain industri.
   * Kode firmware ESP32 berbasis *FreeRTOS / C++* dengan algoritma *moving-average filter* anti-false-alarm.
   * Source code aplikasi Flutter cross-platform (Android & iOS).
2. **Infrastruktur Produksi & Perakitan:**
   * Farm 3D Printer (PETG/ABS filament) di bengkel kerja IoT SMK Telkom Purwokerto untuk pencetakan boks presisi.
   * Ruang kalibrasi sensor gas tertutup untuk uji kalibrasi gas LPG murni.
3. **Sumber Daya Manusia (SDM):**
   * Tim siswa terampil SMK Telkom Purwokerto di bidang Embedded Systems, Mobile Development, dan Business Pitching.
   * Guru pembimbing bersertifikasi di bidang elektronika industri dan kewirausahaan.

---

## 7. Key Activities (Aktivitas Kunci)

1. **Manufaktur & Quality Control (QC) Hardware:**
   * Mencetak bodi boks, tutup atas, klem OLED, klem buzzer, dan braket universal lantai/dinding dengan standar manifold 100%.
   * Perakitan PCB, penyolderan terminal block, dan perakitan katup solenoid kuningan.
   * Pengujian uji kebocoran tekanan katup hingga 2 bar sebelum dikemas.
2. **Pengembangan & Pemeliharaan Software:**
   * Pembaruan berkala aplikasi Flutter di Google Play Store.
   * Pemeliharaan database Firebase dan kuota pengiriman notifikasi FCM darurat.
3. **Pemasaran, Penjualan & Demo Lapangan:**
   * Melakukan canvassing dan demo langsung di pasar-pasar tradisional dan sentra PKL.
   * Menghadiri pameran inovasi STEAM, pameran kewirausahaan SMK, dan kompetisi pitching investor.

---

## 8. Key Partnerships (Kemitraan Strategis)

1. **Supplier Komponen Elektronik & Solenoid Kuningan:**
   Penyedia katup solenoid 2W-025-08, modul ESP32, dan sensor MQ-6 berkualitas grade A dengan harga grosir langsung dari distributor resmi.
2. **Koperasi Pedagang Pasar & Paguyuban Sentra Kuliner:**
   Mitra strategis untuk penyaluran unit secara massal ke ratusan kios binaan dengan skema pembayaran terjangkau.
3. **Dinas Tenaga Kerja & Dinas Pemadam Kebakaran (Damkar):**
   Dukungan legitimasi keselamatan kerja (K3) serta rekomendasi resmi alat proteksi kebakaran dapur mandiri.
4. **PT Telkom Indonesia / Yayasan Pendidikan Telkom (YPT):**
   Dukungan fasilitas inkubasi bisnis rintisan, jaringan industri, dan pendanaan awal pengembangan produk.

---

## 9. Cost Structure (Struktur Biaya)

Biaya diklasifikasikan menjadi Biaya Tetap (*Fixed Costs*) dan Biaya Variabel (*Variable Costs*):

### A. Biaya Variabel per Unit Produk (HPP Ritel = Rp 368.000 | Skala Grosir ≥50 Unit = Rp 298.500)
* **Aktuasi & Gas (`Rp 95.000` ritel / `Rp 80.000` grosir):** Katup Solenoid Kuningan 1/4'' 2W-025-08 (`Rp 75.000`) + 2 Nepel Hex `16 mm` (`Rp 15.000`) + 2 Klem Selang 5/8'' (`Rp 5.000`).
* **Mikrokontroler, Sensor & Antarmuka (`Rp 180.500` ritel / `Rp 144.500` grosir):**
  * ESP32 DevKit V1 30-Pin (`Rp 45.000`), Relay 2-Ch 5V (`Rp 12.000`), Sensor Gas MQ-6 (`Rp 18.000`), **Sensor Suhu DHT22** (`Rp 22.000`), OLED 0.96'' (`Rp 20.000`), RTC DS3231 + CR2032 (`Rp 15.000`), Sirine SFM-27 12V (`Rp 10.000`), **Rotary Encoder EC11 Bare + Kenop Rok + `2× Milar 103`** (`Rp 8.000`), **Push Button Logam 12mm** (`Rp 7.000`), Buck Converter (`Rp 8.000`), **Socket DC Barrel M8×1** (`Rp 3.500`), **Konektor Aviation Plug GX12-3 Set** (`Rp 8.000`), **PCB Bolong Pertinak 9,2×7,0 cm** (`Rp 4.000`).
* **Casing 3D Print, Suction Cup, Fastener & Proteksi (`Rp 62.500` ritel / `Rp 50.000` grosir):** Filamen PETG Solid `350 gram` (`Rp 35.000`), **5× Suction Cup Ø 40 mm M4 + Mur Knurling** (`Rp 12.500`), Paket Baut L & Sekrup Presisi (`M3×30 / M3×16 / M3×10 / M5×12 / M2,5×6 / M2×8` + Sekrup/Fischer Dinding, `Rp 7.000`), Kabel 3-isi *Shielded* sensor `1.5m`, `1× Dioda 1N4007` anti Back-EMF, Heatshrink & Timah (`Rp 8.000`).
* **Adaptor & Kemasan (`Rp 30.000` ritel / `Rp 24.000` grosir):** Adaptor Daya 12V 2A SNI (`Rp 20.000`), Kardus Kemasan Sablon + Buku Panduan + Stiker QR (`Rp 10.000`).

### B. Biaya Operasional & Pemasaran (Fixed Costs per Bulan)
* Listrik Farm 3D Printer & Bengkel Perakitan: **Rp 300.000 / bulan**
* Langganan Layanan Firebase Cloud & Server: **Rp 150.000 / bulan**
* Biaya Transportasi & Demo Pemasaran Lapangan: **Rp 500.000 / bulan**
* Promosi Digital & Brosur Sosialisasi K3: **Rp 250.000 / bulan**
* **Total Biaya Operasional Tetap:** **Rp 1.200.000 / bulan**
