# BAB I
# PENDAHULUAN

## 1.1 Latar Belakang

*Liquefied Petroleum Gas* (LPG) telah menjadi tulang punggung energi memasak bagi rumah tangga maupun usaha mikro, kecil, dan menengah (UMKM) kuliner di Indonesia sejak program konversi minyak tanah ke LPG digulirkan pada tahun 2007 (Yulia & Elfizon, 2022). Berdasarkan data Survei Sosial Ekonomi Nasional (Susenas) Badan Pusat Statistik (BPS), proporsi rumah tangga Indonesia yang menggunakan bahan bakar gas/LPG terus meningkat dari 86,91% pada tahun 2023 menjadi 88,59% pada tahun 2024, sementara porsi pengguna tabung LPG non-subsidi (5,5 kg ke atas) hanya mencapai 7,99%, sehingga mayoritas masyarakat dan pelaku usaha kuliner berskala mikro bergantung erat pada tabung LPG 3 kg bersubsidi (BPS, 2024).

Tingginya ketergantungan terhadap LPG di sektor kuliner tidak diimbangi dengan sistem proteksi keselamatan yang memadai, khususnya pada dapur UMKM tradisional seperti warung makan, gerobak gorengan, kios pujasera, dan kantin yang beroperasi 10 hingga 16 jam per hari di ruang sempit dengan ventilasi terbatas. Secara empiris, kebocoran gas LPG tetap menjadi salah satu pemicu utama kebakaran kelas B di kawasan permukiman dan pertokoan padat; di DKI Jakarta saja tercatat 205 kejadian kebakaran yang bersumber dari kebocoran gas pada tahun 2023 (Kusuma & Juliasari, 2024; Wibowo et al., 2025). Lebih luas lagi, laporan *National Fire Protection Association* (NFPA) menunjukkan bahwa aktivitas memasak merupakan penyebab nomor satu kebakaran struktur bangunan tempat tinggal (44%–48% total insiden), dengan faktor *unattended cooking*—yaitu memasak yang ditinggal atau lupa mematikan kompor—menyumbang sekitar 33%–37% insiden kebakaran dapur serta hampir separuh (~50%) korban jiwa kebakaran memasak (NFPA, 2024; Salem et al., 2026).

Hasil observasi dan wawancara lapangan yang dilakukan Tim SIGAS terhadap pelaku UMKM kuliner di Kelurahan Purwokerto Kidul dan Purwokerto Kulon, Kecamatan Purwokerto Selatan, Kabupaten Banyumas mengonfirmasi tiga kerentanan nyata yang saling berkaitan di dapur komersial skala kecil:

1. **Kebocoran Instalasi Bertekanan pada Malam Hari (*Pressurized Night Leak*):** Seluruh pedagang yang diwawancarai pernah mengalami kebocoran gas akibat karet *seal* tabung yang getas, klem selang longgar, keran kompor aus, maupun selang karet yang digigit tikus. Saat warung tutup malam hari, pedagang umumnya hanya memutar kenop kompor ke posisi mati tanpa melepas regulator, sehingga jalur selang tetap bertekanan 28–30 mbar sesuai tekanan kerja regulator ber-SNI 7369:2012 (BSN, 2012). Karena massa jenis uap LPG (propana $\text{C}_3\text{H}_8$ dan butana $\text{C}_4\text{H}_{10}$) sekitar 1,5–2,0 kali lebih berat daripada udara, gas yang merembes mengendap di permukaan lantai kios tertutup sepanjang malam dan dapat meledak seketika ketika tersulut percikan listrik sakelar lampu atau kompresor kulkas yang energinya (1,0–5,0 mJ) jauh melampaui *Minimum Ignition Energy* (MIE) LPG sebesar 0,25 mJ.
2. **Lupa Mematikan Kompor (*Unattended Cooking / Boil-Dry*):** Beban layanan pelanggan yang padat membuat juru masak kerap lupa mematikan kompor saat merebus kaldu, mengukus, atau memanaskan minyak. Ketika air rebusan mengering (*boil-dry*), suhu dasar panci melonjak drastis dalam 3–5 menit menuju 380°C–450°C, melampaui titik nyala otomatis (*auto-ignition point*) minyak goreng ($\approx 360^\circ\text{C}$) dan memicu kebakaran dapur yang rata-rata menimbulkan kerugian aset UMKM sebesar Rp15.000.000 hingga Rp35.000.000 per kejadian.
3. **Api Padam Tersiram Kuah (*Boil-Over Flameout*):** Luapan kuah santan, kaldu, atau tiupan angin kerap memadamkan api kecil sementara keran kompor masih terbuka penuh, menyebabkan semburan gas mentah tanpa pembakaran di ruang dapur.

Di sisi lain, solusi keselamatan yang tersedia di pasar saat ini menyisakan celah (*market gap*) yang lebar bagi pelaku UMKM. Alarm gas portabel berharga murah (Rp50.000–Rp100.000) hanya menghasilkan bunyi peringatan tanpa aktuator pemutus aliran gas fisik, sehingga tidak efektif ketika kios dalam keadaan kosong (Kholil et al., 2022; Maesyaroh & Marcos, 2025). Regulator pengaman bola baja hanya bekerja pada kebocoran ekstrem (selang terputus total) dan gagal mendeteksi rembesan mikro. Berbagai riset terdahulu berbasis mikrokontroler juga masih memiliki keterbatasan praktis, baik karena hanya mengandalkan notifikasi *instant messaging* tanpa katup pemutus fisik (Afiyat et al., 2026; Maesyaroh & Marcos, 2025), maupun karena memakai motor servo pada tuas regulator (Valencia et al., 2022) yang rentan aus dan tidak kompatibel lintas merek regulator di lapangan. Sementara itu, sistem katup solenoid industri berbasis PLC (Rp2.000.000–Rp5.000.000) terlalu mahal dan memerlukan perombakan pipa logam permanen.

Berangkat dari permasalahan tersebut serta selaras dengan kompetensi keahlian **Rekayasa Perangkat Lunak (RPL)** di SMK Telkom Purwokerto, tim mengembangkan **SIGAS (Sistem Integrasi Gas Aman)**—sebuah ekosistem keselamatan dan otomatisasi dapur komersial berbasis *Internet of Things* (IoT) yang memadukan sensor satelit MQ-6 setinggi lantai, katup solenoid kuningan 12V *Normally Closed* (`2W-025-08`), *Smart Cooking Timer* interaktif berbasis *rotary encoder* EC11, pewaktu kunci malam otomatis berbasis RTC DS3231, serta aplikasi pemantauan dan kendali jarak jauh berbasis Flutter dan Firebase. Melalui integrasi proteksi gas otomatis dengan fitur *timer* masak harian yang langsung terpakai setiap hari oleh pedagang, SIGAS tidak hanya menjawab kebutuhan keselamatan kerja dapur UMKM, tetapi juga membuka peluang kewirausahaan teknologi terapan yang terukur, terjangkau, dan siap diproduksi secara berkelanjutan.

---

## 1.2 Rumusan Masalah

Berdasarkan latar belakang di atas, rumusan masalah dalam pengembangan inovasi SIGAS adalah sebagai berikut:

1. Bagaimana merancang dan membangun sistem keselamatan gas LPG berbasis IoT (SIGAS) yang mampu mendeteksi kebocoran gas di permukaan lantai dan memutus aliran gas secara otomatis melalui katup solenoid dengan arsitektur *edge-autonomous* (tetap bekerja meskipun koneksi internet terputus)?
2. Bagaimana mengintegrasikan fitur *Smart Cooking Timer* (menggunakan *rotary encoder* EC11) dan kunci jadwal malam otomatis (*Night Auto-Lockout* via RTC DS3231) ke dalam satu antarmuka lokal (OLED 0,96 inci) dan aplikasi seluler (Flutter–Firebase) untuk mencegah skenario *unattended cooking* serta *pressurized night leak*?
3. Bagaimana merancang konstruksi mekanis casing 3D bertingkat (*dual-zone thermal & gas isolation*) beserta rancangan papan sirkuit terpadu (*custom PCB*) agar perangkat aman, tahan panas lingkungan dapur UMKM, mudah dipasang (*plug-and-play*), dan efisien dari sisi biaya produksi (HPP)?
4. Bagaimana tingkat kinerja teknis, kelayakan numerasi efisiensi biaya, serta penerimaan pelaku UMKM kuliner di Purwokerto Selatan terhadap inovasi dan model bisnis SIGAS?

---

## 1.3 Tujuan

Sejalan dengan rumusan masalah di atas, tujuan yang ingin dicapai dari pelaksanaan program inovasi SIGAS adalah:

1. Menghasilkan perangkat SIGAS (boks pengendali utama V3.3 + pod sensor satelit MQ-6 + aplikasi seluler Flutter–Firebase) yang mampu mendeteksi konsentrasi gas LPG di atas ambang bahaya ($\ge 400\text{ ppm}$) dan memutus katup solenoid secara lokal (*edge-autonomous*) dengan waktu respons pemutusan $< 1,0\text{ detik}$ serta peringatan lokal sirine $> 95\text{ dB}$.
2. Menghasilkan integrasi fitur *Smart Cooking Timer* berpresisi digital (rentang 1–480 menit menggunakan *rotary encoder* EC11 berfilter *hardware RC debounce*) dan fitur *Night Auto-Lockout* berbasis RTC DS3231 yang tersinkronisasi dengan layar OLED 0,96 inci dwibahasa (ID/EN) serta notifikasi *real-time* Firebase Cloud Messaging (FCM).
3. Menghasilkan desain mekanis casing 3D berbasis filamen PETG dengan sekat isolasi gas–elektronik 3,0 mm, braket tunggal universal *quick-release*, serta rancangan manufaktur *custom PCB* (varian V4 Dual Relay dan V5 Dual MOSFET kompak) yang memenuhi standar verifikasi *zero ERC/DRC error* dan menekan HPP produksi massal hingga kisaran Rp396.850–Rp480.000 per unit.
4. Mengetahui performa pengujian fungsional, akurasi deteksi, ketahanan operasional, kelayakan finansial, dan tingkat kepuasan pengguna UMKM kuliner di Kelurahan Purwokerto Kidul dan Purwokerto Kulon terhadap produk SIGAS melalui pengujian terukur dan evaluasi model bisnis.

---

## 1.4 Manfaat

Pengembangan dan penerapan inovasi SIGAS diharapkan memberikan manfaat nyata bagi berbagai pihak sebagai berikut:

1. **Bagi Masyarakat dan Lingkungan:** Menurunkan risiko kebakaran serta ledakan gas LPG di dapur UMKM kuliner dan permukiman padat, melindungi aset usaha masyarakat (rata-rata Rp15 juta–Rp35 juta per kios), mencegah pemborosan energi bahan bakar fosil akibat kebocoran mikro atau kompor menyala tanpa pengawasan, serta menekan emisi karbon akibat insiden kebakaran bangunan.
2. **Bagi Sekolah (SMK Telkom Purwokerto):** Memperkuat portofolio riset terapan dan *Teaching Factory* (TeFa) sekolah pada bidang teknologi IoT dan rekayasa perangkat lunak, serta menjadi bukti konkret implementasi pembelajaran berbasis proyek (*Project-Based Learning*) lintas disiplin STEAM.
3. **Bagi Tim Penyusun:** Meningkatkan kompetensi teknis terpadu—meliputi pemrograman *embedded* ESP32, pengembangan aplikasi lintas platform Flutter, integrasi *cloud* Firebase, desain mekanis 3D OpenSCAD, perancangan PCB KiCad, hingga kemampuan numerasi bisnis, validasi pasar, dan manajemen kewirausahaan rintisan (*technopreneurship*).
4. **Bagi Dunia Usaha dan Dunia Industri (DUDI):** Menghadirkan solusi proteksi keselamatan kerja (*K3 dapur*) yang terjangkau dan mudah diterapkan pada sektor UMKM kuliner, pujasera, katering, serta HORECA, sekaligus membuka peluang kolaborasi manufaktur lokal (3D printing, *injection molding*, fabrikasi PCB) dan skema distribusi bersama koperasi pedagang maupun dinas terkait.

---

## 1.5 Batasan dan Ruang Lingkup

Agar pengembangan dan pengujian berjalan fokus serta terukur, ruang lingkup inovasi SIGAS dibatasi pada ketentuan berikut:

1. **Lokasi Penerapan:** Uji coba, observasi, dan validasi pengguna difokuskan pada pelaku UMKM kuliner di wilayah Kelurahan Purwokerto Kidul dan Purwokerto Kulon, Kecamatan Purwokerto Selatan, Kabupaten Banyumas, Provinsi Jawa Tengah.
2. **Sasaran Pengguna dan Instalasi Gas:** Perangkat dirancang khusus untuk dapur komersial skala UMKM (warung makan, kedai, pujasera, katering) serta rumah tangga yang menggunakan tabung LPG 3 kg maupun 12 kg dengan regulator tekanan rendah standar SNI 7369:2012 (tekanan kerja keluaran 28–30 mbar) dan selang LPG fleksibel standar SNI 7213 / SNI 8022. Perangkat tidak ditujukan untuk jalur pipa gas industri bertekanan tinggi (*high-pressure pipeline* $> 8\text{ bar}$).
3. **Skala Pengembangan dan Produksi:** Pada periode program Sayembara STEAMPreneur SMK 2026, ruang lingkup mencakup perancangan, fabrikasi, dan validasi lapangan prototipe fungsional utuh **SIGAS V3.3** (berbasis mikrokontroler ESP32, firmware v3.2.0, aplikasi seluler Flutter–Firebase, casing 3D PETG terkalibrasi), dilengkapi cetak biru kesiapan manufaktur skala lanjut berupa desain *custom PCB* **V4.0 (Dual Relay)** dan **V5.0 (Dual MOSFET Kompak)** beserta file CAD STL khusus masing-masing varian PCB.
4. **Jangka Waktu Pelaksanaan:** Seluruh rangkaian kegiatan mulai dari observasi, perancangan, perakitan, pengujian, validasi pasar, hingga penyusunan laporan akhir dilaksanakan pada **27 Agustus 2026 sampai dengan 3 Desember 2026** dengan dukungan dana bantuan program sebesar Rp1.000.000,00.

---

# BAB II
# DESKRIPSI INOVASI

## 2.1 Gambaran Umum Produk/Inovasi

**SIGAS (Sistem Integrasi Gas Aman)** adalah produk inovasi teknologi terapan kategori **Bidang Teknologi Informasi** yang berbentuk **ekosistem perangkat keras–perangkat lunak IoT terintegrasi (*cyber-physical safety system*)** untuk memproteksi sekaligus mengotomatisasi pengendalian aliran gas LPG pada dapur komersial UMKM. Berbeda dari detektor gas konvensional yang bersifat pasif, SIGAS menerapkan konsep ***Triple-Tier Active Protection***—menggabungkan deteksi dini kebocoran gas di level lantai, pemutusan aliran gas fisik seketika melalui katup solenoid elektromagnetik, pengatur waktu memasak cerdas (*Smart Cooking Timer*), dan kunci jadwal operasional malam otomatis (*Night Auto-Lockout*).

Secara arsitektural, satu paket lengkap SIGAS terdiri atas tiga subsistem utama yang bekerja secara sinergis:

1. **Pod Sensor Satelit MQ-6 (*Floor-Level Gas Sensing*):** Unit sensor semikonduktor timah oksida ($\text{SnO}_2$) tipe MQ-6 yang dikemas dalam wadah PETG kompak (`40,0 × 55,0 × 36,0 mm`) dan ditempatkan pada ketinggian 10–15 cm dari permukaan lantai dapur menggunakan *suction cup* Ø 40 mm atau sekrup dinding. Penempatan terpisah sejauh 1,5 meter melalui konektor ulir industri `GX12-3` (*plug-and-play*) memastikan akumulasi uap LPG yang lebih berat dari udara terdeteksi lebih dini sebelum naik ke area kompor (Mallik et al., 2020; Pamungkas et al., 2024).
2. **Boks Pengendali Utama (*Main Control Box V3.3*):** Wadah berdesain bertingkat (`165,0 × 88,0 × 85,0 mm`) berbahan filamen PETG tahan panas ($\text{HDT} \approx 80^\circ\text{C}$) yang dipisahkan secara fisik oleh sekat solid (*firewall bulkhead*) setebal `3,0 mm` menjadi dua ruang terisolasi:
   - **Zona Kiri (Ruang Gas & Aktuator):** Menampung katup solenoid kuningan `2W-025-08` (1/4" BSP, 12V DC, *Normally Closed*, diafragma NBR) di atas lantai dipertebal `4,50 mm` dengan dua nepel selang kuningan eksternal (`Ø 13,5 mm`, hex `16 mm`) yang cocok langsung dengan selang karet LPG SNI tanpa modifikasi pipa. Dua lubang *drain* bawah (`Ø 6,5 mm`) dan kisi ventilasi atas menjaga disipasi panas koil tetap optimal.
   - **Zona Kanan (Ruang Elektronik & Antarmuka):** Menampung mikrokontroler **ESP32** sebagai otak *edge-autonomous* (Maltezos et al., 2022; Nurhayati et al., 2026), penggerak katup & sirine, modul jam presisi **RTC DS3231** ber-baterai cadangan untuk jadwal tutup malam otomatis, sensor suhu & kelembaban **DHT22 (AM2302)** yang terpasang rata (*flush*) di tutup atas, layar **OLED 0,96 inci SSD1306** dwibahasa (Indonesia/Inggris), sirine piezo **SFM-27** ($> 95\text{ dB}$), kenop putar **Rotary Encoder EC11** (`CONTROL / ↺ OK ↻`) untuk *Smart Cooking Timer* (1–480 menit), serta tombol logam fisik **`OVERRIDE / MUTE`** di dinding belakang boks. Seluruh boks terpasang pada **1 Braket Tunggal Universal *Quick-Release*** (`SIGAS_Universal_Bracket.stl`) yang mendukung pemasangan di lantai keramik (4× *suction cup* Ø 40 mm) maupun di dinding/kayu.
3. **Aplikasi Seluler & Telemetri Cloud (Flutter + Firebase):** Aplikasi lintas platform yang terhubung ke **Firebase Realtime Database** dan **Firebase Cloud Messaging (FCM)** untuk menampilkan grafik kadar gas (ppm), suhu/kelembaban dapur, sisa waktu *cooking timer*, status katup, riwayat audit insiden, pengaturan jadwal *Night Auto-Lockout*, serta tombol darurat pemutusan gas jarak jauh (*remote shut-off*) tanpa memerlukan modifikasi pada tabung maupun jalur pipa gas permanen (Balogun et al., 2024).

**Prinsip Kerja Sistem (*Edge-Autonomous Safety*):** Selama operasional normal, ESP32 membaca sinyal analog MQ-6 (via kanal ADC1 `GPIO 34`) dan DHT22 setiap detik, lalu menyinkronkan telemetri ke Firebase apabila WiFi tersedia. Jika konsentrasi LPG mencapai atau melampaui ambang bahaya (`≥ 400 ppm`, yaitu 45 kali lebih rendah dari batas bawah ledakan LPG/*Lower Explosive Limit* sebesar 18.000 ppm), logika keamanan lokal di ESP32 langsung memutus catu daya 12V ke koil solenoid (`< 1,0 detik`) sehingga pegas internal menutup aliran gas secara *fail-safe*, membunyikan sirine piezo $> 95\text{ dB}$, menampilkan peringatan layar penuh pada OLED, dan mengirimkan notifikasi darurat ke ponsel pemilik. Keputusan pemutusan katup 100% diproses di perangkat lokal (*edge computing*) sehingga tetap berfungsi penuh meskipun koneksi internet mati atau pemadaman listrik PLN terjadi (karena katup bertipe *Normally Closed* otomatis menutup saat kehilangan daya) (Dash et al., 2023; Maltezos et al., 2022).

> *[Sisipkan gambar produk di sini — Gunakan file render terbaru: `SIGAS_Konteks_PitchDeck_BMC/Render_3D_PCB_Terpasang_di_Alat/03_Unit_Tertutup_Lengkap/SIGAS_Closed_01_Hero_Depan_Kanan.png` dan `02_PCB_V5_MOSFET/V5_04_Exploded_Lengkap.png`]*
>
> **Gambar 2.1** Visualisasi 3D Realistis Unit Boks Utama SIGAS V3.3 Tertutup Lengkap (Kiri/Atas) dan Susunan *Exploded Assembly* Komponen Internal (Kanan/Bawah).

---

## 2.2 Integrasi STEAM

Pengembangan SIGAS memadukan kelima disiplin **STEAM (*Science, Technology, Engineering, Arts, and Mathematics*)** secara fungsional dan saling menopang dari tahap perumusan masalah hingga manufaktur prototipe dan validasi finansial. Rincian penerapan konkret setiap unsur disajikan pada **Tabel 2.1**.

**Tabel 2.1 Integrasi Unsur STEAM pada Inovasi SIGAS**

| Unsur | Penerapan dalam Inovasi | Bukti / Contoh Konkret pada SIGAS |
| :--- | :--- | :--- |
| **Science (Sains)** | Penerapan prinsip fisika densitas fluida gas, kimia sensor semikonduktor oksida logam ($\text{SnO}_2$), termodinamika Segitiga Api (*Fire Triangle*), fenomena *boil-dry thermal runaway*, serta mekanika fluida tekanan balik (*lock-up pressure*) regulator gas. | • Massa jenis LPG ($1,5\text{–}2,0\times$ udara) melandasi penempatan Pod Satelit MQ-6 pada ketinggian 10–15 cm dari lantai.<br>• Ambang *cutoff* `400 ppm` ($0,04\%$ vol) ditetapkan $45\times$ di bawah batas ledak LEL LPG ($1,8\%$ vol = `18.000 ppm`) untuk memutus sumber api kompor ($1.400^\circ\text{C}$) sebelum terjadi penyulutan (*flashback*).<br>• Penutupan solenoid menciptakan tekanan statis balik (*lock-up pressure* $\le 41\text{ mbar}$ sesuai SNI 7369:2012) yang mengangkat diafragma regulator.<br>• Dioda *flyback* `1N4007` meredam lonjakan tegangan induksi elektromagnetik (*Back-EMF* $V = -L \frac{di}{dt}$) dari koil solenoid 12V. |
| **Technology (Teknologi)** | Integrasi komputasi *edge* berbasis mikrokontroler IoT ESP32 Dual-Core, komunikasi bus digital I²C & 1-Wire, sistem *cloud real-time* (Firebase RTDB & FCM), aplikasi mobile lintas platform (Flutter), serta teknologi manufaktur digital (*CAD parametric modeling*, *FDM 3D printing*, dan desain PCB EDA). | • Firmware **SIGAS v3.2.0** (C++ / PlatformIO) dilengkapi *WiFi Captive Portal* (AP Mode), *dual-page OLED*, *blinking timer editor*, dan pilihan dwibahasa (ID/EN).<br>• Aplikasi seluler Flutter dengan *push alert* FCM dan *remote valve control*.<br>• Pemodelan parametrik 3D menggunakan **OpenSCAD** (menghasilkan STL *watertight manifold*) dan desain skematik/layout 2-layer PCB menggunakan **KiCad 10** (0 *ERC/DRC error*). |
| **Engineering (Rekayasa)** | Rekayasa mekanis, termal, dan elektronika melalui proses iterasi desain berbasis masalah lapangan (evolusi V1 → V2 → V3.3 serta optimasi PCB V4 → V5 MOSFET), isolasi zona gas–elektronik, proteksi *fail-safe*, dan *Design for Manufacturability* (DFM). | • Evolusi aktuator: meninggalkan servo regulator (V1, rentan selip & beda merek) dan boks tanpa sekat (V2, panas koil $55^\circ\text{C}$ & benturan kunci pas) menuju **V3.3** dengan sekat solid `3,0 mm`, dinding gas hex-sejajar `16 mm`, jendela `24,0 mm` ber-celah *ngetrep*, dan lantai solenoid dipertebal `4,50 mm`.<br>• Filter *hardware RC debounce* (2× kapasitor milar `103` / `10 nF` pada encoder EC11) menghilangkan *contact bounce*.<br>• Desain ulang **PCB V5.0 Dual MOSFET (`AOD4184A`)** menyusutkan luas papan 35,4% (dari `90×68 mm` menjadi `76×52 mm`) dan menghilangkan percikan kontak mekanis (*zero-spark solid-state switching*). |
| **Arts (Seni)** | Perancangan estetika produk industrial (*industrial product design*), ergonomi antarmuka fisik (*human-centered UX*), tipografi *debossed* pada casing, tata letak grafis layar OLED, serta identitas visual aplikasi & kemasan UMKM. | • Penataan simetris sejajar horizontal (*inline eye-hand alignment*) pada tutup atas (`Y = 38,0 mm`): kisi DHT22 *flush* putih → layar OLED di tengah → kenop rotari *knurled* hitam berpenanda kuning di kanan, sehingga tangan kanan tidak menutupi layar saat menyetel *timer*.<br>• Pemilihan palet warna industrial *Matte Slate-Navy* & *Graphite*, label timbul/cekung permanen (`SIGAS`, `DHT22`, `CONTROL`, `↺ OK ↻`, `SENSOR`, `12V DC`, `OVERRIDE`), dan penempatan tombol *override* merah di dinding belakang untuk mencegah tekanan tak disengaja. |
| **Mathematics (Matematika)** | Pemodelan matematis konversi kurva resistansi sensor MQ-6 ($R_s/R_0$) ke satuan PPM, perhitungan konstanta waktu filter RC, kalkulasi presisi toleransi mekanis CAD & *clearance* baut, analisis statistik uji kinerja, serta perhitungan numerasi HPP, efisiensi skala produksi, margin, dan proyeksi keuntungan. | • Konstanta waktu filter *debounce* encoder: $\tau = R \cdot C \approx 45\text{ k}\Omega \times 10\text{ nF} = 0,45\text{ ms}$.<br>• Perhitungan geometri heksagonal kunci pas 16 mm: $d_{\text{diag}} = \frac{16}{\cos 30^\circ} = 18,48\text{ mm}$ sehingga bukaan jendela `24,0 mm` menyisakan *clearance* aman.<br>• Reduksi luas papan PCB V4 → V5: $\frac{(90\times 68) - (76\times 52)}{90\times 68} \times 100\% = 35,42\%$.<br>• Perhitungan numerasi efisiensi biaya manufaktur & proyeksi profit bulanan yang diuraikan secara lengkap pada Bab IV dan Bab V. |

---

## 2.3 Keterkaitan dengan Konsentrasi Keahlian

Seluruh anggota tim penyusun berasal dari konsentrasi keahlian **Rekayasa Perangkat Lunak (RPL)** SMK Telkom Purwokerto (Kelas XI RPL). Inovasi SIGAS secara langsung mengaktualisasikan dan memperluas capaian kompetensi inti jurusan RPL ke ranah rekayasa sistem tertanam (*embedded software*) dan produk IoT siap pakai:

1. **Pemrograman Perangkat Tertanam & Manajemen *State Machine* (C++ / ESP32):** Kompetensi algoritma dan struktur data diterapkan untuk merancang arsitektur firmware **SIGAS v3.2.0** berbasis *non-blocking finite state machine* (menangani pembacaan sensor MQ-6/DHT22, *interrupt* quadrature *rotary encoder* EC11, hitung mundur *cooking timer*, penjadwalan RTC DS3231, *captive portal* konfigurasi WiFi, serta proteksi *watchdog* keselamatan secara simultan tanpa *blocking delay*).
2. **Pengembangan Aplikasi Seluler & Integrasi *Cloud Backend* (Flutter & Firebase):** Kompetensi pemrograman *mobile* dan basis data diterapkan dalam pembangunan aplikasi SIGAS berbasis **Flutter (Dart)** yang terintegrasi dengan **Firebase Realtime Database** (sinkronisasi data latensi rendah), autentikasi perangkat, penyimpanan log insiden, dan *Firebase Cloud Messaging* (FCM) untuk peringatan darurat jarak jauh.
3. **Perancangan Antarmuka & Pengalaman Pengguna (UI/UX Design):** Kompetensi desain UI/UX diterapkan pada dua lapisan—antarmuka mikro layar OLED `128 × 64 px` (2 halaman *standby*, indikator berkedip saat penyetelan *timer*, bilah petunjuk bergulir, dan layar peringatan darurat dwibahasa ID/EN) serta tata letak *dashboard* aplikasi seluler yang intuitif bagi pelaku UMKM non-teknis.
4. **Pengembangan Kompetensi Lintas Batas (*Cross-Disciplinary Maker Skills*):** Di luar kurikulum inti perangkat lunak, pelaksanaan proyek ini memperkaya kompetensi tim dalam pemodelan parametrik berbasis kode (*Code-as-CAD* di **OpenSCAD** yang dekat dengan paradigma pemrograman RPL), perancangan skematik & *layout* PCB di **KiCad**, serta kalkulasi kelayakan bisnis teknologi.

---

## 2.4 Kebaruan dan Keunggulan

Kebaruan utama SIGAS terletak pada **pergeseran paradigma dari "alarm pasif penunggu kebocoran" menjadi "sistem keselamatan dan otomatisasi memasak aktif 3-in-1"** yang dirancang khusus untuk realitas dapur UMKM Indonesia. Keunggulan kompetitif SIGAS ditopang oleh lima aspek kunci:

1. **Proteksi Aktif 3-in-1 (Kebocoran Gas + *Smart Cooking Timer* + *Night Auto-Lockout*):** Mengatasi sekaligus tiga skenario utama pemicu kebakaran dapur (*pressurized night leak*, *unattended cooking / boil-dry*, dan *boil-over flameout*). Keberadaan *Smart Cooking Timer* fisik di atas boks membuat alat digunakan puluhan kali setiap hari oleh juru masak, bukan sekadar pajangan pasif.
2. **Memutus Segitiga Api Bahkan Saat Bocor di Bawah Regulator:** Secara ilmiah, meskipun katup solenoid terpasang pada jalur selang setelah regulator, deteksi dini Pod MQ-6 setinggi lantai pada ambang `400 ppm` ($45\times$ di bawah LEL `18.000 ppm`) langsung memutus aliran gas ke tungku dalam $< 1,0\text{ detik}$, memadamkan api kompor ($1.400^\circ\text{C}$) sebagai sumber penyulut utama, membangkitkan *lock-up pressure* ($\le 41\text{ mbar}$, SNI 7369:2012) pada diafragma regulator, sekaligus mencegah kebakaran wajan (*grease fire*) saat penghuni panik mengevakuasi diri.
3. **Arsitektur *Edge-Autonomous* & *Fail-Safe Normally Closed*:** Berbeda dari perangkat IoT murni yang bergantung pada *cloud*, keputusan pemutusan gas 100% dijalankan lokal di ESP32 tanpa memerlukan internet, dan katup *Normally Closed* otomatis menutup penuh apabila listrik PLN padam.
4. **Konstruksi Industrial *Dual-Zone* & Pemasangan *Plug-and-Play* 1 Braket Universal:** Sekat solid `3,0 mm` menjaga suhu elektronik stabil dari panas koil solenoid ($50\text{–}55^\circ\text{C}$), nepel kuningan standar langsung cocok dengan selang LPG SNI tanpa perombakan pipa, dan 1 braket *quick-release* dapat dipasang di lantai keramik (*suction cup*) maupun dinding tanpa melubangi boks utama.
5. **Kesiapan Skala Manufaktur (*Custom PCB V4/V5 MOSFET*):** Selain prototipe fungsional V3.3 yang telah teruji, tim telah menuntaskan rancangan manufaktur PCB kustom V4.0 (Dual Relay) dan V5.0 (Dual MOSFET `AOD4184A` bebas percikan bunga api/kontak mekanis) lengkap dengan varian enclosure OpenSCAD terkalibrasi, sehingga mampu menekan biaya produksi secara signifikan untuk komersialisasi massal.

Perbandingan objektif antara SIGAS dengan produk maupun solusi sejenis yang beredar di pasar serta literatur akademik disajikan pada **Tabel 2.2**.

**Tabel 2.2 Perbandingan SIGAS dengan Produk dan Solusi Sejenis**

| Aspek Perbandingan | Alarm Gas Portabel Murah | Regulator Pengaman Bola Baja | Sistem Solenoid Industri (PLC) | Prototipe IoT Akademik (Servo / Notifikasi Saja) | Inovasi Tim (**SIGAS**) |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Kisaran Harga** | Rp50.000 – Rp100.000 | Rp120.000 – Rp250.000 | Rp2.000.000 – Rp5.000.000+ | Belum komersial / prototipe lab | **Rp1.499.000** (paket lengkap ritel komersial; opsi langganan remote Rp25.000/bln) |
| **Pemutus Aliran Gas Otomatis** | Tidak ada (hanya bunyi alarm) | Mekanis pasif (hanya menutup jika selang putus total) | Ya (katup industri pipa besi) | Sebagian tanpa katup; atau servo tuas regulator (rentan selip & beda merek) (Valencia et al., 2022) | **Ya — Katup Solenoid Kuningan 2W-025-08 *Normally Closed* (`< 1,0 detik`, *fail-safe*)** |
| **Deteksi Kebocoran Mikro di Lantai** | Terbatas (umumnya dicolok di dinding tinggi) | Tidak mampu mendeteksi kebocoran mikro | Ya (memerlukan instalasi sensor terpisah mahal) | Umumnya sensor menyatu di boks utama | **Ya — Pod Satelit MQ-6 terpisah setinggi 10–15 cm lantai (`GX12-3` 1,5 m)** |
| **Pencegahan *Unattended Cooking* (Timer Masak)** | Tidak ada | Tidak ada | Tidak ada | Tidak ada | **Ya — *Smart Cooking Timer* Rotary EC11 (1–480 menit) otomatis mematikan kompor** |
| **Kunci Jadwal Malam (*Night Auto-Lockout*)** | Tidak ada | Tidak ada | Opsional (perlu pemrograman PLC mahal) | Tidak ada | **Ya — Otomatis berbasis Hardware RTC DS3231 (bekerja *offline*)** |
| **Kemandirian Tanpa Internet (*Edge-Autonomous*)** | Ya (lokal saja, tanpa monitoring) | Ya (mekanis murni) | Ya (lokal) | Sering bergantung *cloud* untuk logika kontrol | **Ya — 100% *Edge-Autonomous* lokal + Telemetri & *Remote Cutoff* Flutter/Firebase** |
| **Kemudahan Pasang (*Plug-and-Play*)** | Mudah (colok listrik) | Mudah (pasang di tabung) | Sulit (rombak pipa permanen oleh teknisi) | Kurang fleksibel (bracket servo terikat 1 model regulator) | **Sangat Mudah — Nepel kuningan standar selang SNI + 1 Braket Universal *Quick-Release*** |
| **Dampak Lingkungan & Keselamatan** | Rendah (gas tetap bocor saat rumah/kios kosong) | Terbatas pada insiden selang putus | Tinggi, tetapi tidak terjangkau sektor UMKM | Sedang (belum terisolasi termal & belum siap produksi) | **Tinggi — Mencegah kebakaran dapur & pemborosan LPG fosil pada jutaan dapur UMKM dengan desain *dual-zone* & *zero-spark* PCB V5** |

---

## Daftar Pustaka Sementara (Referensi Bab I & Bab II — Gaya APA 7th, Terverifikasi)

Afiyat, N., Pramartaningthyas, E. K., & Prasetyo, A. (2026). IoT-based LPG gas leak detection system for real-time household safety monitoring integrated with Telegram bot notifications. *G-Tech: Jurnal Teknologi Terapan*, 10(1), 140–151. https://doi.org/10.70609/g-tech.v10i1.8650

Badan Pusat Statistik. (2024). *Statistik kesejahteraan rakyat 2024 (Hasil Survei Sosial Ekonomi Nasional / Susenas)*. Badan Pusat Statistik Republik Indonesia.

Badan Standardisasi Nasional. (2012). *SNI 7369:2012 — Regulator tekanan rendah untuk tabung baja LPG*. Badan Standardisasi Nasional.

Badan Standardisasi Nasional. (2014). *SNI 8022:2014 — Selang termoplastik elastomer untuk kompor gas LPG*. Badan Standardisasi Nasional.

Balogun, D., Shamim, S., Sipai, U., Kothari, N., Trivedi, T., & Patel, V. (2024). LPG Smart Guard: An IoT-based solution for real-time gas cylinder monitoring and safety in smart homes. *Engineering Proceedings*, 82(1), 9. https://doi.org/10.3390/ecsa-11-20471

Dash, A., Bandopadhay, S., Samal, S. R., & Poulkov, V. (2023). AI-enabled IoT framework for leakage detection and its consequence prediction during external transportation of LPG. *Sensors*, 23(14), 6473. https://doi.org/10.3390/s23146473

Kholil, M., Ismanto, I., & Akhsani, R. (2022). Pengembangan sistem pendeteksi kebocoran LPG menggunakan infrastruktur instant messaging berbasis Internet of Things. *Fountain of Informatics Journal*, 7(2), 53–56. https://doi.org/10.21111/fij.v7i2.6509

Kusuma, D. A., & Juliasari, N. (2024). Sistem deteksi kebocoran gas LPG (Liquefied Petroleum Gas) dan kebakaran menggunakan MQ-2 dan ESP32 berbasis IoT (Internet of Things). *JIFOSI*, 5(3). https://doi.org/10.33005/jifosi.v5i3.465

Maesyaroh, A., & Marcos, H. (2025). Perancangan prototipe deteksi kebocoran gas dengan sensor MQ2 dan NodeMCU ESP8266. *Infotekmesin*, 16(2), 465–470. https://doi.org/10.35970/infotekmesin.v16i2.2595

Mallik, A., Ahmed, S., Hossain, G. M. M., & Rahman, M. R. (2020). IoT utilized gas-leakage monitoring system with adaptive controls applicable to dual fuel powered naval vessels/ships: Development & implementation. *Cybernetics and Information Technologies*, 20(1), 138–155. https://doi.org/10.2478/cait-2020-0010

Maltezos, E., Petousakis, K., Dadoukis, A., Karagiannidis, L., Ouzounoglou, E., Krommyda, M., Hadjipavlis, G., & Amditis, A. (2022). A smart building fire and gas leakage alert system with edge computing and NG112 emergency call capabilities. *Information*, 13(4), 164. https://doi.org/10.3390/info13040164

National Fire Protection Association. (2024). *Home cooking fires*. National Fire Protection Association (NFPA) Research. https://www.nfpa.org/

Nurhayati, Nazelika, K., Nabilah, F., Yusuf, M., & Ramzy, A. H. (2026). LPG gas leakage detection and control system using ESP32 with automated solenoid valve and Telegram integration. *Jurnal Teknik Informatika*, 19(2), 436–447. https://doi.org/10.15408/jti.v19i2.54176

Pamungkas, D. R., Setiawan, A., & Widiyanto, A. (2024). Design of Arduino-based LPG gas leak detection tool using MQ-6 sensor. *Innovation, Technology, and Entrepreneurship Journal*, 1(1), 21–27. https://doi.org/10.31603/itej.10687

Salem, J., Smith, A., Wilmot, J., Messerschmidt, B., & Manes, M. (2026). The influence of cooking practices and social circumstances on kitchen fire incidents of residential buildings in the USA. *Fire Technology*, 62(4). https://doi.org/10.1007/s10694-026-01902-6

Valencia, V., Putra Purnama, L., Tjong, C., & Liman, J. (2022). Rancang bangun alat pendeteksi kebocoran gas LPG berbasis Internet of Things dengan katup regulator otomatis. *Techné: Jurnal Ilmiah Elektroteknika*, 21(2), 225–242. https://doi.org/10.31358/techne.v21i2.322

Wibowo, N., Zarory, H., Mursyitah, D., & Ullah, A. (2025). Fire detection design based on gas leakage accompanied by fire location point using ESP32 based on IoT. *Protek: Jurnal Ilmiah Teknik Elektro*, 12(1), 60–66. https://doi.org/10.33387/protk.v12i1.7744

Yulia, S., & Elfizon, E. (2022). Rancang bangun alat sistem pengaman dan monitoring kebocoran LPG berbasis Internet of Things (IoT). *JTEIN: Jurnal Teknik Elektro Indonesia*, 3(1), 25–36. https://doi.org/10.24036/jtein.v3i1.191
