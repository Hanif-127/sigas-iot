import 'package:flutter/material.dart';

/// Palet warna tema SIGAS (Sistem Integrasi Gas Aman)
/// Sesuai panduan desain: Primary Blue (#0B4F9C), Teal Green (#10A88A),
/// Pure White (#FFFFFF), Ice Blue (#F1F6FC), Slate Dark (#1F2937).
class AppColors {
  // Brand Primary (Primary Blue #0B4F9C) - Tombol, header, dan navigasi aktif
  static const Color primary = Color(0xFF0B4F9C);
  static const Color primaryDark = Color(0xFF083C77);
  static const Color primaryDeep = Color(0xFF052750);
  static const Color primaryLight = Color(0xFFD6E4F5);
  static const Color primarySubtle = Color(0xFFE8F1FB);
  static const Color primaryAccent = Color(0xFF1565C0);

  // Aksen Teknologi & Status Aman (Teal Green #10A88A) - Aksen teknologi, status aman, indikator koneksi
  static const Color accent = Color(0xFF10A88A);
  static const Color accentDark = Color(0xFF0D826B);
  static const Color accentLight = Color(0xFFD1F2EC);
  static const Color accentSubtle = Color(0xFFE8F8F5);
  static const Color accentMuted = Color(0xFFA3E4D7);

  // Alert & Emergency (Bahaya / Kebocoran Gas)
  static const Color danger = Color(0xFFDC2626); // Red 600
  static const Color dangerDark = Color(0xFF991B1B); // Red 800
  static const Color dangerLight = Color(0xFFFEE2E2); // Red 100
  static const Color dangerSubtle = Color(0xFFFEF2F2); // Red 50
  static const Color dangerBorder = Color(0xFFFCA5A5); // Red 300

  // Warning (Waspada Rembesan / Suhu Naik)
  static const Color warning = Color(0xFFD97706); // Amber 600
  static const Color warningDark = Color(0xFFB45309); // Amber 700
  static const Color warningLight = Color(0xFFFEF3C7); // Amber 100
  static const Color warningSubtle = Color(0xFFFFFBEB); // Amber 50
  static const Color warningBorder = Color(0xFFFDE68A); // Amber 200

  // Secondary Info
  static const Color info = Color(0xFF0B4F9C);
  static const Color infoLight = Color(0xFFD6E4F5);
  static const Color infoDark = Color(0xFF083C77);

  // Neutral Backgrounds & Cards (Pure White #FFFFFF & Ice Blue #F1F6FC)
  static const Color background = Color(0xFFFFFFFF); // Latar belakang utama
  static const Color surface = Color(0xFFF1F6FC);    // Latar kartu, panel dashboard, area info
  static const Color surfaceSubtle = Color(0xFFE2ECF7);
  static const Color surfaceElevated = Color(0xFFFFFFFF);

  // Border Tanpa Outline Tipis (Hapus outliner tipis agar clean & premium)
  static const Color border = Colors.transparent;
  static const Color borderDark = Colors.transparent;
  static const Color glassBorder = Colors.transparent;

  // Text Typography Colors (Slate Dark #1F2937) - Teks utama, judul, dan label
  static const Color textPrimary = Color(0xFF1F2937);
  static const Color textSecondary = Color(0xFF4B5563);
  static const Color textMuted = Color(0xFF9CA3AF);
  static const Color textWhite = Colors.white;

  // Track & Chart Gradients
  static const Color chartTrack = Color(0xFFE2ECF7);
  static const Color chartLineGreen = Color(0xFF10A88A); // Teal Green
  static const Color chartLineAmber = Color(0xFFF59E0B);
  static const Color chartLineRed = Color(0xFFEF4444);

  // Glass effects (Subtle shadow for depth without needing borders)
  static const Color glass = Color(0x06000000);
  static const Color glassMedium = Color(0x0C000000);
  static const Color glassHighlight = Color(0x12000000);
}
