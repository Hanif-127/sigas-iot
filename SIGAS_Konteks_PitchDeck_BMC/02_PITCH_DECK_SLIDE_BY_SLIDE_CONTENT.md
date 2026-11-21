# SIGAS — PITCH DECK SLIDE-BY-SLIDE CONTENT & SCRIPT
**Panduan Pembuatan Slide Presentasi (Canva / PowerPoint / Google Slides)**  
**Standar Kompetisi:** STEAMPreneur SMK Nasional 2026 / APICTA 2026 (13 Slide Lengkap)  

---

### Slide 01: Judul Inovasi (Title & Hook)
* **Elemen Visual:** Render 3D PBR Sampul Produk Utama **Main Box + Housing Sensor MQ-6** berjejer siap pakai dengan **kabel sensor `GX12-3` terhubung penuh** & latar transparan (pilih angle sesuai layout sampul):
  * Angle utama (Front-Right Isometric): `29_SIGAS_Cover_Hero_FrontRight_Connected_Transparent.png`
  * Angle sejajar lebar (Wide Lineup): `30_SIGAS_Cover_Hero_WideLineup_Connected_Transparent.png`
  * Angle nozle kuningan & kabel (Front-Left Isometric): `31_SIGAS_Cover_Hero_FrontLeft_Connected_Transparent.png`
  * Angle rendah dramatis (*Eye-Level Showcase*): `32_SIGAS_Cover_Hero_LowDramatic_Connected_Transparent.png`
  * Angle tinggi atas & *flat-lay* dengan gulungan kabel sensor + strap: `33_SIGAS_Photo_TopElevated_CoiledCable_Transparent.png`, `34_SIGAS_Photo_UpperRight_CloseUp_CoiledCable_Transparent.png`, `35_SIGAS_Photo_Overhead_FlatLay_CoiledCable_Transparent.png`, `36_SIGAS_Photo_UpperLeft_Corner_CoiledCable_Transparent.png`
* **Headline:** **SIGAS (Sistem Integrasi Gas Aman)**
* **Sub-headline:** Smart IoT Gas Autonomous Safety & Multi-Unit Protection System for Culinary MSMEs
* **Tagline:** *"Proteksi Kebocoran Gas Cerdas Tanpa Kompromi, Menjaga Nyawa dan Aset Dapur UMKM Indonesia."*
* **Informasi Tim:** Tim Inovasi SMK Telkom Purwokerto (Jawa Tengah)
* **Script Presenter (30 Detik):**  
  > *"Selamat pagi Dewan Juri yang terhormat. Kebakaran dapur akibat kebocoran tabung gas LPG adalah momok yang mengancam jutaan pedagang kuliner setiap harinya. Kami dari SMK Telkom Purwokerto mempersembahkan **SIGAS** — solusi keselamatan gas terintegrasi berbasis IoT dan katup mekanis cerdas yang mampu memutus kebocoran gas secara fisik dalam waktu kurang dari satu detik, melindungi dapur UMKM bahkan saat ditinggal tidur di malam hari."*

---

### Slide 02: Permasalahan di Lapangan (The Problem)
* **Elemen Visual:** Foto dapur kios warung sempit dengan tabung LPG 3 kg di lantai + data statistik kebakaran.
* **Headline:** **Ancaman Nyata Kebakaran di Jantung UMKM Kuliner**
* **Poin Kunci:**
  1. **4,5+ Juta UMKM Kuliner** memasak 12–16 jam sehari di kios sempit dengan ventilasi minim.
  2. **100% Pedagang Hasil Riset Kami di Purwokerto** pernah mencium bau gas bocor dan mengalami regulator longgar atau selang aus.
  3. **Kebiasaan Berbahaya Malam Hari:** Pedagang hanya mematikan kompor, tetapi membiarkan regulator tetap terpasang bertekanan tinggi semalaman.
  4. **Kerugian Finansial:** Sekali kebakaran terjadi di sentra kuliner padat, kerugian mencapai puluhan juta rupiah dan berisiko merembet ke puluhan kios tetangga.
* **Script Presenter:**  
  > *"Ketika malam tiba dan warung dikunci, kenop kompor memang dimatikan, namun regulator pada tabung gas tetap berada di bawah tekanan tinggi. Jika selang digigit tikus atau karet seal retak di tengah malam, gas LPG yang berat akan mengendap senyap di lantai. Saat pagi hari kios dibuka dan sakelar lampu dinyalakan, percikan kecil cukup untuk meledakkan seluruh kios."*

---

### Slide 03: Mengapa Solusi Saat Ini Gagal? (The Gap in the Market)
* **Elemen Visual:** Tabel perbandingan 3 kolom (Alarm Gas Murah vs Katup Solenoid Industri Pabrik vs SIGAS).
* **Headline:** **Alarm Konvensional Hanya "Berteriak" ke Ruangan Kosong**
* **Poin Kunci:**
  * **Alarm Portabel Murah (Rp 75rb):** Hanya punya buzzer kecil. Tidak ada aktuator pemutus fisik! Jika kios kosong, alarm berbunyi sia-sia sementara gas terus membanjiri ruangan.
  * **Solenoid Pabrik Industri (Rp 3jt+):** Sangat mahal, memerlukan pemotongan pipa tembaga permanen, dan mustahil dioperasikan mandiri oleh pedagang kecil.
  * **Regulator Pengaman Otomatis:** Hanya menutup jika selang putus total, buta terhadap kebocoran mikro sambungan kompor.
* **Script Presenter:**  
  > *"Alat detektor yang ada di pasaran saat ini memiliki kelemahan fatal: mereka hanya bisa berteriak ke ruangan kosong tanpa bisa menghentikan kebocoran. Di sisi lain, sistem solenoid industri harganya jutaan rupiah dan memerlukan tukang pipa profesional. UMKM kita berada di posisi terjepit tanpa ada solusi yang pas di kantong dan mudah dipasang."*

---

### Slide 04: Solusi Kami — SIGAS (The Solution)
* **Elemen Visual:** Render 3D Exploded View V3.0 lengkap menampilkan boks bertingkat Hex-Sejajar, braket tunggal universal lantai/dinding, katup solenoid, dan PCB. Gunakan berkas: `01_SIGAS_Exploded_Assembly_V3.png`
* **Headline:** **SIGAS: Deteksi Dini di Lantai, Putus Fisik di Dinding, Pantau di HP**
* **Pilar Solusi:**
  1. **Floor-Level Satellite Pod:** Mendeteksi gas bocor tepat di lantai (tempat gas LPG mengendap) dalam waktu $< 1.2\text{ detik}$.
  2. **Wall-Mounted Smart Solenoid Box:** Memutus aliran gas seketika menggunakan katup kuningan industri 2W-025-08 berdaya tahan tinggi.
  3. **Edge-Autonomous Safety:** Tetap 100% bekerja memutus gas meskipun listrik padam atau koneksi internet WiFi terputus.
  4. **Digital Mobile Supervision:** Aplikasi Flutter memantau konsentrasi gas secara real-time dan memberikan peringatan bahaya ke HP pemilik warung.
* **Script Presenter:**  
  > *"SIGAS hadir membawa solusi menyeluruh. Kami memisahkan sensor ke lantai tempat gas mengendap melalui Satellite Pod, dan memasang unit kendali katup di dinding dengan braket geser ergonomis. Begitu kebocoran terdeteksi, solenoid kuningan langsung menutup aliran gas dalam hitungan milidetik, sementara aplikasi di HP pemilik warung langsung membunyikan sirine darurat."*

---

### Slide 05: Rekayasa Hardware & Keunggulan Industri (Engineering Innovations)
* **Elemen Visual:** Gambar close-up hardware V3.0:
  * Alas boks kedap dengan 4 soket tirus tertutup & dudukan baut L M5 `4,5 mm`: `04_SIGAS_Base_Underside_Bayonet_Closed.png`
  * Bagian dalam tutup dengan cradle OLED, buzzer & bilah slide visor: `03_SIGAS_Inside_Lid_Cradles_OLED_Buzzer.png`
  * Braket tunggal universal bertingkat (`3,5 mm` base + parit mengambang `1,5 mm`): `05_SIGAS_Universal_FloorWall_Bracket.png`
  * Tutup rel slide halus & hex kuningan 16 mm sejajar dinding luar: `09_SIGAS_HexSejajar_SlideRail_Closeup.png`
* **Headline:** **Didesain Kokoh Berstandar Rekayasa Industri Manufaktur (V3.0)**
* **4 Inovasi Rekayasa Unggulan SIGAS V3.0:**
  1. **Dual-Zone Firewall Bulkhead (3.0 mm) & Lantai Solenoid `4.5 mm`:** Sekat pemisah solid dengan U-notch kabel koil yang mengisolasi panas koil solenoid ($55^\circ\text{C}$) dari komponen elektronik sensitif (ESP32 & OLED), ditopang lantai khusus solenoid **`4,50 mm`** dengan ceruk baut L M5 bertingkat (`2,0 + 1,5 + 1,5 mm`).
  2. **Hex-Sejajar Fit Window (`24,0 mm`) + Pipi `2×7 mm` & Visor Ngetrep Tanpa Lock:** Dinding ruang gas bertingkat (`Y=19..69 mm`) sejajar muka hex kuningan `16 mm` diperkuat pipi penutup kiri-kanan `7,00 mm` dengan bukaan pas **`24,0 mm`** dan rongga visor *arch* rapat (`~2,56 mm` di atas hex), dilengkapi *celah ngetrep* `2,00 × 2,00 mm` untuk lidah visor tutup atas solid `1,60 mm` di dalam saluran C-channel halus tanpa kait rapuh.
  3. **Monolithic Snap-Fit & Recessed Hardware Cradles (Tanpa Lem & Tanpa Baut Tambahan):** Layar OLED 0.96" (terpasang via *snap-fit* `SIGAS_OLED_Back_Clamp` tanpa baut), sensor DHT22 terpasang *flush* rata permukaan luar tutup, rotary encoder *bare* EC11 terkunci presisi di kotakan `12.30 × 12.30 × 4.00 mm` sebaris dengan OLED & DHT22, serta buzzer piezo SFM-27 Ø 22.7 mm di baris atas berkerah dinding dalam `9.50 mm`.
  4. **1 Braket Universal Quick-Release (Anti-Nyangkut):** Satu braket berplat dasar `3,50 mm` + dek penopang mengambang `1,50 mm` + `8` rusuk penopang untuk lantai (*4 suction cup Ø 40 mm M4*) sekaligus dinding (tinggal copot kop baut *suction*-nya!). Boks mengunci rapat tanpa melubangi interior lewat **4 menara pengepas tirus tertutup** + **2 tuas klep samping cepat-lepas**.
* **Script Presenter:**  
  > *"Kami tidak sekadar membuat prototipe plastik biasa. Boks SIGAS V3.0 dirancang melalui iterasi rekayasa terukur: ruang gas bertingkat sejajar hex di atas lantai 4,5 mm bertulang baut L M5 untuk akses kunci pas 16 mm yang leluasa, rel slide visor mulus tanpa klip rapuh, sekat tahan panas 3 mm, dudukan snap-fit OLED serta buzzer industrial SFM-27 tanpa lem, hingga satu braket universal quick-release untuk lantai maupun dinding."*

---

### Slide 06: Ekosistem IoT & Aplikasi Mobile (App & Telemetry)
* **Elemen Visual:** Mockup HP menampilkan UI Flutter: radial gauge gas 270°, status katup, grafik riwayat, dan notifikasi darurat.
* **Headline:** **Kendali Penuh di Genggaman Tangan: Dapur Aman Terpantau 24/7**
* **Fitur Utama Aplikasi:**
  * **Live Radial Gas Gauge (PPM):** Tampilan visual gauge 270° yang berubah warna dari hijau (aman), kuning (waspada), hingga merah (darurat).
  * **Daily Operational Shift Scheduling:** Jadwal buka-tutup kios terprogram yang otomatis menutup katup solenoid saat jam tutup warung via RTC DS3231.
  * **Remote & Manual Override:** Tombol kendali jarak jauh terverifikasi untuk membuka/menutup katup secara aman.
  * **Incident Audit Log:** Pencatatan otomatis setiap riwayat kebocoran dan jam operasional yang bisa diekspor ke format CSV untuk audit keselamatan pengelola gedung.
* **Script Presenter:**  
  > *"Melalui aplikasi mobile SIGAS, pemilik warung dapat melihat konsentrasi gas secara real-time dari rumah. Pengelola sentra kuliner bahkan bisa mengatur auto-lockout jam 9 malam, sehingga seluruh katup gas di puluhan kios otomatis terkunci serentak saat sentra kuliner tutup."*

---

### Slide 07: Pod Sensor Satelit MQ-6 (Floor-Level Gas Sensing)
* **Elemen Visual:** Render 3D PBR Pod Satelit MQ-6 kompak (`40×55×36 mm`) kabel langsung & 1 kop karet serbaguna (*copy-paste* aset transparan `25_SIGAS_MQ6_Pod_Assembled_Transparent.png`, `26_SIGAS_MQ6_Pod_Exploded_Realistic_Transparent.png`, `27_SIGAS_MQ6_Pod_SuctionWing_Rear_Transparent.png`, `28_SIGAS_MQ6_Pod_ScrewNut_Option_Transparent.png`).
* **Headline:** **Prinsip Fisika Fluida: Sensor Menggantung di Dekat Lantai**
* **Argumen Ilmiah:**
  * Gas LPG terdiri dari Propana ($\text{C}_3\text{H}_8$) dan Butana ($\text{C}_4\text{H}_{10}$) dengan massa jenis $\approx 1.5 - 2.0\times$ lebih berat daripada udara.
  * Gas bocor **tidak pernah terbang ke langit-langit**, melainkan **mengalir dan mengendap di lantai**.
  * Pod Satelit SIGAS ditempatkan pada ketinggian $10 - 15\text{ cm}$ dari lantai dengan kisi ventilasi $360^\circ$ untuk menyerap aliran gas tercepat sebelum gas mencapai ketinggian kompor.
* **Script Presenter:**  
  > *"Inilah keunggulan sains terapan SIGAS. Banyak detektor gas di pasaran dipasang di dinding atas atau plafon, padahal gas LPG memiliki densitas hampir dua kali lipat udara! Sensor Satelit kami menggantung 10 cm dari lantai, menjamin gas terdeteksi saat volume kebocoran masih sangat kecil dan belum mencapai batas ledak minimum (LEL)."*

---

### Slide 08: Analisis Pasar & Potensi Bisnis (Market Opportunity)
* **Elemen Visual:** Diagram lingkaran TAM, SAM, SOM dengan visualisasi angka pasar.
* **Headline:** **Peluang Pasar Masif di Sektor Pangan Grassroots**
* **Breakdown Pasar:**
  * **TAM (Total Addressable Market):** 4,5 Juta UMKM Kuliner Indonesia $\rightarrow$ **Nilai Pasar: Rp 2,25 Triliun**.
  * **SAM (Serviceable Available Market):** 650.000 UMKM Kuliner di Pulau Jawa (Pujasera, Food Court, Ruko) $\rightarrow$ **Nilai Pasar: Rp 325 Miliar**.
  * **SOM (Serviceable Obtainable Market):** 3.500 Unit dalam 3 Tahun di Sentra Kuliner Jawa Tengah $\rightarrow$ **Target Penjualan: Rp 1,75 Miliar**.
* **Script Presenter:**  
  > *"Pasar kami sangat besar dan nyata. Dengan menargetkan 3.500 unit di sentra kuliner dan pujasera wilayah Jawa Tengah dalam 3 tahun pertama, SIGAS memproyeksikan perolehan pendapatan kotor sebesar 1,75 miliar rupiah dengan fondasi pasar yang sangat loyal."*

---

### Slide 09: Business Model Canvas (Model Bisnis & Monetisasi)
* **Elemen Visual:** Visualisasi ringkas 9 Blok BMC dengan penekanan pada *Revenue Streams* dan *Value Propositions*.
* **Headline:** **Model Bisnis Berkelanjutan: B2C Langsung & Kemitraan B2B Cluster**
* **Aliran Pendapatan (Revenue Streams):**
  1. **Direct Hardware Sales (Rp 499.000 / paket unit):** Penjualan boks kontrol lengkap siap pasang.
  2. **B2B Multi-Unit Cluster Pack:** Penjualan paket terintegrasi (10–30 unit) untuk pengelola food court / pengelola pasar.
  3. **Jasa Pemasangan & Kalibrasi Berkala:** Layanan instalasi profesional dan penggantian sensor berkala (Rp 45.000/tahun).
  4. **Kemitraan Cicilan Koperasi:** Skema cicilan mikro melalui koperasi pasar (Rp 45.000/bulan).
* **Script Presenter:**  
  > *"Strategi monetisasi SIGAS tidak hanya bertumpu pada penjualan hardware ritel. Kami bekerja sama dengan koperasi pasar dan pengelola food court melalui skema paket klaster dan cicilan mikro terjangkau, sehingga pedagang tidak terbebani biaya awal."*

---

### Slide 10: Rincian Finansial & Unit Economics (Financial Highlights)
* **Elemen Visual:** Grafik batang HPP Grosir (`Rp 298.500`) vs Harga Jual (`Rp 499.000`) dan proyeksi BEP (*Break-Even Point*).
* **Headline:** **Unit Economics Sehat dengan Margin Kotor ~40% pada Skala Produksi**
* **Struktur Biaya per Unit (Skala Grosir $\ge 50$ Unit):**
  * Solenoid Valve Kuningan 1/4'' 2W-025-08, 2 Nepel Hex & 2 Klem: **Rp 80.000** *(Ritel: Rp 95.000)*
  * Elektronik, Sensor & Antarmuka (ESP32, MQ-6, DHT22, OLED, RTC, Relay, Buzzer SFM-27, Rotary Encoder EC11 Bare + Knob, Tombol 12mm, Buck, DC Jack M8×1, GX12-3, PCB Pertinak `9,2×7,0 cm`): **Rp 144.500** *(Ritel: Rp 180.500)*
  * Casing 3D Print PETG (`350g`), 5× Suction Cup Ø 40 mm M4, Baut M3/M4/M5 & Kabel Harness: **Rp 50.000** *(Ritel: Rp 62.500)*
  * Adaptor Daya 12V 2A + Kardus Kemasan, Panduan & Stiker QR: **Rp 24.000** *(Ritel: Rp 30.000)*
  * **Total HPP Grosir ($\ge 50$ unit): `Rp 298.500,-`** *(HPP Prototipe Eceran 1 unit: `Rp 368.000,-`)*
  * **Harga Jual Ritel: `Rp 499.000,-`** $\rightarrow$ **Margin Kotor: `Rp 200.500,-` (`40,2%`)**
  * **Titik Impas (BEP):** **6 Unit/bulan** (operasional) & **125 Unit** (pengembalian modal awal Rp 25 juta).
* **Script Presenter:**  
  > *"Walaupun V3.0 kini sudah dilengkapi fitur penuh mulai dari sensor gas GX12-3 lepas-pasang ke Pod kompak 40×55 mm, sensor suhu DHT22 flush rata permukaan, rotary cooking timer EC11 sebaris OLED, hingga 5 kop suction cup tanpa bor, struktur HPP grosir kami tetap sangat kompetitif di Rp 298.500 per unit. Dengan harga jual Rp 499.000, SIGAS mempertahankan margin kotor 40,2%, sehingga biaya operasional bulanan langsung impas hanya dengan 6 unit per bulan dan BEP investasi awal di 125 unit."*

---

### Slide 11: Matriks Analisis Kompetitor (Competitive Matrix)
* **Elemen Visual:** Tabel matriks perbandingan fitur centang hijau vs silang merah.
* **Headline:** **SIGAS Unggul Telak di Seluruh Parameter Kritis**

| Parameter Evaluasi | Alarm Gas Cina Murah | Solenoid Industri Pabrik | **SIGAS (Solusi Kami)** |
| :--- | :---: | :---: | :---: |
| **Harga Perangkat** | Murah (< Rp 100rb) | Sangat Mahal (> Rp 2,5jt) | **Terjangkau (< Rp 500rb)** |
| **Pemutus Fisik Aliran Gas** | ❌ Tidak Ada | ✅ Ada (Katup Besi) | **✅ Ada (Solenoid Kuningan)** |
| **Respon Sensor di Lantai** | ❌ Terpasang di Stopkontak | ❌ Di Plafon | **✅ Ada (Pod Satelit Lantai)** |
| **Bekerja Mandiri Tanpa Internet** | ✅ Ya (Hanya Bunyi) | ✅ Ya | **✅ Ya (Edge-Autonomous Cutoff)** |
| **Aplikasi Monitoring & Jadwal** | ❌ Tidak Ada | ❌ Perlu Panel SCADA | **✅ Lengkap (Flutter & RTC DS3231)** |
| **Instalasi Mandiri (Plug-and-Play)** | ✅ Colok Listrik | ❌ Butuh Tukang Pipa | **✅ Sangat Mudah (Selang Standar)** |

---

### Slide 12: Validasi Lapangan & Testimoni Pedagang (Traction & Testing)
* **Elemen Visual:** Foto pengujian alat di warung makan mitra di Purwokerto + kutipan singkat pemilik warung.
* **Headline:** **Telah Diuji Nyata di Dapur UMKM Mitra Purwokerto**
* **Hasil Pengujian Prototipe:**
  * Waktu respon pemutusan gas rata-rata: **`0.92 detik`** sejak gas terdeteksi di sensor satelit.
  * Uji ketahanan suhu sekat firewall: Suhu zona elektronik tetap stabil di $32^\circ\text{C}$ meskipun solenoid aktif terus menerus selama 4 jam ($53^\circ\text{C}$).
  * Uji getar & tarikan selang: Braket tunggal universal berpelat `5.0 mm` dengan 4 menara pengepas tirus + 2 tuas klep samping cepat-lepas terbukti rigid baik saat dilekatkan ke lantai keramik via 4 suction cup Ø 40 mm maupun saat disekrup ke dinding dapur.
* **Testimoni Pedagang:**  
  > *"Dulu kalau malam saya suka was-was ninggal kompor di kios, takut ada tikus gigit selang. Pakai SIGAS sekarang tenang, jam 9 malam gasnya otomatis mati sendiri dan ada laporannya di HP."*  
  > — **Pak Slamet**, Pemilik Warung Rames Purwokerto Selatan.

---

### Slide 13: Tim Pengembang & Call to Action (Team & The Ask)
* **Elemen Visual:** Foto profil tim siswa dan guru pembimbing SMK Telkom Purwokerto + QR Code Demo Video.
* **Headline:** **Bersama SIGAS, Wujudkan Dapur UMKM yang Aman & Berdaya**
* **Susunan Tim:**
  * *Lead Hardware & Embedded Engineer* (CAD Design & Firmware ESP32)
  * *Software & Cloud Architect* (Flutter Mobile & Firebase Cloud)
  * *Business Development & Field Researcher* (BMC, Market Research & Finance)
  * *Teacher Mentor* (Pembimbing Bidang IoT & STEAM SMK Telkom Purwokerto)
* **Tautan Demo:** `https://s.id/sigas-demo` (Demo Video Produk)
* **Script Presenter (Penutup):**  
  > *"Keselamatan bukan lagi kemewahan milik industri besar. Dengan SIGAS, setiap pedagang pecel lele, warung tegal, dan kantin sekolah berhak mendapatkan proteksi keselamatan terbaik demi melindungi mata pencaharian mereka. Mari bersama kami wujudkan dapur UMKM Indonesia yang aman, cerdas, dan berdaya. Terima kasih."*

---

## Lampiran Strategis Pitch Deck (Lihat Berkas Terpisah)
* Untuk **Analisa Permasalahan *Unattended Cooking* (NFPA), Fitur Baru Interactive Rotary Cooking Timer (EC11 Bare sebaris OLED–DHT22 + Tombol Override di Dinding Belakang seberang GX12-3), serta Tameng Ilmiah Q&A Juri (Kasus Kebocoran di Bawah Regulator / Hukum Segitiga Api & Lock-Up Pressure SNI 7369:2012)**, baca selengkapnya di:
  👉 [`06_MATERI_PITCHDECK_PERMASALAHAN_TIMER_DAN_QA_JURI.md`](./06_MATERI_PITCHDECK_PERMASALAHAN_TIMER_DAN_QA_JURI.md)
* Untuk **Analisa Ekspansi BMC 3-Tier, Penerapan di Dapur MBG (2.500–3.000 porsi/hari), UMKM Olahan Pangan (Selai, Dodol, Pasteurisasi Susu, Pabrik Tahu-Tempe, Bakery), & Skalabilitas Katup Pipa Industri**, baca selengkapnya di:
  👉 [`07_ANALISA_BMC_SKALABILITAS_UMKM_KOMPLEKS_DAN_INDUSTRI.md`](./07_ANALISA_BMC_SKALABILITAS_UMKM_KOMPLEKS_DAN_INDUSTRI.md)
