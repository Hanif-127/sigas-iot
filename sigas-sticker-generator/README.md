# SIGAS - QR Code & Pairing PIN Sticker Generator (Web App)

Aplikasi Web mandiri untuk men-generate dan mencetak stiker label fisik perangkat **SIGAS (Smart IoT Gas Safety Controller)**. Dilengkapi dengan **QR Code pairing**, teks **Device ID** tebal, dan **Pairing PIN (6 Digit)**, serta instruksi darurat konfigurasi Access Point ESP32.

---

## 📁 Struktur Direktori
Folder ini berada sejajar dengan `sigas-esp32` dan `sigas-mobile`:
```
c:\Users\HP\Documents\Lomba\sigas-stempreneur\
├── sigas-esp32/              # Firmware ESP32 PlatformIO
├── sigas-mobile/             # Aplikasi Mobile Flutter
└── sigas-sticker-generator/  # [BARU] Web Sticker Generator
    ├── index.html            # Antarmuka web utama
    ├── style.css             # Styling modern & optimasi cetak (300 DPI)
    ├── script.js             # Generator QR & batch logic
    ├── qrcode.min.js         # Library offline QR code
    ├── html2canvas.min.js    # Library offline ekspor PNG resolusi tinggi
    ├── sigas_logo.png        # Logo resmi SIGAS
    ├── server.py             # Runner Python local web server
    ├── run.bat               # Shortcut 1-klik untuk Windows
    └── README.md             # Dokumentasi
```

---

## 🚀 Cara Menjalankan

### Cara 1: Menggunakan Runner (Direkomendasikan)
- **Windows**: Klik ganda file `run.bat`
- **Terminal**:
  ```bash
  cd sigas-sticker-generator
  python server.py
  ```
Browser akan otomatis terbuka mengarah ke `http://localhost:8080/index.html`.

### Cara 2: Buka Langsung (Tanpa Server / Offline 100%)
- Cukup klik ganda file `index.html` menggunakan browser Google Chrome / Edge / Firefox. Seluruh aset dan library bekerja secara offline.

---

## 🖨️ Fitur Utama
1. **QR Code Pairing Kompatibel**:
   - Menghasilkan QR code berformat JSON `{"device_id":"U-01","pin":"123456"}` atau Delimited `SIGAS:U-01:123456`.
   - Terintegrasi langsung dengan kamera scanner di aplikasi `sigas-mobile` (langsung auto-pairing tanpa perlu ketik ulang PIN).
2. **Kustomisasi Lengkap**:
   - Device ID (contoh: `U-01`, `U-02`, dst.)
   - Pairing PIN 6 Digit (dengan tombol Acak PIN)
   - Alias / Nama Unit Kompor & Lokasi
   - Tipe Tabung (LPG 3 Kg, Bright Gas 5.5 Kg, 12 Kg, 50 Kg)
   - Info WiFi AP Darurat: `SIGAS-Setup` / `sigas123` (Tahan tombol GPIO 4 selama 10 detik).
3. **Pilihan Tema & Ukuran**:
   - **Industrial White** (Kontras tinggi, hemat tinta, hasil cetak tajam)
   - **Safety Hazard Alert** (Garis kuning-hitam khas alat keselamatan gas)
   - **Dark Metallic** (Tampilan pameran/digital)
   - Ukuran Kotak (65x65mm), Badge Horizontal (85x50mm), atau Mini (50x50mm).
4. **Mode Batch Grid (Lembar A4)**:
   - Generate hingga 12 stiker berurutan sekaligus (misal `U-01` s/d `U-08`) dalam 1 lembar kertas A4 siap potong.
5. **Ekspor & Cetak**:
   - **Cetak Langsung (Print / PDF)**: Menggunakan layout CSS `@media print` presisi tanpa terpotong.
   - **Download PNG High-Res**: Menghasilkan gambar PNG 3x (300 DPI) siap kirim ke percetakan stiker vinyl/kromo.
