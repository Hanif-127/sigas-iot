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

## 4. Fase 3 (Final V3.0): Boks Bertingkat Hex-Sejajar, Pipi Penutup 8 mm Ber-Celah Ngetrep & 1 Braket Universal

Melihat semua kendala di atas—dan menyempurnakan saku nepel dalam yang masih sempit untuk rahang kunci pas—kami merombak total arsitektur fisik boks menjadi **SIGAS V3.0 (Dinding Gas Bertingkat Hex-Sejajar & External Nepel Sumbu Y)** yang sekarang menjadi standar final produksi:

```mermaid
flowchart LR
    subgraph Dinding Bertingkat Hex-Sejajar
        POCKET_IN["Jendela Hex Pas 24,0 mm + Pipi 2×7 mm Ngetrep\n(Hex 16mm Sejajar Dinding Depan Y=19)"]
        POCKET_OUT["Jendela Hex Pas 24,0 mm + Pipi 2×7 mm Ngetrep\n(Hex 16mm Sejajar Dinding Belakang Y=69)"]
    end
    
    subgraph Ruang Kiri Boks [Zona Gas & Katup]
        SOL["Katup Solenoid 2W-025-08\n(Lantai Dipertebal 4.5 mm, Baut L M5)"]
        RAIL["Rel C-Channel Visor\n(Slide Mulus Solid Tanpa Lock)"]
        DRAIN["Ventilasi Drain Bawah\n(2x Ø 6.5 mm Tembus Braket)"]
        GRILL_TOP["Kisi Pendingin Atas\n(Headroom Koil 2.0 mm)"]
    end
    
    subgraph Sekat Pemisah
        BULKHEAD["Firewall Bulkhead 3.0 mm\n(+ U-Notch Kabel 16x16 mm)"]
    end
    
    subgraph Ruang Kanan Boks [Zona Elektronik Sensitif]
        ESP["ESP32 DevKit V1"]
        RELAY["Relay 2-Channel"]
        RTC["DS3231 RTC"]
        OLED_MOD["Layar OLED 0.96''\n(Cradle Snap-Fit Tanpa Baut)"]
        BUZZER_MOD["Buzzer SFM-27 Ø 22.7mm\n(Baris Atas, Dinding 9.50 mm)"]
    end

    POCKET_IN -->|Nepel Luar| SOL
    SOL -->|Aliran Gas Aman| POCKET_OUT
    SOL -.->|Terisolasi| BULKHEAD
    BULKHEAD -.->|Suhu Stabil 32°C| ESP
```

### Rincian Inovasi Kunci pada Desain Final V3.0:

#### 1. Ruang Gas Bertingkat Hex-Sejajar (`Y = 19..69 mm`), Pipi Samping `2×7,0 mm` & Jendela Hex Pas `24,0 mm`
* Lebar memanjang ruang gas dipangkas sejajar (`±0,08 mm`) dengan muka luar hex kuningan `16 mm` (`Y = 19,0 .. 69,0 mm`). Sisi kiri (`X = 9,2..16,2 mm`) dan kanan (`X = 40,2..47,2 mm`) pada dinding depan maupun belakang kini **ditutup pipi pengapit masing-masing `7,00 mm`** sehingga bukaan bawah berada presisi di **`24,0 mm` (`X = 16,2 .. 40,2 mm`)** — cukup lega agar muka hex `16 mm` (diagonal `18,48 mm`) tidak terlalu sempit namun tetap menutupi rongga kosong di kedua sisi balok kuningan `28,55 mm`, dengan takik lantai bebas rahang (`X = 17,2..39,2 mm`, `Y = 19,0..22,8 mm` & `65,2..69,0 mm`) sehingga sudut dasar tetap solid `4,50 mm`.
* **Keuntungan:** Katup solenoid beserta kedua nepel hex turun vertikal masuk ke ruang `U-slot` saat tutup atas dibuka (dan tetap mudah diakses kunci pas saat tutup atas dilepas), sedangkan saat unit dirakit tertutup penampakan depan-belakang terlihat rapat, rapi, dan terlindung penuh.

#### 2. Tutup Visor Arch Rapat Ber-Rel C-Channel Halus Tanpa Lock & Celah Interlocking `"Ngetrep"`
* Bagian atas masing-masing dinding penutup samping `7,00 mm` (`Z = 22,35 .. 24,35 mm`, `X = 12,4..16,2 mm` & `40,2..44,0 mm`) dibentuk **celah alur horizontal `2,00 × 2,00 mm` (*celah ngetrep*)** yang menyambung mulus dengan saluran vertikal C-channel kanan-kiri (`1,40 mm` bibir luar rata muka + `1,50 mm` bibir dalam bertumpuan `45°`, tetap bebas tabrakan terhadap balok kuningan `Y = 25,45` dan koil `Y ≥ 26,23`).
* Visor depan & belakang pada Tutup Atas diturunkan **`3,45 mm` lebih rapat**: muka luar berhenti di `Z_asm = 24,55 mm` (*reveal seam* `0,20 mm`), menurunkan **lidah `ngetrep` `1,60 mm`** ke dalam celah `Z = 22,35..24,35 mm` (`Z_asm = 22,65 mm`) serta *arch* trapesium `45°` (`24,0 -> 20,4 mm`, puncak rongga `Z_asm = 26,35 mm`, menyisakan jarak aman `~2,56 mm` di atas puncak sudut hex `23,79 mm` dan bebas support), meluncur lewat sepasang **bilah lidah pemandu solid `1,60 mm`** **tanpa kait/jendela lock (*zero lock*)** sebelum dikunci kokoh oleh 4 baut M3 sudut tutup utama.
* Tinggi bodi bawah tetap **`66,5 mm`** dan tutup **`18,5 mm`** (total boks tertutup **`85,0 mm`**, plafon dalam `Z = 82,0 mm`) dengan lantai khusus solenoid diperkuat menjadi **`4,50 mm`** sehingga puncak mur kubah solenoid (`75,5 + 4,5 = 80,0 mm`) tetap menyisakan *headroom* aman **`2,00 mm`**.

#### 3. Penguatan Lantai Solenoid `4,50 mm`, Rel Struktur Menerus Depan–Belakang, Ruang Baut L M5 (`2,0 + 1,5 + 1,5 mm`), & Sekat 3.0 mm
* Ruang boks dibagi dua zona terisolasi (Zona Gas `48,0 mm` berantai **`4,50 mm` solid** vs Zona Elektronik `108,0 mm` berlantai `3,0 mm`) oleh sekat solid **`3,0 mm`** dengan **celah U-slot kabel koil selebar `9,2 mm`** (`Ø 8,5 mm` di `Z = 36,1 mm`), sepasang **rel/plint penahan struktur simetris menerus dari ujung depan ke belakang (`Y = 22..66 mm`, `X = 3..12,8` & `43,6..51 mm`, berundak `45°` setinggi `7,8/12,8 mm` tanpa sekat kotak kecil)** yang menyatukan pelindung kubah bayonet kiri, penguat klep samping, dan pemandu lateral balok kuningan `28,55 mm`, drat `G1/4" (12 mm)` dengan nozle kuningan `Ø 13,5 × 23,1 mm` pada `Z = 14,55 mm`, serta **2 lubang Baut L M5 (`dK 8,5 mm, k 5,0 mm`) diagonal `30,8 mm` (`dY = 23,1 mm`, `dX = 20,37 mm`)** berlubang `Ø 5,40 mm` dan ceruk silindris `Ø 9,40 × 2,00 mm` (menyisakan dinding jepit `2,50 mm` solid pada lantai `4,50 mm`!).

#### 4. Jendela Layar OLED 0.96" GME12864-10 Presisi Drawing & Klem Belakang Snap-Fit (Tanpa Baut & Aman SMD)
* **Dimensi Sesuai Drawing Teknis GME12864-10:** Dikalibrasi tepat untuk modul PCB **`28,80 ± 0,50 × 27,00 ± 0,50 × 1,20 mm`** *(tebal total `2,80 MAX`)*, panel kaca + COF **`26,70 × 19,26 mm`** (simetris di pusat PCB `Y = 0,00 mm`), dan area aktif **`21,74 × 10,86 mm`** (`V.A 23,74 × 12,86 mm`) yang pusatnya bergeser **`+1,90 mm`** menuju tepi 4-pin header (`VCC/GND/SCL/SDA`). Jendela luar **`23,60 × 12,40 mm`** berpusat di `Y = 38,0 mm` (sebaris DHT22 & Encoder, pusat PCB `oled_cy = 36,10 mm`), lengkap dengan ceruk relief kaca `27,30 × 19,90 mm` sedalam **`1,25 mm`** (bibir jendela depan `1,75 mm` agar layar lebih maju), alur *relief* tonjolan solder 4-pin (`13,00 × 3,80 mm`, `2,00 mm` dari tepi atas), dan relief ekor pita flex/FPC bawah (`15,00 × 3,20 mm`) agar PCB rata di plafon tanpa menekan panel kaca.
* **Klem Belakang Snap-Fit Datar Tanpa Lubang Baut ([SIGAS_OLED_Back_Clamp.stl](./Model_STL_3D_Siap_Cetak/SIGAS_OLED_Back_Clamp.stl)):** Mengunci PCB OLED dalam kantong **`29,70 × 27,90 mm`** berketinggian *cradle* **`5,90 mm`** dengan jendela *snap-fit* digeser **`+1,0 mm` lebih tinggi** menjauhi PCB (`Z = ceiling_z - 5,00 .. -3,10 mm`) serta plat penutup **`29,20 × 27,40 × 2,80 mm`** yang **100% datar rata di sisi dalam** (tanpa rel tonjolan penekan), sehingga tetap ngepas menjaga posisi OLED namun menyisakan ruang belakang aman **`~1,30 mm`** agar tidak menekan deretan resistor/kapasitor SMD (`0,5–1,0 mm`) di belakang PCB, lengkap dengan celah kabel `15,0 × 10,0 mm`.
* **Kupon Uji Cepat Sebelum Cetak Penuh ([SIGAS_Test_OLED_Fitment.scad](./Model_STL_3D_Siap_Cetak/SIGAS_Test_OLED_Fitment.scad) / [.stl](./Model_STL_3D_Siap_Cetak/SIGAS_Test_OLED_Fitment.stl)):** Kupon `44 × 45 mm` 1:1 identik rongga & ceruk OLED tutup atas untuk uji cepat fitment fisik GME12864-10 (`~15–20` menit) sebelum mencetak tutup penuh.

#### 5. Tata Letak Baru Tutup Atas V3 (Buzzer Atas; DHT22–OLED–Encoder Sebaris) & Relokasi Port Bodi
* **DHT22 Flush Rata Permukaan Luar Tutup (`X = 72,0, Y = 38,0 mm`):** Potongan tembus penuh **`15,70 × 20,40 mm`** menembus rata ke permukaan luar tutup (`Z = lid_h = 18,50 mm`) sehingga kisi sensor AM2302 (`15,30 × 20,00 × 7,80 mm`) terpasang **sejajar rata (*flush*) tanpa menjorok ke dalam**. Cradle berbentuk U terbuka penuh (hanya dinding kiri, kanan & atas; sisi bawah `-Y` kosongan blong tanpa sekat tepi untuk keleluasaan 4 pin `GPIO 27`), dikunci memakai bahu *shelf* kuping baut di `Z = 12,70 mm` (`dht_front_step = 5,80 mm` + pilot `M2,5/M3` aman di `Z = 17,0 mm`), `4` *snap-nib* `45°` di `Z = 10,15 mm`, serta label *debossed* **`"DHT22"`**.
* **Rotary Encoder Bare EC11 Non-PCB Sebaris OLED & DHT22 (`X = 143,0, Y = 38,0 mm`):** Menggantikan KY-040 ber-PCB menjadi encoder bare (`12,25 × 12,25 mm` jangka sorong) dengan **1 kotakan penahan dalam presisi `12,30 × 12,30 mm`, tinggi `4,00 mm`** (dinding penjepit PCB `ky_pcb_w` dihapus total, plafon dalam datar rata tanpa ceruk lingkaran). Lubang drat `M7` berdiameter **`7,30 mm`** dilengkapi label *debossed* universal **`"CONTROL"`** di atas kenop serta ikon panah putar **`"↺  OK  ↻"`** di bawah kenop (sejajar *baseline* `"DHT22"` di `Y = 23,0 mm`) untuk mendukung pengaturan *timer* sekaligus navigasi antarmuka OLED.
* **Buzzer Sirine Industrial SFM-27 Dipindah ke Atas Tutup (`X = 108,0, Y = 69,5 mm`):** Dipindah ke baris atas (`+Y`) dengan tinggi dinding dalam **`9,50 mm`** (`ID 23,2 mm`), `2` tiang baut kuping sejajar sumbu `±X` berjarak pitch `29,80 mm`, celah jalur kabel `7,0 mm` mengarah `-Y`, kisi akustik `7` lubang (`Ø 6,0 mm` + `6 × Ø 2,8 mm`), dan [SIGAS_Buzzer_Back_Clamp.stl](./Model_STL_3D_Siap_Cetak/SIGAS_Buzzer_Back_Clamp.stl).
* **Relokasi Tombol Override ke Dinding Belakang (`+Y`) & Soket 12V DC ke Dinding Kanan (`+X`):** Tombol logam `12,30 mm` (`"OVERRIDE"`) dipindah ke dinding belakang **`+Y = 88,0 mm`** (`X = 120,0, Z = 45,0 mm`, berjarak `45,0 mm` dari tepi kanan `+X = 165,0 mm` / ujung kiri tampak belakang, berseberangan dinding soket sensor `GX12-3` serta leluasa bebas dari modul RTC DS3231 & soket JST), sedangkan Soket Barel **12V DC `M8×1`** (`8,35 × 7,45 mm`) dipindah ke dinding samping kanan **`+X = 165,0 mm`** (`Y = 44,0, Z = 45,0 mm`, bekas posisi tombol Override lama, bebas di atas terminal hijau).

#### 6. 1 Braket Tunggal Universal Quick-Release (Base `3,50 mm` + Ruang Mengambang `1,50 mm` + Ceruk Baut L M5)
* **Konsolidasi 1 Braket untuk Semua Medan ([SIGAS_Universal_Bracket.stl](./Model_STL_3D_Siap_Cetak/SIGAS_Universal_Bracket.stl)):** Dipakai baik untuk **lantai keramik/marmer** (`4 suction cup Ø 40 mm M4`) maupun **dinding/kayu** (`copot kop & baut suction cup`, lalu sekrup via 4 lubang kuping + 2 lubang countersunk tengah tersembunyi).
* **Arsitektur Baut L M5 Tanpa Tabrak (`2,0 + 1,5 + 1,5 mm`):** Plat dasar braket memiliki ketebalan **`3,50 mm`** dengan **parit ruang mengambang `1,50 mm`** di bawah ruang solenoid (`Z_brk = 3,50 .. 5,00 mm`) serta **2 ceruk silindris `Ø 9,40 mm` sedalam `1,65 mm`** (`1,50 mm + 0,15 mm` toleransi di dalam plat `3,50 mm`, menyisakan alas kedap `1,85 mm`), sedangkan rel tepi kiri & dek zona elektronik menopang boks rata pada elevasi **`5,00 mm`**. Kepala **Baut L M5 (`dK 8,5 mm, k 5,0 mm`)** terbagi tepat `2,0 mm` di dalam boks + `1,5 mm` mengambang + `1,5 mm` ke dalam dasar braket.
* **Lepas-Pasang 1 Detik Tanpa Lubang Tembus & Klep Anti-Patah:** Keempat kuping *suction cup* (`3,50 mm`) disejajarkan **simetris penuh pada pitch `45,0 mm` (`Y = 21,5 / 66,5 mm`)** di sisi kiri-kanan agar keempat kop karet Ø `40 mm` bebas benturan saat ditekan menempel, diperkuat **8 rusuk penguat (*gussets*)** (termasuk 2 rusuk miring sudut kiri yang tertanam bersih di sudut lengkung *cradle* `4,5 mm` dan menjaga jarak aman dari mur *knurling* Ø `13 mm`), menggunakan **4 menara pengepas tirus lurus (`Z = 5..10 mm`, soket kubah kedap `X = 7,8 / 156,5 mm`)** + **2 tuas klep tirus anti-patah** (`2,75 → 2,05 mm` dengan *fillet* pangkal elips `R_y = 4,0 mm`, ujung celah bawah `U-radius R 0,8 mm`, dan tuas tarik jempol siku tegas bertalang `45°` bebas *support*).
* **Pod Satelit MQ-6 Kompak Universal ([SIGAS_Satellite_MQ6_Pod.stl](./Model_STL_3D_Siap_Cetak/SIGAS_Satellite_MQ6_Pod.stl)):** Dikalibrasi kompak pas modul FC-22 `32×22×27 mm` (`40,0 × 55,0 × 36,0 mm`), dilengkapi **1 lubang kabel langsung presisi `Ø 3,50 mm` (bevel tipis `0,45 mm`)** untuk kabel AWG24 isi 3 (`OD 3,45 mm`) ke *Main Box* (+ 2 tiang *S-curve strain relief* celah `~3,97 mm`), **4 tiang tumpuan baut sudut tutup penuh `360°` (`Ø 7,6 mm`, counterbore `Ø 6,0 × 2,6 mm` untuk `4× M3×16 mm`)**, dan **1 *section* kop karet indentik Braket Utama (`4,5 mm` + 2 rusuk segitiga, `offset 13,5 mm`)** untuk *suction cup* Ø `40 mm` M4 yang dapat dicopot & diganti baut/mur M4 maupun skrup dinding.

---

## 5. Parameter Ukuran Final Boks Bodi Utama SIGAS V3.0

| Komponen / Fitur | Ukuran Aktual (mm) | Toleransi & Keterangan |
| :--- | :---: | :--- |
| **Lebar Luar Boks Total ($X$)** | **`165.0 mm`** | Ruang Gas (48 mm) + Sekat (3 mm) + Ruang PCB (108 mm) + Dinding |
| **Kedalaman Luar Boks ($Y$)** | **`88.0 mm` / `50.0 mm` (Zona Gas)** | Bertingkat: Zona PCB `Y=0..88`, Zona Gas Hex-Sejajar `Y=19..69` (balok `37,1 mm` + 2 hex `6,45 mm`; nozle `Ø 13,5 × 23,1 mm`) |
| **Tinggi Bodi Bawah ($Z$)** | **`66.5 mm`** | Lantai solenoid dipertebal **`4.50 mm`** (`2.00 mm` headroom mur kubah); pipi penutup **`2×7.0 mm`** (bukaan hex **`24.0 mm`**) + **`celah ngetrep`** `Z=22.35..24.35` (visor turun `3.45 mm`, arch `26.35 mm`) & rel tanpa lock (`1.4/2.0/1.5 mm`) |
| **Tinggi Tutup Atas ($Z$)** | **`18.5 mm`** | Total tinggi boks tertutup = **`85.0 mm`** (plafon dalam `Z=82,0 mm`, *headroom* aman `2,0 mm` di atas puncak solenoid `80,0 mm`) |
| **Ketebalan Dinding & Lantai** | **`3.0 mm` / `4.5 mm` (Solenoid)** | Dinding luar, sekat tengah (`+ U-slot kabel 9,2 mm` di `Z=36,1 mm`), lantai PCB `3,0 mm`; **lantai zona solenoid `4,50 mm` solid** |
| **Lubang Baut L M5 & Drain Solenoid** | **`Diagonal 30.8 mm (23.1 × 20.37 mm)`** | 2 slot `Ø 5.40 × 6.4 mm` + ceruk silindris **`dK 9.40 × 2.00 mm`** (sisa dinding jepit `2.50 mm`) + 2 drain `Ø 6.5 mm` |
| **Radius Sudut Membulat Luar** | **`R 5.0 mm`** | 4 Tiang baut M3 konsentris sudut bertingkat + pin interlocking |
| **Jendela & Cradle OLED 0.96" (GME12864-10)** | **`23.60 × 12.40 mm`** *(kantong `29.70 × 27.90 mm`, tinggi `5.90 mm`)* | Sesuai drawing PCB `28.80±0.50 × 27.00±0.50` (`2.80 MAX`), center aktif `+1.90 mm` di `Y=38.0` (`oled_cy=36.10`), ceruk kaca `27.30 × 19.90 × 1.25 mm` + relief pin & FPC + *snap-fit* digeser `+1.0 mm` & *back clamp* datar `2.80 mm` **aman SMD & tanpa baut** |
| **Jendela & Dudukan DHT22 (Flush)** | **`15.70 × 20.40 mm`** *(rata luar `Z=18.50`)* | Posisi `(X=72.0, Y=38.0)` sebaris OLED & Encoder, kisi **rata tutup luar** (cradle U terbuka penuh sisi `-Y` kosongan blong), *shelf* `Z=12.70` + *snap* `45°` + teks `"DHT22"` |
| **Kotakan Encoder EC11 Bare (Sebaris)** | **`12.30 × 12.30 × 4.00 mm`** | Posisi `(X=143.0, Y=38.0)`, lubang M7 `Ø 7.30 mm` (plafon dalam datar), label `"CONTROL"` atas & ikon `"↺  OK  ↻"` bawah + kenop rok 3D-print ([SIGAS_Rotary_Knob_15mm.stl](./Model_STL_3D_Siap_Cetak/SIGAS_Rotary_Knob_15mm.stl) / `20mm`, `Ø 19.4 mm`, celah `1.35 mm`) |
| **Lubang Sakelar Override (Belakang +Y)** | **`Dia 12.30 mm (X=120.0, Y=88.0, Z=45.0)`** | Pindah ke sisi berseberangan dinding GX12-3 (`45.0 mm` dari tepi `+X=165.0`, bebas RTC DS3231); puncak *teardrop* $45^\circ$ + chamfer + teks `"OVERRIDE"` |
| **Lubang Soket Aviation Sensor (Depan -Y)** | **`GX12-3 M12 D-Flat (12.35 × 11.45 mm)`** | Posisi `X=88.0, Z=45.0` *(geser +8 mm ke kanan)*, konektor logam 3-pin ulir *Plug-and-Play* kabel sensor gas + teks `"SENSOR"` |
| **Lubang Soket Barel 12V DC (Kanan +X)** | **`M8×1 Double-Flat (8.35 × 7.45 mm)`** | Pindah ke eks lokasi Override lama (`X=165.0, Y=44.0, Z=45.0`), ceruk `Ø 10.5 mm` + teks `"12V DC"` (bebas di atas terminal hijau) |
| **Tiang Spacer M3 PCB Bolong** | **`4 Tiang × 15.0 mm (1.5 cm)`** | Pertinak `9.2 × 7.0 cm`, pitch as-ke-as **`68.00 × 57.80 mm`** (simetris `6.10 mm` tepi atas-bawah, `3.35 mm` tepi potong kiri $\rightarrow$ `X=62.0/130.0`, `Y=15.10/72.90`), lubang PCB `Ø 3.0 mm`, pilot M3 `Ø 2.8 mm` |
| **Dudukan Buzzer Sirine SFM-27 (Atas +Y)** | **`ID 23.20 × Tinggi 9.50 mm`** | Posisi `(X=108.0, Y=69.5)`, dinding dalam tinggi **`9.50 mm`**, 2 tiang baut `±X` pitch `29.80 mm` + celah kabel `7.0 mm` |
| **Kunci Boks–Braket (Quick-Release)** | **`4 Pin Tirus + 2 Tuas Klep`** | 4 soket tirus tertutup (`X=7.8/156.5`, `Y=26..62`) + 2 ceruk klep (`Z=3.5..10.3`) |
| **Braket Universal Tunggal** | **`213.0 x 97.7 x 16.5 mm`** | Plat dasar `3.50 mm` + parit mengambang `1.50 mm` + `2×` ceruk baut L M5 `1.65 mm` (dek tepi/PCB `5.0 mm`), 4 sayap `3.50 mm` simetris (`pitch 45.0 mm`, `Y=21.5/66.5`) + `8` rusuk |
| **Pod Satelit Sensor MQ-6 (Kompak V3.2)** | **`40.0 x 55.0 x 36.0 mm`** | Kalibrasi FC-22 `32×22×27 mm` (`clear bawah 9.4 mm`, *headroom* atas `3.7 mm`), 1 lubang kabel pas **`Ø 3.50 mm`** (AWG24 isi 3 `OD 3.45 mm` + *S-curve* `3.97 mm`), 4 tiang baut tutup `360° Ø 7.6 mm`, 1 kuping `4.5 mm` offset `13.5 mm` + 2 rusuk (*suction cup* Ø `40 mm` / copot $\rightarrow$ mur M4 atau skrup) |
