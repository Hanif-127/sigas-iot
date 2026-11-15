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

## 4. Fase 3 (Final V3): Rekayasa Masterpiece Boks Sumbu Y dengan External Nepel

Melihat semua kendala di atas, kami merombak total arsitektur fisik boks menjadi **SIGAS V3.0 (Sistem External Nepel Sumbu Y)** yang sekarang menjadi standar final:

```mermaid
flowchart LR
    subgraph Dinding Luar Boks
        POCKET_IN["Saku Menjorok Depan\n(Gas IN dari Tabung)"]
        POCKET_OUT["Saku Menjorok Belakang\n(Gas OUT ke Kompor)"]
    end
    
    subgraph Ruang Kiri Boks [Zona Gas & Katup]
        SOL["Katup Solenoid 2W-025-08\n(Balok Kuningan Padat)"]
        DRAIN["Ventilasi Drain Bawah\n(Lubang Buang Kondensasi)"]
        GRILL_TOP["Kisi Pendingin Atas\n(Konveksi Panas Koil 41.8mm)"]
    end
    
    subgraph Sekat Pemisah
        BULKHEAD["Firewall Bulkhead 3.0 mm\n(Isolasi Suhu & Percikan Api)"]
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

### Rincian 6 Inovasi Kunci pada Desain Final V3:

#### 1. Saku Menjorok ke Luar (*Recessed External Nepel Bay*)
* Dinding boks di sisi depan ($-Y$) dan belakang ($+Y$) dicekungkan ke dalam sedalam `15.0 mm` dengan lebar saku `26.0 mm`.
* **Keuntungan:** Leher nepel heksagonal 16 mm kini berada di luar rongga boks. Kunci pas mekanik dapat berputar leluasa $360^\circ$ untuk mengencangkan nepel dengan torsi penuh.
* Klem selang dan nepel gas berada di luar ruangan boks. Jika ada kebocoran sambungan selang, gas langsung terbuang ke udara bebas dan **mustahil terperangkap di dalam boks elektronik**.

#### 2. Sekat Pemisah Solid 3.0 mm (*Firewall Bulkhead*)
* Ruang boks dibagi menjadi dua zona terisolasi: Zona Gas Kiri (lebar bersih `48.0 mm`) dan Zona Elektronik Kanan (lebar bersih `108.0 mm`).
* Dibatasi oleh sekat pemisah solid setebal **`3.0 mm`**.
* Koil solenoid yang panas ($55^\circ\text{C}$) ditempatkan di bawah kisi konveksi udara terbuka, sedangkan ruang elektronik tetap sejuk dan stabil di suhu ruang ($30 - 32^\circ\text{C}$).

#### 3. Jendela Layar OLED 0.96" Flush & Klem Belakang Snap-Fit (Bebas Lem)
* **Jendela Tembus Penuh:** Bukaan kaca OLED berukuran presisi **`27.00 mm x 15.55 mm`** menembus rata (*flush*) tanpa saku menjorok yang menimbun debu minyak.
* **Tumpuan Monolitik Depan:** Di sekeliling bukaan jendela bagian dalam, terdapat bibir penahan selebar `6.22 mm` yang menahan kaca OLED agar mustahil jatuh atau terdorong ke luar.
* **Klem Tutup Belakang ([SIGAS_OLED_Back_Clamp.stl](file:///C:/Users/HP/Documents/Lomba/Stempreneur/PengalihanSelenoid/SIGAS_OLED_Back_Clamp.stl)):** Mengunci PCB OLED dari belakang menggunakan sepasang kancing snap-fit samping, dilengkapi jendela celah kabel `15.0 x 10.0 mm` untuk kepala kabel DuPont 4-pin (VCC, GND, SCL, SDA). Pemasangan OLED kini 100% rapi dan dapat dibongkar-pasang dalam 5 detik tanpa perekat/lem tembak.

#### 4. Tombol Push Button 12.30 mm & Label "RESET / MUTE"
* Diameter lubang tombol sakelar disesuaikan menjadi tepat **`12.30 mm`** dengan chamfer bibir luar `15.80 mm` untuk tombol stainless industrial anti-air.
* Label debossed diperbarui menjadi teks informatif **`"RESET / MUTE"`** yang mencerminkan fungsi ganda tombol: membisukan sirine saat darurat dan me-reset sistem setelah gas aman.

#### 5. Casing Dudukan Buzzer Sirine Industrial SFM-27 (Ø 22.7 mm)
* Menyesuaikan dengan buzzer piezo industrial berdaya dengar tinggi ($>95\text{ dB}$):
  * **Kerah Selongsong Ngetrep:** Selongsong silinder terintegrasi berdiameter dalam `23.2 mm` dan tinggi `6.5 mm` pada plafon dalam tutup. Buzzer langsung duduk pas (*press-fit / ngetrep*).
  * **2 Tiang Baut Kuping:** Jarak bentang lubang baut `29.8 mm` dengan lubang pilot baut M2.5.
  * **Celah Kabel Merah-Hitam:** Bukaan samping selebar `7.0 mm` ke arah PCB.
  * **Kisi Akustik Plafon:** Lubang suara pusat `6.0 mm` dikelilingi 6 lubang konsentris `2.8 mm`.
  * **Klem Belakang Terpisah:** Disertakan file [SIGAS_Buzzer_Back_Clamp.stl](file:///C:/Users/HP/Documents/Lomba/Stempreneur/PengalihanSelenoid/SIGAS_Buzzer_Back_Clamp.stl) untuk opsi penguncian baut ganda.

#### 6. Braket Dinding Heavy-Duty Slider dengan 4 Mur Tanam
* **Menghapus Cacat Geometri Balok Bertangga:** Balok pemotong melintang yang sebelumnya membuat rel bertangga aneh telah dihapus bersih. Rel jantan sekarang lurus, kokoh, dan mulus sepanjang `72.0 mm`.
* **Ketebalan Diperkokoh:** Ketebalan rel boks ditingkatkan menjadi **`5.0 mm`** dan balok rel braket menjadi **`10.0 mm`** solid (tidak tipis lagi).
* **Corong Pemandu Masuk (*Funnel Lead-In*):** Mulut atas rel melebar $+2.5\text{ mm}$ sehingga boks langsung meluncur mulus saat dipasang dari atas (*smooth drop-in slide*).
* **Sistem 4 Mur Tanam Segi Enam M4:** Di kedua rel braket tertanam 4 kantong mur heksagonal M4 (`AF 7.2 mm`, kedalaman `3.8 mm`). Begitu boks meluncur mentok ke bibir penahan bawah setebal 8.0 mm, 4 lubang counterbore pada boks langsung sejajar 1:1 dengan 4 mur di braket. Pengguna tinggal memasang 4 baut M4 untuk mengunci boks secara kaku (*rock-solid*).

---

## 5. Parameter Ukuran Final Boks Bodi Utama SIGAS V3

| Komponen / Fitur | Ukuran Aktual (mm) | Toleransi & Keterangan |
| :--- | :---: | :--- |
| **Lebar Luar Boks Total ($X$)** | **`165.0 mm`** | Ruang Gas (48 mm) + Sekat (3 mm) + Ruang PCB (108 mm) + Dinding |
| **Kedalaman Luar Boks ($Y$)** | **`88.0 mm`** | Searah sumbu nepel selang gas depan-belakang |
| **Tinggi Bodi Bawah ($Z$)** | **`44.0 mm`** | Menampung balok kuningan solenoid & PCB bolong |
| **Tinggi Tutup Atas ($Z$)** | **`16.0 mm`** | Total tinggi boks tertutup = **`60.0 mm`** |
| **Ketebalan Seluruh Dinding** | **`3.0 mm`** | Dinding luar, lantai, sekat tengah, dan plafon seragam 3.0 mm |
| **Radius Sudut Membulat Luar** | **`R 5.0 mm`** | 4 Tiang baut M3 konsentris sempurna di sudut dalam |
| **Jendela Layar OLED 0.96"** | **`27.00 x 15.55 mm`** | Through-cut lurus tembus rata tanpa selaput sisa |
| **Lubang Sakelar Push Button** | **`Dia 12.30 mm`** | Dilengkapi chamfer luar `15.80 mm` untuk tombol flush |
| **Dudukan Buzzer Sirine SFM-27** | **`Dia Dalam 23.20 mm`** | 2 Tiang baut kuping pitch `29.80 mm` + celah kabel `7.0 mm` |
| **Braket Dinding Heavy-Duty** | **`120.0 x 80.0 x 10.0 mm`** | Plat 4.0 mm + 4 kantong mur M4 AF `7.2 mm` + funnel chamfer |
| **Rel Slider Dovetail Bawah** | **`72.0 x 22.0 x 5.0 mm`** | Kemiringan $60^\circ$ anti-goyang, lead-in chamfer $45^\circ$ |
