import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../models/kitchen_unit.dart';

/// Widget Kartu Panduan 3 Tingkat Perlindungan Otomatis
/// Didesain profesional, kaya ikonografi teknis, bebas kesan generic AI.
class HierarchyCard extends StatelessWidget {
  final SystemSafetyState currentState;
  final String closeTime;

  const HierarchyCard({
    super.key,
    required this.currentState,
    this.closeTime = '21:00',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Card
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: AppColors.primarySubtle,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFA7F3D0)),
                    ),
                    child: const Icon(
                      Icons.security_rounded,
                      color: AppColors.primary,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '3 LAPIS PROTEKSI OTOMATIS',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.5,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        'Sistem Keamanan Gas Terpadu',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.check_circle_rounded, size: 12, color: AppColors.primaryDark),
                    SizedBox(width: 4),
                    Text(
                      'Tersinkron',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Lapis 1: Pemutusan Darurat Saat Gas Bocor / Api Panas
          _HierarchyLevelCard(
            levelNumber: '1',
            badgeText: 'DARURAT <1 DETIK',
            title: 'Pemutusan Otomatis Saat Darurat',
            subtitle: 'Sensor mendeteksi gas bocor atau panas api ekstrem ➔ katup solenoid langsung menutup aliran seketika.',
            icon: Icons.local_fire_department_rounded,
            iconColor: AppColors.danger,
            iconBg: AppColors.dangerLight,
            isActive: currentState == SystemSafetyState.emergency,
            activeStatusText: 'TERPICU DARURAT',
          ),

          const SizedBox(height: 10),

          // Lapis 2: Penguncian Jam Tutup Toko (RTC DS3231)
          _HierarchyLevelCard(
            levelNumber: '2',
            badgeText: 'AUTO-LOCK • $closeTime',
            title: 'Penguncian Jam Tutup Toko',
            subtitle: 'Katup otomatis terkunci secara terjadwal via RTC DS3231 agar kompor aman ditinggal malam hari.',
            icon: Icons.lock_clock_rounded,
            iconColor: AppColors.primaryDark,
            iconBg: AppColors.primarySubtle,
            isActive: currentState == SystemSafetyState.scheduled,
            activeStatusText: 'SEDANG TERKUNCI',
          ),

          const SizedBox(height: 10),

          // Lapis 3: Sakelar Jarak Jauh IoT
          _HierarchyLevelCard(
            levelNumber: '3',
            badgeText: 'KENDALI IOT • 24 JAM',
            title: 'Kendali Sakelar Jarak Jauh',
            subtitle: 'Buka atau tutup aliran katup gas langsung dari smartphone saat jam kerja dari mana saja.',
            icon: Icons.cell_tower_rounded,
            iconColor: AppColors.primary,
            iconBg: AppColors.primaryLight,
            isActive: currentState == SystemSafetyState.normal,
            activeStatusText: 'SIAGA AKTIF',
          ),
        ],
      ),
    );
  }
}

class _HierarchyLevelCard extends StatelessWidget {
  final String levelNumber;
  final String badgeText;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final bool isActive;
  final String activeStatusText;

  const _HierarchyLevelCard({
    required this.levelNumber,
    required this.badgeText,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.isActive,
    required this.activeStatusText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isActive ? AppColors.surface : AppColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isActive ? iconColor : AppColors.border,
          width: isActive ? 1.6 : 1.0,
        ),
        boxShadow: isActive
            ? [
                BoxShadow(
                  color: iconColor.withOpacity(0.08),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ]
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon Avatar
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isActive ? iconColor.withOpacity(0.3) : Colors.transparent,
              ),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 12),

          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: iconBg,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'Lapis $levelNumber • $badgeText',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          color: iconColor,
                        ),
                      ),
                    ),
                    if (isActive)
                      Row(
                        children: [
                          Icon(Icons.circle, size: 6, color: iconColor),
                          const SizedBox(width: 4),
                          Text(
                            activeStatusText,
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w900,
                              color: iconColor,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
