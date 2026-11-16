# ANALISA BMC LANJUTAN & SKALABILITAS SIGAS: DARI UMKM KULINER KE UMKM KOMPLEKS & INDUSTRI MENENGAH-BESAR

**Dokumen Pengembangan Model Bisnis (BMC), Segmentasi B2B Industri, & Skalabilitas Teknis**  
**Proyek:** SIGAS (Sistem Integrasi Gas Aman) — SMK Telkom Purwokerto  
**Target Kompetisi:** STEAMPreneur SMK Nasional 2026 & APICTA 2026  

---

## 1. Transformasi Value Proposition & Business Model Canvas (BMC)

Dengan menggabungkan **3 Pilar Kemampuan**:
1. **Interactive Rotary Batch Cooking Timer (KY-040)** — Otomatisasi pemutusan kompor sesuai durasi masak (*anti-lupa, anti-gosong, presisi batch produksi*),
2. **Autonomous Floor-Level Gas Leak & Flameout Cutoff ($<0,2\text{ detik}$)** — Pemutusan fisik saat bocor atau api mati tersiram rebusan,
3. **Multi-Unit Cloud Telemetry & RTC Shift Scheduling** — Pengawasan klaster puluhan tungku & penguncian otomatis luar jam kerja,

maka pasar SIGAS **tidak lagi terbatas pada warung kaki lima**, melainkan meluas secara vertikal ke **UMKM Pengolahan Pangan Kompleks, Dapur Komunal Pemerintah (MBG), hingga Industri Manufaktur Menengah-Besar**.

```mermaid
flowchart TD
    CORE["Otak Kontrol SIGAS V3.0+\n(ESP32 + Rotary Timer KY-040 + Sensor Lantai MQ-6 + Cloud Flutter)"]
    
    subgraph Tier 1 [Tier 1: UMKM Mikro & Kuliner Harian]
        T1_VALVE["Katup 1/4'' (2W-025-08)\nNepel Selang LPG 3/8''"]
        T1_USER["• Warung Makan, PKL, Ruko\n• Kios Pujasera & Kantin\n• Dapur Rumah Tangga / Kos"]
        T1_VALVE --> T1_USER
    end

    subgraph Tier 2 [Tier 2: UMKM Produksi Kompleks & Dapur Massal]
        T2_VALVE["Katup 1/4'' s/d 1/2'' (2W-160-15)\nJalur Tungku Ganda / Oven"]
        T2_USER["• Dapur SPPG Makan Bergizi Gratis (MBG)\n• Produksi Selai, Dodol, Gula Aren\n• Pasteurisasi Susu & Minuman Herbal\n• Pabrik Tahu-Tempe, Kaldu Bakso, Bakery"]
        T2_VALVE --> T2_USER
    end

    subgraph Tier 3 [Tier 3: Industri Menengah-Besar & Kawasan]
        T3_VALVE["Katup 3/4'' - 1'' (2W-200-20 / DN25)\nManifold Pipa Gas Tabung 50 kg"]
        T3_USER["• Sentral Gas Hotel, Restoran & Katering (HoReCa)\n• Cloud Kitchen & Food Court Mall\n• Pabrik Pengolahan Makanan & Roastery\n• Laboratorium Kimia SMK / Universitas"]
        T3_VALVE --> T3_USER
    end

    CORE --> Tier_1
    CORE --> Tier_2
    CORE --> Tier_3
```

---

## 2. Analisa Mendalam 6 Sektor UMKM Kompleks & Industri yang Sangat Membutuhkan SIGAS

Berikut adalah hasil riset kebutuhan operasional nyata di mana kombinasi **Smart Batch Timer + Deteksi Cepat Kebocoran/Flameout Gas** menjadi kebutuhan krusial yang menghasilkan ROI (*Return on Investment*) langsung bagi pelaku usaha:

### 1. Dapur Satuan Pelayanan Pemenuhan Gizi (SPPG) — Program Nasional Makan Bergizi Gratis (MBG)
* **Skala & Regulasi:** Berdasarkan **Keputusan Kepala Badan Gizi Nasional (BGN) No. 244 Tahun 2025**, setiap unit dapur SPPG melayani **2.500 – 3.000 porsi makanan bergizi setiap hari** dengan target ribuan titik dapur di seluruh Indonesia.
* **Masalah Kritis di Lapangan:**
  * Aktivitas memasak skala besar dimulai pukul **02.00 – 06.00 WIB dini hari** menggunakan banyak tungku *kwali range* dan *steamer* besar.
  * Pada jam rawan kantuk (*circadian low*), juru masak sangat rentan mengalami kelelahan atau *microsleep* sehingga lupa mematikan tungku pengukus/perebus, ditambah tingginya risiko kebocoran pada jalur distribusi *manifold* tabung LPG 50 kg.
* **Bagaimana SIGAS Menyelesaikannya:**
  * Setiap jalur tungku dilengkapi **Rotary Timer KY-040** (misal pengukusan nasi/lauk disetel 45 menit $\rightarrow$ gas otomatis mati tepat waktu).
  * Kepala Dapur SPPG dapat memantau status keamanan gas seluruh tungku secara *real-time* dari 1 layar aplikasi mobile/tablet dan mengekspor **Log Audit Keselamatan K3** sebagai syarat kepatuhan standar BGN.

### 2. UMKM & Industri Olahan Gula, Karamelisasi, Selai Buah, Dodol & Jenang
* **Cara Kerja Proses:** Pemasakan selai (nanas, stroberi), dodol, jenang, dan kristalisasi gula semut/gula aren membutuhkan pemanasan lama (**60 – 120 menit per kawah**) hingga kadar air menyusut dan gula mencapai titik karamelisasi yang tepat.
* **Masalah Kritis di Lapangan:**
  * Pada 10 menit terakhir ketika adonan sudah kental, **keterlambatan mematikan kompor 3–5 menit saja** membuat suhu gula melampaui $170^\circ\text{C}$ (*over-caramelization / scorching*), menyebabkan seluruh adonan dalam 1 kawah **gosong, pahit, dan gagal jual** (kerugian **Rp 500.000 – Rp 2.500.000 per *batch***).
  * Pekerja sering kali harus membagi fokus antara mengaduk, menimbang bahan, dan mengemas produk.
* **Bagaimana SIGAS Menyelesaikannya:**
  * Operator memutar kenop **Rotary Timer KY-040** sesuai standar SOP resep (misal `75:00` menit). Tepat di detik `00:00`, katup solenoid langsung memutus suplai gas secara mekanis dan membunyikan *beep* selesai, menjamin kualitas produk 100% konsisten antar-*batch* tanpa satu pun adonan yang hangus.

### 3. Industri Pasteurisasi Susu Segar, Yogurt, Sari Kedelai & Minuman Herbal
* **Cara Kerja Proses:** Metode pasteurisasi **LTLT (*Low Temperature Long Time*)** yang dipakai UMKM susu dan minuman sehat mewajibkan pemanasan dipertahankan pada suhu **$63^\circ\text{C} - 65^\circ\text{C}$ selama tepat 30 menit (1.800 detik)**.
* **Masalah Kritis di Lapangan:**
  * Jika api dimatikan terlalu cepat ($<30\text{ menit}$), bakteri patogen (*Salmonella, E. coli, Listeria*) belum mati sempurna dan minuman cepat basi.
  * Jika lupa mematikan api terlalu lama, protein susu mengalami denaturasi, rasa berubah gosong (*cooked flavor*), dan nutrisi rusak.
* **Bagaimana SIGAS Menyelesaikannya:**
  * Menjadi **pengendali waktu proses termal (*Process Timer Controller*)** otomatis yang mematikan *burner* pemanas tepat di detik ke-1.800, sekaligus memantau suhu ruang produksi dan mengamankan risiko kebocoran gas di ruang tertutup.

### 4. Sentra Pabrik Tahu-Tempe & Dapur Perebusan Kaldu / Bakso / Gudeg (4–8 Jam)
* **Cara Kerja Proses:** Perebusan bubur kedelai pada ketel tahu serta perebusan tulang sumsum kaldu bakso/ramen/gudeg membutuhkan waktu **4 hingga 8 jam** (*slow simmering*), sering kali ditinggal tanpa pengawasan ketat.
* **Masalah Kritis di Lapangan:**
  * **Kasus *Foam Boil-Over Flameout*:** Saat sari kedelai atau kaldu mendidih, busa tebal naik mendadak dan tumpah membasahi tungku (*burner*) hingga **api kompor padam, padahal keran gas masih terbuka lebar!** Gas LPG mengucur deras di dalam ruang pabrik dan sangat sering memicu ledakan pabrik tahu/katering.
  * **Kasus *Boil-Dry Overnight*:** Kuah kaldu yang direbus berjam-jam mengering karena ditinggal tidur.
* **Bagaimana SIGAS Menyelesaikannya:**
  * **Perlindungan Ganda (*Dual-Guard*):** (1) Jika api mati tersiram busa kedelai/kaldu, uap gas yang mengucur langsung turun ke lantai, terdeteksi oleh **Pod Sensor Satelit MQ-6**, dan solenoid menutup aliran gas dalam $<0,2\text{ detik}$; (2) **Rotary Timer** membatasi durasi maksimum perebusan (misal 4 jam otomatis mati) sehingga mustahil terjadi *boil-dry* semalaman.

### 5. Roastery Kopi Lokal & Oven Gas Deck Bakery / Roti / Kue
* **Cara Kerja Proses:** Pemanggangan roti pada *gas deck oven* (20–40 menit) dan penyangraian biji kopi (*coffee roasting*, 9–14 menit) membutuhkan penghentian sumber panas yang presisi.
* **Masalah Kritis di Lapangan:**
  * Banyak UMKM *bakery* menggunakan oven gas manual lokal yang hanya memiliki termometer jarum tanpa fitur *auto-cutoff gas timer*. Ketika pembuat roti sedang menguleni adonan berikutnya dan lupa melihat jam, satu loyang besar roti hangus.
  * Pada *roastery* kopi, keterlambatan mematikan *burner* gas 30 detik saja pada fase *second crack* dapat memicu kebakaran kulit ari kopi (*chaff fire*).
* **Bagaimana SIGAS Menyelesaikannya:**
  * Dipasang langsung pada jalur selang/pipa masuk *gas deck oven* atau mesin *roaster*, mengubah oven gas manual murah menjadi **Smart Auto-Cutoff Gas Oven** dengan biaya investasi kurang dari Rp 500.000!

### 6. Cloud Kitchen, Food Court Mall, Hotel-Restoran (HoReCa) & Laboratorium SMK/Kampus
* **Cara Kerja Proses:** Satu gedung menaungi 15–40 *tenant* dapur atau puluhan meja praktikum siswa/mahasiswa yang menggunakan jaringan gas LPG.
* **Masalah Kritis di Lapangan:**
  * Pengelola gedung dan pihak asuransi properti membutuhkan kepastian bahwa **tidak ada satu pun tenant/siswa yang lupa mematikan keran gas** setelah jam operasional atau jam praktikum selesai, serta membutuhkan bukti catatan (*audit log*) keselamatan K3.
* **Bagaimana SIGAS Menyelesaikannya:**
  * Seluruh unit SIGAS di setiap *tenant* terkoneksi ke **Dashboard Multi-Unit Aplikasi Flutter** milik manajemen gedung.
  * Fitur **RTC DS3231 Auto-Lockout** memastikan seluruh katup gas di satu gedung otomatis terkunci serentak pada jam tutup gedung (misal pukul 22.00 WIB), bahkan jika WiFi gedung sedang mati.

---

## 3. Arsitektur Skalabilitas Teknis: Bagaimana 1 Desain SIGAS Melayani Skala Kecil hingga Industri Besar?

Juri teknis atau investor sering bertanya: *"Apakah alat ini harus didesain ulang dari nol jika ingin dipasang di pipa gas industri besar?"*  
**Jawabannya: TIDAK PERLU!** Arsitektur SIGAS dirancang dengan prinsip **Modular Actuator Decoupling**:

### A. Pemisahan Modul Otak Kontrol dan Ukuran Katup Pipa
Di dalam boks SIGAS, pemicu katup menggunakan **Modul Relay Optocoupler Terisolasi (kapasitas kontak hingga $10\text{A} / 250\text{V AC}$ atau $30\text{V DC}$)**. Artinya, papan sirkuit (PCB), mikrokontroler ESP32, algoritma sensor MQ-6, layar OLED, dan Rotary Timer KY-040 **100% SAMA** untuk semua skala! Yang disesuaikan hanyalah **ukuran diameter katup solenoid kuningan/baja di jalur pipa**:

| Parameter | Paket SIGAS Lite / UMKM Mikro | Paket SIGAS Pro / Industri Menengah | Paket SIGAS Enterprise / Pabrik Besar |
|:---|:---|:---|:---|
| **Target Pengguna** | Warung makan, PKL, kios ruko, rumah tangga | Dapur MBG, Bakery, Selai/Dodol, Pabrik Tahu, Katering | Hotel/Restoran besar, Food Court Mall, Sentral Gas 50 kg |
| **Tipe Katup Solenoid** | **2W-025-08 ($1/4''$ BSP, 12V DC NC)** | **2W-160-15 ($1/2''$ BSP) / 2W-200-20 ($3/4''$ BSP)** | **Flanged DN25–DN50 ($1''-2''$) Explosion-Proof Ex-d** |
| **Kapasitas Aliran** | 1 – 2 Tungku Kompor Standar | 3 – 6 Tungku *Kwali Range* / *Deck Oven* | Jalur Pipa *Main Header Manifold* Tabung 50 kg Paralel |
| **Konektor Jalur Gas** | Nepel Selang Karet SNI $3/8''$ (*Plug & Play*) | Ulir Pipa Besi Galvanis / Selang *High-Pressure* | Sambungan *Flange* Pipa Baja Sch 40 |
| **Sensor Satelit** | 1x Pod Sensor Lantai MQ-6 | 1–2x Pod Sensor Lantai + Rotary Batch Timer | *Multi-Point Sensor Array* + *Master Shutoff Panel* |

---

## 4. Pembaruan 9 Blok Business Model Canvas (BMC) — Versi Ekspansi Multi-Segmen

Berikut adalah pembaruan strategis pada blok-blok kunci BMC SIGAS setelah integrasi fitur **Smart Cooking Timer KY-040** dan **Skalabilitas B2B Industri**:

### 1. Customer Segments (Diperluas Menjadi 3 Tier)
* **Tier 1 — Grassroots Culinary MSMEs (B2C):** 4,5+ juta warung makan, PKL, kios pujasera, dan rumah tangga (kebutuhan: cegah kebakaran bocor malam hari & lupa matikan kompor saat merebus).
* **Tier 2 — Process-Driven Food Producers & Public Kitchens (B2B Menengah):**
  * Ribuan **Dapur SPPG Makan Bergizi Gratis (MBG)** di seluruh Indonesia.
  * Sentra UMKM pengolahan pangan berbasis waktu rebus/panggang: **produsen selai, dodol, gula aren/semut, pasteurisasi susu, tahu-tempe, bakso/kaldu, roastery kopi, dan bakery**.
* **Tier 3 — Commercial Estates & Industrial Facilities (B2B Korporasi):** Pengelola *food court* mall, *cloud kitchen*, jaringan hotel/restoran (HoReCa), serta laboratorium sekolah/kampus.

### 2. Value Propositions (Nilai Jual Ganda: *Safety + Productivity*)
* **Tidak Hanya Mencegah Bencana, Tetapi Menghasilkan Uang Setiap Hari:**
  * *Sebagai Alat Produktivitas (ROI Harian):* **Rotary Batch Timer KY-040** mencegah kegagalan produk akibat gosong (*zero scorched batch*) dan menghemat pemborosan gas LPG akibat kompor yang lupa dimatikan (penghematan gas **10% – 15% per bulan**).
  * *Sebagai Alat Keselamatan Nyawa (ROI Proteksi Aset):* Memutus aliran gas dalam $<0,2\text{ detik}$ saat bocor atau *flameout*, memadamkan api kompor $1.400^\circ\text{C}$ untuk memutus Segitiga Api bahkan jika kebocoran berasal dari bawah regulator, serta mengunci gas otomatis setiap malam via RTC DS3231.

### 3. Revenue Streams & Tiered Pricing Model (Arus Pendapatan Bertingkat)

| Produk / Layanan | Target Segmen | Harga Jual | HPP / COGS | Margin Kotor |
|:---|:---|:---:|:---:|:---:|
| **1. SIGAS V3.0 Standard Pack**<br>*(Boks + Rotary Timer KY-040 + Solenoid 1/4'' + Pod MQ-6 Kompak 40×55mm + DHT22 + 5× Suction Cup)* | Tier 1 (Warung & UMKM Mikro) | **Rp 499.000** | Rp 298.500 *(Grosir $\ge 50$; Ritel: Rp 368.000)* | **Rp 200.500 (40,2%)** |
| **2. SIGAS V3.0 Pro Industrial Pack**<br>*(Boks + Rotary Timer + Heavy-Duty Solenoid 1/2'' + 2 Pod MQ-6 Kompak)* | Tier 2 (Dapur MBG, Bakery, Pabrik Tahu, Olahan Gula/Susu) | **Rp 799.000** | Rp 423.500 *(Grosir $\ge 50$)* | **Rp 375.500 (47,0%)** |
| **3. Paket Klaster B2B (10 Unit + Dashboard Pengelola)** | Tier 2 & Tier 3 (Sentra Kuliner, SPPG MBG, Cloud Kitchen) | **Rp 4.500.000 / 10 unit** | Rp 2.985.000 *(Grosir 10 unit)* | **Rp 1.515.000 (33,7%)** |
| **4. Recurring Revenue: Kalibrasi & Pod Sensor Pengganti** | Seluruh Tier (Setiap 18–24 bulan) | **Rp 45.000 / pod** | Rp 20.000 | **Rp 25.000 (55,6%)** |
| **5. Jasa Instalasi & Integrasi Pipa Manifold** | Tier 2 & Tier 3 | **Rp 50.000 – Rp 150.000 / titik** | Rp 20.000 | **60%+ Jasa** |

### 4. Key Partnerships Baru yang Terbuka
* **Badan Gizi Nasional (BGN) & Mitra Yayasan SPPG MBG:** Penyediaan standar keamanan gas otomatis dan timer masak untuk ribuan dapur Makan Bergizi Gratis.
* **Dinas Perindustrian, Koperasi & UKM (Sentra IKM Pangan):** Program modernisasi peralatan produksi untuk sentra IKM gula merah, tahu-tempe, dodol, dan roti daerah.
* **Perusahaan Asuransi Kerugian & Damkar:** Diskon premi asuransi kebakaran bagi ruko/pujasera yang memasang sistem *auto-cutoff* terverifikasi SIGAS.
