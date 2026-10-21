import 'package:flutter/material.dart';

/// Data Model 5 Pilar STEAM untuk SIGAS
class SteamPillar {
  final String title;
  final String subtitle;
  final String description;
  final IconData icon;
  final Color color;
  final List<String> bulletPoints;

  const SteamPillar({
    required this.title,
    required this.subtitle,
    required this.description,
    required this.icon,
    required this.color,
    required this.bulletPoints,
  });

  static List<SteamPillar> getPillars() {
    return const [
      SteamPillar(
        title: 'SCIENCE (Sains)',
        subtitle: 'Karakteristik Fisik Gas LPG & Reaksi Kimia Sensor SnO₂',
        description:
            'Prinsip fisika-kimia fluida gas LPG dengan berat uap relatif 1,45–2,00 kali udara menyebabkan gas terkonsentrasi di bagian rendah atau kolong meja kompor. Sensor MQ-6 memanfaatkan pelepasan elektron pada permukaan semikonduktor Tin Dioxide (SnO₂) saat molekul propana dan butana teradsorpsi, menurunkan hambatan listrik sebanding dengan konsentrasi PPM.',
        icon: Icons.science_outlined,
        color: Color(0xFF059669),
        bulletPoints: [
          'Massa jenis uap LPG (1,45 - 2,00x udara) menentukan penempatan sensor di area bawah',
          'Lapisan sensitif SnO₂ MQ-6 merespons gas hidrokarbon spesifik LPG',
          'Termodinamika ruang dapur mengukur fluktuasi suhu dan kelembapan lingkungan',
        ],
      ),
      SteamPillar(
        title: 'TECHNOLOGY (Teknologi)',
        subtitle: 'Sistem Tertanam ESP32, RTC DS3231, & Firebase Realtime',
        description:
            'Mikrokontroler ESP32 DevKit memproses logika pembacaan ADC sensor dan mengeksekusi kendali aktuator secara desentralisasi. Menggunakan RTC DS3231 berpresisi tinggi (±2 ppm) untuk penjadwalan mandiri saat offline, serta sinkronisasi awan berbasis Firebase Realtime Database dan Flutter Android Mobile.',
        icon: Icons.memory_outlined,
        color: Color(0xFF0284C7),
        bulletPoints: [
          'ESP32 Dual-Core membaca ADC sensor, menghitung moving average, dan memicu PWM servo',
          'RTC DS3231 mandiri menjaga akurasi jadwal buka-tutup tanpa internet (penyimpangan <1 mnt/tahun)',
          'Firebase Realtime Database menyinkronkan status unit & riwayat dengan latensi <100ms',
          'Flutter Material 3 menyediakan antarmuka pengguna responsif dan intuitif bagi UMKM',
        ],
      ),
      SteamPillar(
        title: 'ENGINEERING (Rekayasa)',
        subtitle: 'Mekanisme Plug-on Non-Invasif & Failsafe Logic',
        description:
            'Rekayasa mekanik dudukan 3D print custom mengadopsi prinsip plug-on langsung ke bagian luar tuas regulator kompor tanpa memotong selang gas atau menambah sambungan pipa. Memanfaatkan motor servo TD8120MG berkekuatan torsi 20 kg·cm untuk memutar tuas 90° dalam waktu <0,4 detik, dengan jaminan pemulihan manual 100% tanpa alat.',
        icon: Icons.precision_manufacturing_outlined,
        color: Color(0xFF7C3AED),
        bulletPoints: [
          'Pemasangan plug-on non-invasif tidak mengubah struktur instalasi gas standar SNI',
          'Servo metal gear TD8120MG 20 kg·cm memberikan torsi aman melampaui hambatan tuas regulator',
          'Mekanisme pengait mudah dilepas dengan tangan tanpa perkakas (100% manual recovery)',
          'Logika hirarki 3 lapis keamanan: Darurat (Level 1) > Jadwal (Level 2) > Manual (Level 3)',
        ],
      ),
      SteamPillar(
        title: 'ARTS (Seni & Desain)',
        subtitle: 'Ergonomi UI/UX & Bahasa Warna Psikologis Keselamatan',
        description:
            'Penerapan seni visual pada antarmuka aplikasi mobile dan bentuk fisik casing. Menggunakan kode warna psikologis keselamatan berstandar industri (Hijau Aman, Kuning Waspada, Merah Bahaya), gauge melengkung 270 derajat yang mudah dibaca sepintas oleh pedagang, serta konfirmasi tindakan berisiko tinggi untuk mencegah kesalahan operasional.',
        icon: Icons.palette_outlined,
        color: Color(0xFFD97706),
        bulletPoints: [
          'Visual gauge 270° dengan kontras tinggi memberikan feedback instan bagi operator dapur',
          'Tipografi modern dan hierarki visual yang ramah bagi pengguna awam (non-teknis)',
          'Dialog konfirmasi interaktif dengan pesan pencegahan salah sentuh',
          'Bentuk casing 3D print membulat, minim sudut tajam, serta tahan cipratan minyak',
        ],
      ),
      SteamPillar(
        title: 'MATHEMATICS (Matematika)',
        subtitle: 'Algoritma Moving Average, Ambang Batas, & Analisis HPP/BEP',
        description:
            'Aplikasi matematika numerik dalam filtering sinyal sensor menggunakan rata-rata bergerak (moving average) dan persistensi 5 detik untuk menolak noise uap masakan. Analisis finansial kontekstual mencakup perhitungan HPP minimum Rp549.780, margin kontribusi 35,3%, dan titik impas (BEP) 2 unit peralatan.',
        icon: Icons.calculate_outlined,
        color: Color(0xFFDC2626),
        bulletPoints: [
          'Algoritma moving average n=10 menghaluskan fluktuasi pembacaan ADC',
          'Penetapan ambang tindakan 1.000 PPM setara 5% LEL (Lower Explosive Limit) propana',
          'HPP Komponen: Rp549.780 | Harga Jual: Rp850.000 | Margin Kontribusi: Rp300.220 / unit',
          'BEP Unit = Investasi Alat (Rp458.500) ÷ Margin (Rp300.220) = 1,53 (dibulatkan 2 Unit)',
          'Rasio biaya proteksi SIGAS hanya 6,8% dari total estimasi kerugian aset Rp12,5 Juta',
        ],
      ),
    ];
  }
}
