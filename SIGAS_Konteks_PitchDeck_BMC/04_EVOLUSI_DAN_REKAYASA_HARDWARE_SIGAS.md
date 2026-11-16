# KISAH EVOLUSI & REKAYASA HARDWARE SIGAS: DARI AWAL HINGGA FINAL V3
**Dokumen Rekayasa Produk & Perjalanan R&D**  
**Inovator:** Tim Inovasi SMK Telkom Purwokerto  
**Topik:** Laporan Kronologis Perubahan Desain, Kegagalan Prototipe Awal, dan Solusi Rekayasa Final V3  

---

## 1. Latar Belakang: Mengapa Hardware SIGAS Harus Berevolusi?
Sebuah produk teknologi keselamatan (*life-safety device*) tidak boleh sekadar "bisa menyala di meja lab". Di dunia nyata, dapur pedagang kuliner adalah lingkungan yang ekstrem: suhu panas minyak goreng, cipratan bumbu, getaran kompor bertekanan tinggi, tikus got, dan ruang sempit.

Desain boks dan aktuator SIGAS melewati **3 fase evolusi besar** sebelum mencapai bentuk sempurna V3 yang siap diproduksi massal. Berikut adalah kisah rekayasanya:

---

## 2. Fase 1 (V1): Konsep Servo Motor pada Tuas Regulator (Gagal di Lapangan)

### A. Desain Awal
Pada tahap awal kompetisi, konsep yang kami gunakan adalah memasang motor servo berkekuatan tinggi (tipe *TD8120MG 20 kg·cm metal gear*) yang dipasang langsung di atas leher regulator tabung gas LPG 3 kg menggunakan bracket 3D print penjepit leher (*plug-on clamp*). Tuas servo bertugas memutar kenop regulator dari posisi terbuka ($90^\circ$) ke posisi tertutup ($0^\circ$).

### B. Mengapa Konsep V1 Ini Ditinggalkan? (Kelemahan Fatal)
1. **Ketidaksamaan Dimensi Regulator di Pasaran:**
   Di lapangan, regulator gas yang dipakai pedagang memiliki puluhan merek dan bentuk tuas yang berbeda-beda (ada yang putarannya keras, ada yang tuasnya pipih, ada yang bulat, dan ada yang memiliki tuas pengunci otomatis). Satu ukuran bracket servo tidak bisa pas untuk semua tabung.
2. **Kelelahan Mekanis (*Mechanical Fatigue* & *Stripping*):**
   Tuas regulator gas standar SNI dirancang untuk diputar tangan manusia dengan torsi awal yang cukup besar. Setelah ratusan kali buka-tutup, bracket penjepit plastik mulai melar (*creeping*), dan gigi servo berisiko aus atau selip saat darurat.
3. **Bahaya Sentuhan Fisik Saat Ganti Tabung:**
   Setiap kali tabung gas 3 kg habis (setiap 1–2 hari sekali bagi pedagang kuliner), pedagang harus mencopot seluruh rakitan servo bersama regulatornya. Hal ini merepotkan pedagang dan meningkatkan risiko kabel sensor tertarik atau servo terbentur lantai.

---

## 3. Fase 2 (V2): Katup Solenoid Kuningan Internal (Masalah Baru Muncul)

### A. Keputusan Beralih ke Solenoid Kuningan Industrial
Untuk menjamin keandalan 100% tanpa risiko gigi gir selip, kami beralih menggunakan **Katup Solenoid Elektromagnetik Kuningan 1/4'' (Tipe 2W-025-08)**. Katup ini dipasang memotong jalur selang gas setelah regulator. Begitu arus listrik diputus oleh relay, pegas baja internal katup akan menekan diafragma NBR dan menutup aliran gas secara mekanis dalam tempo $< 1.0\text{ detik}$.

### B. Desain Boks V2 (Solenoid di Dalam Boks) & Kegagalan Desainnya
Pada prototipe V2, kami mencoba memasukkan seluruh katup solenoid kuningan beserta nepel dan klem selangnya ke dalam satu boks plastik yang sama. Namun, saat diuji coba oleh tangan manusia nyata, muncul 4 masalah kritis:

1. **Tabrakan Kunci Pas Heksagonal 16 mm (*Wrench Clearance Collision*):**
   Nepel selang kuningan memiliki leher heksagonal berukuran kunci `16.0 mm` (diagonal putar `18.48 mm`). Karena nepel berada di dalam dinding boks yang sempit, kunci pas mekanik tidak bisa masuk dan tidak bisa diputar $360^\circ$ untuk mengencangkan nepel ke balok kuningan. Pedagang terpaksa mengencangkan hanya dengan tang jepit, menyebabkan ulir rentan bocor.
2. **Bahaya Gas Terperangkap (*Trapped Gas Hazard*):**
   Klem selang gas (*hose clamp*) berada di dalam ruangan boks tertutup. Jika klem selang sedikit kendor, gas LPG yang bocor akan terakumulasi di dalam boks bodi plastik dan mengenai percikan sakelar relay elektronik!
3. **Konduksi Panas Koil Solenoid ke Mikrokontroler (*Thermal Runaway*):**
   Koil elektromagnetik solenoid yang aktif menyerap daya $\approx 8 - 12\text{ Watt}$ dan suhunya dapat mencapai $50^\circ\text{C} - 55^\circ\text{C}$. Pada boks V2 yang tidak bersekat, panas ini langsung memanaskan mikrokontroler ESP32 dan modul RTC DS3231, menyebabkan chip *overheating* dan pembacaan sensor menjadi kacau.
4. **Braket Dinding Tipis & Rel Bergoyang:**
   Braket dinding versi awal hanya memiliki ketebalan rel $3.5\text{ mm}$ dengan lidah pegas plastik tipis (*snap-latch*). Saat selang gas kompor ditarik, braket plastik melengkung dan boks bergetar hebat.

---

## 4. Fase 3 (Final V3.0): Boks Bertingkat Hex-Sejajar, Rel Visor Klik-Pegas & 1 Braket Universal

Melihat semua kendala di atas—dan menyempurnakan saku nepel dalam yang masih sempit untuk rahang kunci pas—kami merombak total arsitektur fisik boks menjadi **SIGAS V3.0 (Dinding Gas Bertingkat Hex-Sejajar & External Nepel Sumbu Y)** yang sekarang menjadi standar final produksi:

```mermaid
flowchart LR
    subgraph Dinding Bertingkat Hex-Sejajar
        POCKET_IN["Zona Kunci Pas Terbuka 38 mm\n(Hex 16mm Sejajar Dinding Depan Y=19)"]
        POCKET_OUT["Zona Kunci Pas Terbuka 38 mm\n(Hex 16mm Sejajar Dinding Belakang Y=69)"]
    end
    
    subgraph Ruang Kiri Boks [Zona Gas & Katup]
        SOL["Katup Solenoid 2W-025-08\n(Balok Kuningan Padat, Baut Rata Z=0)"]
        RAIL["Rel C-Channel Visor\n(Slide-Rail & Klip Pegas Klik)"]
        DRAIN["Ventilasi Drain Bawah\n(2x Ø 6.5 mm Tembus Braket)"]
        GRILL_TOP["Kisi Pendingin Atas\n(Headroom Koil 3.6 mm)"]
    end
    
    subgraph Sekat Pemisah
        BULKHEAD["Firewall Bulkhead 3.0 mm\n(+ U-Notch Kabel 16x16 mm)"]
    end
    
    subgraph Ruang Kanan Boks [Zona Elektronik Sensitif]
        ESP["ESP32 DevKit V1"]
        RELAY["Relay 2-Channel"]
        RTC["DS3231 RTC"]
        OLED_MOD["Layar OLED 0.96''\n(Cradle Tumpuan Monolitik)"]
        BUZZER_MOD["Buzzer SFM-27 Ø 22.7mm\n(Kerah Selongsong Ngetrep)"]
    end

    POCKET_IN -->|Nepel Luar| SOL
    SOL -->|Aliran Gas Aman| POCKET_OUT
    SOL -.->|Terisolasi| BULKHEAD
    BULKHEAD -.->|Suhu Stabil 32°C| ESP
```

### Rincian Inovasi Kunci pada Desain Final V3.0:

#### 1. Ruang Gas Bertingkat Hex-Sejajar (`Y = 19..69 mm`) & Zona Kunci Pas `38,0 mm`
* Lebar memanjang ruang gas dipangkas sejajar (`±0,08 mm`) dengan muka luar hex kuningan `16 mm` (`Y = 19,0 .. 69,0 mm`) dan lantai di bawah hex diberi takik bebas rahang (`Y = 19,0..22,8 mm` & `65,2..69,0 mm`) dengan lebar bukaan kunci pas **`38,0 mm` (`X = 9,2 .. 47,2 mm`)**.
* **Keuntungan:** Leher hex kuningan `16 mm` (diagonal `18,48 mm`) dan seluruh klem selang berada tepat di muka terbuka. Kunci pas mekanik bebas menggigit seluruh bidang hex dan berputar leluasa tanpa terhalang dinding terowongan, sementara kebocoran selang langsung terbuang ke udara bebas.

#### 2. Tutup Visor Arched Ber-Rel C-Channel & Klip Pegas Otomatis (`Slide-Rail Click-Lock`)
* Bagian depan & belakang penutup koil solenoid pada Tutup Atas dilengkapi *visor* ber-arch `45°` (`Z >= 24,8 mm`, bebas di atas puncak hex `22,29 mm` tanpa perlu support cetak) dengan sepasang lidah rel tipis (`1,85 mm`) berlengan pegas klik.
* Saat Tutup diturunkan dari atas (`-Z`), lidah kanan-kiri masuk diapit saluran C-channel Base (`2,40 mm`) dan mengklik masuk ke jendela pengunci luar (`Z = 28,4..32,8 mm`) sebelum diperkuat 4 baut M3 sudut.
* Tinggi bodi bawah disesuaikan ke **`66,5 mm`** dan tutup **`18,5 mm`** (total boks tertutup **`85,0 mm`**, plafon dalam `Z = 82,0 mm`) untuk menjamin *headroom* aman **`3,50 mm`** di atas puncak mur kubah (*acorn nut* + ring `1 mm`) katup solenoid yang memiliki tinggi total aktual **`75,5 mm`**.

#### 3. Sekat Pemisah Solid 3.0 mm (*Firewall Bulkhead*) & Validasi Dimensi Aktual Solenoid + Nozle `13,5 mm`
* Ruang boks dibagi dua zona terisolasi (Zona Gas `48,0 mm` vs Zona Elektronik `108,0 mm`) oleh sekat solid **`3,0 mm`** dengan **celah U-slot kabel koil selebar `9,2 mm`** (pas untuk grommet kabel **`Ø 8,5 mm`** yang titik tengahnya berada **`26,5 mm` dari puncak tabung hitam koil** pada `Z = 34,6 mm`, dasar lengkung di `Z = 30,0 mm`), penahan samping balok kuningan disesuaikan dengan tinggi aktual balok **`19,1 mm` (`18,1 mm` bodi + `1,0 mm` kaki *house mur*)**, drat **`G1/4" (12 mm)`** dengan **nozle kuningan `Ø 13,5 mm` sepanjang `23,1 mm`** dari muka hex `16 mm`, serta **2 lubang baut diagonal bawah lantai berjarak as-ke-as `30,8 mm` (`dY = 23,1 mm`, `dX = 20,37 mm`)** *countersunk* rata `Z = 0` untuk *house mur* `Ø 7,85 mm`.

#### 4. Jendela Layar OLED 0.96" Flush & Klem Belakang Snap-Fit (Bebas Lem)
* **Jendela Tembus Penuh:** Bukaan kaca OLED berukuran presisi **`27,00 mm x 15,55 mm`** menembus rata (*flush*) tanpa saku menjorok yang menimbun debu minyak.
* **Tumpuan Monolitik & Klem Belakang ([SIGAS_OLED_Back_Clamp.stl](./Model_STL_3D_Siap_Cetak/SIGAS_OLED_Back_Clamp.stl)):** Mengunci PCB OLED dari belakang memakai kancing *snap-fit* samping dan jendela kabel `15,0 x 10,0 mm` untuk konektor DuPont 4-pin tanpa perekat/lem.

#### 5. Dudukan Ngetrep Rotary Encoder KY-040 ("TIMER MASAK") + Jendela Sensor Suhu DHT22 di Atas + Relokasi Tombol Override `12.30 mm` ke Samping Kanan + Casing Buzzer SFM-27
* **Rotary Encoder Switch KY-040 di Atas Tutup (`(X=106,0, Y=64,5)`):** Lubang poros drat `M7` berdiameter **`7,30 mm`** dilengkapi 12 garis skala *dial* melingkar, label *debossed* **`"TIMER MASAK"`**, serta **dudukan ngetrep anti-putar ganda** di plafon dalam (`kerah persegi 13,6 mm` pengunci bodi metal + `penjepit sudut PCB 19,4 mm`) sehingga modul KY-040 mustahil ikut berputar saat kenop diputar.
* **Jendela & Dudukan Terintegrasi Sensor Suhu/Kelembaban DHT22 di Atas Tutup (`(X=71,5, Y=39,0)`):** Dipasang menghadap ke luar pada permukaan tutup atas di sebelah kiri layar OLED agar sensor AM2302 (`15,30 × 25,20 × 7,80 mm`) membaca suhu/kelembaban aktual udara dapur tanpa bias panas internal (*self-heating*) regulator/ESP32. Dilengkapi jendela tembus **`14,30 × 19,00 mm`** dengan bezel luar `1,80 mm`, kantong presisi **`15,70 × 20,40 mm`**, *shelf* penahan kuping baut + lubang pilot sekrup **`M2,5/M3`**, `4` tonjolan *snap-fit* `45°` bebas *support*, celah `-Y` selebar `11,2 mm` untuk 4 pin ke `GPIO 27`, serta label *debossed* **`"DHT22"`**.
* **Relokasi Tombol Sakelar Logam `12,30 mm` (`"OVERRIDE"`) ke Dinding Samping Kanan (`X=165,0, Y=44,0, Z=45,0`):** Diposisikan proporsional di tengah tinggi dinding samping (`Z = 45,0 mm`, sejajar dengan soket depan dan bebas `> 14 mm` di atas *terminal block* hijau di atas PCB) dengan puncak *teardrop* $45^\circ$ (cetak 100% bebas *support*), memisahkan interaksi harian (Timer di atas) dari tombol intervensi darurat (Override di samping).
* **Dudukan Terintegrasi Buzzer SFM-27 (`Ø 22,7 mm`):** Selongsong ngetrep `ID 23,2 mm` $\times$ tinggi `6,5 mm`, 2 tiang baut kuping pitch `29,8 mm`, celah kabel `7,0 mm`, kisi akustik 7 lubang (`6,0 mm` pusat + `6 × 2,8 mm`), serta klem belakang terpisah ([SIGAS_Buzzer_Back_Clamp.stl](./Model_STL_3D_Siap_Cetak/SIGAS_Buzzer_Back_Clamp.stl)).

#### 6. 1 Braket Tunggal Universal Quick-Release (Anti-Nyangkut, Lantai Datar `5.0 mm`)
* **Konsolidasi 1 Braket untuk Semua Medan ([SIGAS_Universal_Bracket.stl](./Model_STL_3D_Siap_Cetak/SIGAS_Universal_Bracket.stl)):** Dipakai baik untuk **lantai keramik/marmer** (`4 suction cup Ø 40 mm M4`) maupun **dinding/kayu** (`copot kop & baut suction cup`, lalu sekrup via 4 lubang kuping + 2 lubang countersunk tengah tersembunyi).
* **Pelat Punggung Datar Solid `5,0 mm` & `8` Rusuk Penguat:** Bebas emboss/cekungan dasar agar kekakuan struktur terjaga penuh; kuping sayap `4,5 mm` diperkuat 8 *buttress gussets* anti-lentur, dinding cradle `4,5 mm`, terbuka total di muka kunci pas depan-belakang & jalur kabel sensor (`21,0 mm`) / USB.
* **Lepas-Pasang 1 Detik Tanpa Lubang Tembus:** Menggunakan **4 menara pengepas tirus lurus (`Z = 5..10 mm`, soket kubah kedap `X = 7,8 / 156,5 mm`)** + **2 tuas klep klik samping *quick-release* (`21,3 × 2,2 mm`)**.
* **Pod Satelit MQ-6 Kompak Universal ([SIGAS_Satellite_MQ6_Pod.stl](./Model_STL_3D_Siap_Cetak/SIGAS_Satellite_MQ6_Pod.stl)):** Dikalibrasi kompak pas modul FC-22 `32×22×27 mm` (`40,0 × 55,0 × 36,0 mm`), dilengkapi **1 lubang kabel langsung `Ø 6,5 mm`** ke *Main Box* (tanpa soket panel tambahan + 2 tiang *strain relief* anti-tarik) dan **1 *section* kop karet indentik Braket Utama (`4,5 mm` + 2 rusuk segitiga, `offset 13,5 mm`)** untuk *suction cup* Ø `40 mm` M4 yang dapat dicopot & diganti baut/mur M4 maupun skrup dinding.

---

## 5. Parameter Ukuran Final Boks Bodi Utama SIGAS V3.0

| Komponen / Fitur | Ukuran Aktual (mm) | Toleransi & Keterangan |
| :--- | :---: | :--- |
| **Lebar Luar Boks Total ($X$)** | **`165.0 mm`** | Ruang Gas (48 mm) + Sekat (3 mm) + Ruang PCB (108 mm) + Dinding |
| **Kedalaman Luar Boks ($Y$)** | **`88.0 mm` / `50.0 mm` (Zona Gas)** | Bertingkat: Zona PCB `Y=0..88`, Zona Gas Hex-Sejajar `Y=19..69` (balok `37,1 mm` + 2 hex `6,45 mm`; nozle `Ø 13,5 × 23,1 mm`) |
| **Tinggi Bodi Bawah ($Z$)** | **`66.5 mm`** | Menampung solenoid 2W-025-08 (`tinggi total 75,5 mm`: balok `19,1/18,1 mm` + leher `3 mm` + koil `36 mm` + ring `1 mm` + mur kubah) & PCB; rel visor `Z=24,2..66,5` |
| **Tinggi Tutup Atas ($Z$)** | **`18.5 mm`** | Total tinggi boks tertutup = **`85.0 mm`** (plafon dalam `Z=82,0 mm`, *headroom* aman `3,5 mm` di atas puncak solenoid `78,5 mm`) |
| **Ketebalan Seluruh Dinding** | **`3.0 mm`** | Dinding luar, lantai, sekat tengah (`+ U-slot kabel 9,2 mm` untuk grommet `Ø 8,5 mm` di `26,5 mm` dari atas koil), plafon seragam `3.0 mm` |
| **Lubang Baut & Drain Solenoid** | **`Diagonal 30.8 mm (23.1 × 20.37 mm)`** | 2 slot `5.0 × 6.0 mm` *countersunk* rata `Z=0` (`Ø 8.8 mm`) untuk house mur `Ø 7.85 mm` + 2 drain `Ø 6.5 mm` |
| **Radius Sudut Membulat Luar** | **`R 5.0 mm`** | 4 Tiang baut M3 konsentris sudut bertingkat + pin interlocking |
| **Jendela Layar OLED 0.96"** | **`27.00 x 15.55 mm`** | Through-cut lurus tembus rata tanpa selaput sisa |
| **Jendela & Dudukan DHT22 (Atas)** | **`14.30 x 19.00 mm`** | Posisi `(X=71,5, Y=39,0)`, kantong `15,70 × 20,40 mm` bezel `1,80 mm`, *shelf* pilot M2.5/M3 + snap `45°` + celah pin `-Y` + teks `"DHT22"` |
| **Dudukan Rotary Timer KY-040 (Atas)** | **`Lubang M7 Ø 7.30 mm`** | Kerah anti-putar `13.6 x 13.6 mm` + penjepit PCB `19.4 mm` + 12 skala dial |
| **Lubang Sakelar Override (Samping +X)** | **`Dia 12.30 mm (Z=45.0 mm)`** | Puncak teardrop $45^\circ$ anti-support + chamfer luar + teks `"OVERRIDE"` (bebas di atas terminal hijau) |
| **Lubang Soket Aviation Sensor (Depan -Y)** | **`GX12-3 M12 D-Flat (12.35 × 11.45 mm)`** | Posisi `X=80, Z=45.0`, konektor logam 3-pin ulir *Plug-and-Play* kabel sensor gas + teks `"SENSOR"` (bebas di atas ESP32) |
| **Lubang Soket Barel 12V DC (Depan -Y)** | **`M8×1 Double-Flat (8.35 × 7.45 mm)`** | Posisi Area 1 (`X=112, Z=45.0`), anti-putar sesuai spek `7×8 mm` + ceruk `Ø 10.5 mm` + teks `"12V DC"` (bebas di atas JST Relay) |
| **Tiang Spacer M3 PCB Bolong** | **`4 Tiang × 15.0 mm (1.5 cm)`** | Pertinak `9.2 × 7.0 cm`, pitch **`68.0 × 58.0 mm`** (simetris `6.00 mm` tepi atas-bawah, `3.35 mm` tepi potong kiri $\rightarrow$ `X=62/130`, `Y=15/73`), lubang PCB `Ø 3.0 mm`, pilot M3 `Ø 2.8 mm` |
| **Dudukan Buzzer Sirine SFM-27** | **`Dia Dalam 23.20 mm`** | 2 Tiang baut kuping pitch `29.80 mm` + celah kabel `7.0 mm` |
| **Kunci Boks–Braket (Quick-Release)** | **`4 Pin Tirus + 2 Tuas Klep`** | 4 soket tirus tertutup (`X=7.8/156.5`, `Y=26..62`) + 2 ceruk klep (`Z=3.5..10.3`) |
| **Braket Universal Tunggal** | **`213.0 x 93.9 x 16.5 mm`** | Pelat punggung datar solid `5.0 mm`, dinding `4.5 mm`, sayap `4.5 mm` + `8` rusuk |
| **Pod Satelit Sensor MQ-6 (Kompak V3.2)** | **`40.0 x 55.0 x 36.0 mm`** | Kalibrasi FC-22 `32×22×27 mm` (`clear bawah 9.4 mm`, *headroom* atas `3.7 mm`), 1 lubang kabel langsung `Ø 6.5 mm` (+ tiang *strain relief*), 1 kuping `4.5 mm` offset `13.5 mm` + 2 rusuk (*suction cup* Ø `40 mm` / copot $\rightarrow$ mur M4 atau skrup) |
