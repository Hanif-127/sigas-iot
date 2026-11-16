# PANDUAN PENGGUNAAN KONTEKS SIGAS UNTUK AGENT AI / ANTIGRAVITY

> **Halo Agent AI / Rekan Tim!**  
> Folder ini adalah **Master Context Hub** terlengkap untuk proyek **SIGAS (Sistem Integrasi Gas Aman)** — inovasi teknologi IoT & keselamatan LPG dari tim **SMK Telkom Purwokerto** untuk ajang **STEAMPreneur SMK Nasional 2026** / **Road to APICTA 2026**.
> 
> Gunakan folder ini sebagai *single source of truth* (sumber kebenaran tunggal) saat kamu merancang:
> 1. **Pitch Deck Presentation (PPTX / Canva / Figma)**
> 2. **Business Model Canvas (BMC) 9 Blok**
> 3. **Proposal Bisnis & Laporan Teknis**
> 4. **Script Presentasi & Video Demo Product**
> 5. **Tanya-Jawab (Q&A) dengan Juri Investor / Industri**

---

## 📂 Struktur Berkas dalam Folder Ini

```
SIGAS_Konteks_PitchDeck_BMC/
├── 00_BACA_INI_DULU_PANDUAN_AI.md            <-- (File ini) Panduan cepat untuk AI & rekan tim
├── 01_MASTER_KONTEKS_LENGKAP_SIGAS.md         <-- Dokumen utama: Masalah, Solusi, Arsitektur, Pasar & Value
├── 02_PITCH_DECK_SLIDE_BY_SLIDE_CONTENT.md   <-- Konten slide per slide (13 slide standar lomba) siap pakai
├── 03_BUSINESS_MODEL_CANVAS_BMC.md           <-- Penjelasan rinci 9 blok BMC berbasis data lapangan
├── 04_EVOLUSI_DAN_REKAYASA_HARDWARE_SIGAS.md  <-- Kisah evolusi rekayasa: Mengapa & bagaimana hardware berevolusi
├── 05_SPEK_TEKNIS_DAN_BOM_RAB.md             <-- Bill of Materials (BOM), HPP, harga jual, pinout & dimensi
├── 06_MATERI_PITCHDECK_PERMASALAHAN_TIMER_DAN_QA_JURI.md  <-- Analisa masalah (Unattended Cooking), Smart Timer KY-040 & Tameng Ilmiah Q&A Juri
├── 07_ANALISA_BMC_SKALABILITAS_UMKM_KOMPLEKS_DAN_INDUSTRI.md <-- Ekspansi BMC 3-Tier, Dapur MBG, UMKM Olahan Pangan & Skalabilitas Pipa Industri
│
├── Aset_Gambar_Desain_Terbaru/               <-- Render 3D definisi tinggi V3.0 siap disisipkan ke slide
│   ├── 01_SIGAS_Exploded_Assembly_V3.png
│   ├── 02_SIGAS_Top_Lid_Interface_OLED_Buzzer.png
│   ├── 03_SIGAS_Inside_Lid_Cradles_OLED_Buzzer.png
│   ├── 04_SIGAS_Base_Underside_Bayonet_Closed.png
│   ├── 05_SIGAS_Universal_FloorWall_Bracket.png
│   ├── 06_SIGAS_Satellite_MQ6_Pod_DualMount.png
│   ├── 07_Buzzer_SFM27_Technical_Drawing.png
│   ├── 08_SIGAS_Bracket_Bayonet_Klep_Closeup.png
│   ├── 09_SIGAS_HexSejajar_SlideRail_Closeup.png
│   ├── 21_SIGAS_PitchDeck_Render_Exploded_Transparent.png
│   ├── 22_SIGAS_PitchDeck_Render_Internal_PCB_Transparent.png
│   ├── 23_SIGAS_Partition_CableSlot_9.2mm_CloseUp.png
│   ├── 24_SIGAS_Internal_PCB_Realistic_Detail.png
│   ├── 25_SIGAS_MQ6_Pod_Assembled_Transparent.png  (Pod MQ-6 kompak 40x55x36mm, kabel langsung & 1 kop karet)
│   ├── 26_SIGAS_MQ6_Pod_Exploded_Realistic_Transparent.png
│   ├── 27_SIGAS_MQ6_Pod_SuctionWing_Rear_Transparent.png
│   ├── 28_SIGAS_MQ6_Pod_ScrewNut_Option_Transparent.png
│   ├── 29_SIGAS_Cover_Hero_FrontRight_Connected_Transparent.png  (Hero Sampul Utama: Main Box + Pod berjejer & kabel GX12 tersambung)
│   ├── 30_SIGAS_Cover_Hero_WideLineup_Connected_Transparent.png  (Hero Sampul: Sudut sejajar lebar depan)
│   ├── 31_SIGAS_Cover_Hero_FrontLeft_Connected_Transparent.png   (Hero Sampul: Sudut depan-kiri tonjolkan nozle kuningan & kabel)
│   ├── 32_SIGAS_Cover_Hero_LowDramatic_Connected_Transparent.png (Hero Sampul: Sudut rendah dramatis sejajar meja)
│   ├── 33_SIGAS_Photo_TopElevated_CoiledCable_Transparent.png    (Foto Studio Sudut Atas Tinggi + Kabel Tergulung 2 Putaran)
│   ├── 34_SIGAS_Photo_UpperRight_CloseUp_CoiledCable_Transparent.png (Sudut Pojok Atas Kanan + Gulungan Kabel & Strap)
│   ├── 35_SIGAS_Photo_Overhead_FlatLay_CoiledCable_Transparent.png (Sudut Bird's-Eye Flat-Lay Atas + Detail Gulungan Kabel)
│   └── 36_SIGAS_Photo_UpperLeft_Corner_CoiledCable_Transparent.png (Sudut Pojok Atas Kiri + Nozle Kuningan & Kabel Tergulung)
│
├── Model_STL_3D_Siap_Cetak/                  <-- Berkas STL terverifikasi 100% 2-manifold siap 3D print
│   ├── SIGAS_Base_External_Nepel.stl
│   ├── SIGAS_Lid_External_Nepel.stl
│   ├── SIGAS_OLED_Back_Clamp.stl
│   ├── SIGAS_Universal_Bracket.stl           (1 braket tunggal: lantai suction cup / copot kop -> dinding!)
│   ├── SIGAS_Buzzer_Back_Clamp.stl
│   ├── SIGAS_MQ6_Pod_Base.stl
│   ├── SIGAS_MQ6_Pod_Lid.stl
│   ├── SIGAS_Satellite_MQ6_Pod.stl
│   ├── SIGAS_External_Nepel_Enclosure.scad   (Source code parametrik boks & braket universal)
│   └── SIGAS_Satellite_MQ6_Pod.scad          (Source code parametrik pod sensor MQ-6 kompak V3.2)
│
└── Dokumen_Referensi_Lomba/                  <-- PDF laporan evaluasi rekayasa & dokumen produk APICTA
    ├── EVALUASI REKAYASA SISTEM KATUP PENGAMAN LPG.pdf
    ├── Laporan_Evaluasi_Desain_SIGAS_Solenoid.pdf
    ├── SIGAS_Product_Information_APICTA2026.pdf
    └── SIGAS_Customer_Testimonials_APICTA2026.pdf
```

---

## ⚡ Ringkasan Cepat Produk (Cheat Sheet)

| Parameter | Fakta / Data Produk SIGAS |
| :--- | :--- |
| **Nama Inovasi** | **SIGAS** (Sistem Integrasi Gas Aman) |
| **Institusi** | SMK Telkom Purwokerto (Jawa Tengah) |
| **Kompetisi** | STEAMPreneur SMK Nasional 2026 & Seleksi APICTA 2026 |
| **Kategori** | Applied IoT, Hardware Innovation & MSME Safety Technology |
| **Masalah Inti** | 1. **Lupa Mematikan Kompor (*Unattended Cooking* — Penyebab #1 Kebakaran Dapur NFPA >40%):** Rebusan air/kaldu kering (*boil-dry* $>380^\circ\text{C}$) & kegagalan *batch* masak UMKM (selai/dodol/susu/roti gosong).<br>2. **Kebocoran Gas & *Boil-Over Flameout*:** Kebocoran selang/regulator malam hari & api kompor mati tersiram luapan rebusan sementara gas terus mengucur. Sensor biasa hanya berbunyi tanpa memutus gas. |
| **Solusi SIGAS (3-in-1)** | 1. **Interactive Rotary Cooking Timer (KY-040 di Atas + Override di Samping):** Putar durasi masak $\rightarrow$ waktu habis (`00:00`), katup solenoid otomatis memutus gas & mematikan kompor.<br>2. **Autonomous Floor-Level Gas Cutoff ($<0,2\text{ detik}$):** Pod sensor MQ-6 di lantai + katup solenoid kuningan 2W-025-08.<br>3. **RTC DS3231 Night Auto-Lockout & Cloud Flutter:** Kunci otomatis jam tutup toko & pantau multi-unit. |
| **Keunggulan Desain Terkini (V3.0)** | 1. **Dinding Gas Bertingkat Hex-Sejajar & Rel Klik Visor:** Muka dinding depan-belakang ruang gas (`Y = 19..69 mm`) sejajar rata dengan muka luar hex kuningan `16 mm` (balok `37,1 mm` + nozle `Ø 13,5 × 23,1 mm`), dilengkapi zona kunci pas terbuka `38,0 mm` (`360°` leluasa diputar) dan visor tutup ber-rel C-channel dengan klip pegas pengunci.<br>2. **Validasi Dimensi Solenoid 75,5mm & Isolasi Solid 3.0mm:** Sekat pemisah `3.0 mm` + U-notch kabel koil, tinggi total boks `85,0 mm` (`base 66,5 + tutup 18,5 mm`, *headroom* aman `3,5 mm` di atas puncak mur kubah + ring `1 mm` solenoid `75,5 mm`), dan 2 lubang baut solenoid diagonal as-ke-as **`30,8 mm` (`dY = 23,1 mm`, `dX = 20,37 mm`)** *countersunk* rata `Z = 0` untuk house mur `Ø 7,85 mm` (`tinggi balok 19,1/18,1 mm`).<br>3. **1 Braket Tunggal Universal Quick-Release (8-Point Load Sharing):** Satu `SIGAS_Universal_Bracket.stl` berpelat punggung datar solid `5.0 mm` & `8` rusuk sayap untuk **lantai (4 suction cup Ø 40 mm M4)** maupun **dinding/kayu (copot kop baut -> sekrup langsung)**. Mengunci lurus via **4 menara pin tirus tertutup (soket kedap)** + **2 klep klik samping cepat-lepas** dalam 1 detik.<br>4. **Cradle OLED, DHT22 & Buzzer Monolitik:** Dudukan ngetrep tanpa lem untuk OLED 0.96" SSD1306, sensor suhu/kelembaban DHT22, rotary timer KY-040, dan Buzzer Piezo SFM-27 Ø 22.7 mm. |
| **Target Pasar** | 4.5+ Juta UMKM Kuliner Indonesia, Pengelola Sentra Kuliner / Food Court, Kantin Sekolah / Kampus. |
| **Estimasi HPP / Jual** | HPP Grosir ($\ge 50$ unit): **`Rp 298.500`** *(HPP Eceran Ritel: **`Rp 368.000`**)* — Harga Jual: **Rp 450.000** (Klaster B2B) – **Rp 499.000** (Ritel B2C) $\rightarrow$ Margin Kotor Grosir **40,2%** (`Rp 200.500/unit`). |

---

## 🎯 Instruksi Khusus untuk Pembuatan Slide / Pitch Deck
Saat menyusun materi presentasi:
1. **Gunakan Aset Gambar Resmi:** Ambil gambar dari subfolder `Aset_Gambar_Desain_Terbaru/`. Jangan gunakan mockup generic internet; gunakan render 3D asli SIGAS agar terlihat sangat profesional dan meyakinkan di mata juri industri.
2. **Soroti Keunikan Hardware (*Engineering Depth*):** Juri STEAMPreneur sangat menyukai inovasi yang memperhatikan detail rekayasa nyata (misal: ventilasi drain gas, sekat termal, 1 braket tunggal lantai-dinding *quick-release* tanpa melubangi ruang elektronik dengan 4 menara tirus pembagi beban + 8 rusuk penopang, dan sensor satelit *suction* di lantai karena LPG lebih berat dari udara).
3. **Posisikan Bisnis sebagai B2B & B2C:** Jual langsung ke pemilik warung (B2C) dan jual paket multi-unit cluster ke pengelola food court / koperasi pasar (B2B).

*Selamat berkarya! Dokumen pendukung di folder ini siap dieksplorasi secara mendalam.*
