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
│
├── Aset_Gambar_Desain_Terbaru/               <-- Render 3D definisi tinggi terbaru siap disisipkan ke slide
│   ├── 01_SIGAS_Exploded_Assembly_Complete.png
│   ├── 02_SIGAS_Top_Lid_Interface_OLED_Buzzer.png
│   ├── 03_SIGAS_Inside_Lid_Cradles_OLED_Buzzer.png
│   ├── 04_SIGAS_Base_Underside_Rails_4Nut_System.png
│   ├── 05_SIGAS_Wall_Mount_Bracket_HeavyDuty.png
│   ├── 06_SIGAS_Satellite_MQ6_Gas_Pod.png
│   └── 07_Buzzer_SFM27_Technical_Drawing.png
│
├── Model_STL_3D_Siap_Cetak/                  <-- Berkas STL terverifikasi 100% 2-manifold siap 3D print
│   ├── SIGAS_Base_External_Nepel.stl
│   ├── SIGAS_Lid_External_Nepel.stl
│   ├── SIGAS_OLED_Back_Clamp.stl
│   ├── SIGAS_Wall_Bracket.stl
│   ├── SIGAS_Buzzer_Back_Clamp.stl
│   ├── SIGAS_Satellite_MQ6_Pod.stl
│   └── SIGAS_External_Nepel_Enclosure.scad  (Source code parametrik OpenSCAD)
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
| **Masalah Inti** | Kebakaran kios UMKM kuliner akibat kebocoran gas LPG 3 kg di malam hari saat kios tutup dan regulator tetap bertekanan. Sensor konvensional hanya bunyi alarm tanpa memutus gas secara fisik. |
| **Solusi SIGAS** | Sistem katup pemutus otomatis berbasis solenoid kuningan industrial + pod sensor satelit gantung di lantai + dashboard pemantau mobile Flutter & cloud Firebase. Waktu respon cut-off $< 1.2\text{ detik}$. |
| **Keunggulan Desain Terkini** | 1. **External Nepel Sumbu Y:** Cekungan nepel di luar boks, aman dari kebocoran gas di dalam casing & mudah dikunci kunci pas 16mm.<br>2. **Sekat Isolasi Solid 3.0mm:** Memisahkan panas solenoid ($55^\circ\text{C}$) dari PCB/ESP32.<br>3. **Braket Dinding Heavy-Duty Slider 4 Mur:** Rel geser 10mm dengan 4 kantong mur M4 tanam untuk penguncian rigid di dinding.<br>4. **Cradle OLED & Buzzer Monolitik:** Dudukan ngetrep tanpa lem untuk OLED 0.96" SSD1306 dan Buzzer Piezo SFM-27 Ø 22.7 mm. |
| **Target Pasar** | 4.5+ Juta UMKM Kuliner Indonesia, Pengelola Sentra Kuliner / Food Court, Kantin Sekolah / Kampus. |
| **Estimasi HPP / Jual** | HPP Manufaktur: $\approx \text{Rp } 275.000$ — Harga Jual: $\text{Rp } 450.000$ - $\text{Rp } 499.000$ (Margin kotor $40-45\%$). |

---

## 🎯 Instruksi Khusus untuk Pembuatan Slide / Pitch Deck
Saat menyusun materi presentasi:
1. **Gunakan Aset Gambar Resmi:** Ambil gambar dari subfolder `Aset_Gambar_Desain_Terbaru/`. Jangan gunakan mockup generic internet; gunakan render 3D asli SIGAS agar terlihat sangat profesional dan meyakinkan di mata juri industri.
2. **Soroti Keunikan Hardware (*Engineering Depth*):** Juri STEAMPreneur sangat menyukai inovasi yang memperhatikan detail rekayasa nyata (misal: ventilasi drain gas, sekat termal, rel slider dengan mur tanam, dan sensor satelit gantung di lantai karena LPG lebih berat dari udara).
3. **Posisikan Bisnis sebagai B2B & B2C:** Jual langsung ke pemilik warung (B2C) dan jual paket multi-unit cluster ke pengelola food court / koperasi pasar (B2B).

*Selamat berkarya! Dokumen pendukung di folder ini siap dieksplorasi secara mendalam.*
