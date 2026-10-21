import 'package:flutter/material.dart';

/// Palet warna tema SIGAS (Sistem Integrasi Gas Aman)
/// Light Mode dengan aksen Emerald + Biru, dan opsi Dark Mode.
class AppColors {
  // Brand Primary (Emerald / Hijau Keselamatan)
  static const Color primary = Color(0xFF059669); // Emerald 600
  static const Color primaryDark = Color(0xFF047857); // Emerald 700
  static const Color primaryDeep = Color(0xFF064E3B); // Emerald 900
  static const Color primaryLight = Color(0xFFD1FAE5); // Emerald 100
  static const Color primarySubtle = Color(0xFFECFDF5); // Emerald 50
  static const Color primaryAccent = Color(0xFF10B981); // Emerald 500

  // Aksen Biru (Smart IoT / Tech Feel)
  static const Color accent = Color(0xFF2563EB); // Blue 600
  static const Color accentDark = Color(0xFF1D4ED8); // Blue 700
  static const Color accentLight = Color(0xFFDBEAFE); // Blue 100
  static const Color accentSubtle = Color(0xFFEFF6FF); // Blue 50
  static const Color accentMuted = Color(0xFF93C5FD); // Blue 300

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

  // Secondary Info (Biru Suhu / Kelembapan)
  static const Color info = Color(0xFF0284C7); // Sky 600
  static const Color infoLight = Color(0xFFE0F2FE); // Sky 100
  static const Color infoDark = Color(0xFF0369A1); // Sky 700

  // Neutral Backgrounds & Cards
  static const Color background = Color(0xFFF8FAFC); // Slate 50
  static const Color surface = Colors.white;
  static const Color surfaceSubtle = Color(0xFFF1F5F9); // Slate 100
  static const Color surfaceElevated = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE2E8F0); // Slate 200
  static const Color borderDark = Color(0xFFCBD5E1); // Slate 300

  // Text Typography Colors
  static const Color textPrimary = Color(0xFF0F172A); // Slate 900
  static const Color textSecondary = Color(0xFF475569); // Slate 600
  static const Color textMuted = Color(0xFF94A3B8); // Slate 400
  static const Color textWhite = Colors.white;

  // Track & Chart Gradients
  static const Color chartTrack = Color(0xFFE2E8F0);
  static const Color chartLineGreen = Color(0xFF10B981);
  static const Color chartLineAmber = Color(0xFFF59E0B);
  static const Color chartLineRed = Color(0xFFEF4444);

  // Glass effects (for cards with depth)
  static const Color glass = Color(0x08000000);       // subtle shadow
  static const Color glassMedium = Color(0x0F000000);
  static const Color glassBorder = Color(0xFFE2E8F0);  // same as border for light
  static const Color glassHighlight = Color(0x18000000);
}
