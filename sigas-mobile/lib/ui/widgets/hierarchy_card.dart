import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../models/kitchen_unit.dart';

/// Widget Kartu 3 Tingkat Perlindungan Otomatis — Dark premium design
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
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.security_rounded,
                  color: AppColors.primaryAccent,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '3 LAPIS PROTEKSI',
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
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.check_circle_rounded, size: 12, color: AppColors.primaryAccent),
                    SizedBox(width: 4),
                    Text(
                      'Aktif',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryAccent,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          _HierarchyLevelCard(
            levelNumber: '1',
            badgeText: 'DARURAT <1 DETIK',
            title: 'Pemutusan Otomatis Darurat',
            subtitle: 'Sensor gas bocor / panas api ➔ katup langsung menutup.',
            icon: Icons.local_fire_department_rounded,
            iconColor: AppColors.danger,
            isActive: currentState == SystemSafetyState.emergency,
            activeStatusText: 'TERPICU',
          ),
          const SizedBox(height: 8),
          _HierarchyLevelCard(
            levelNumber: '2',
            badgeText: 'AUTO-LOCK $closeTime',
            title: 'Penguncian Jam Tutup',
            subtitle: 'Katup terkunci otomatis via RTC DS3231.',
            icon: Icons.lock_clock_rounded,
            iconColor: AppColors.primaryAccent,
            isActive: currentState == SystemSafetyState.scheduled,
            activeStatusText: 'TERKUNCI',
          ),
          const SizedBox(height: 8),
          _HierarchyLevelCard(
            levelNumber: '3',
            badgeText: 'IOT 24 JAM',
            title: 'Kendali Jarak Jauh',
            subtitle: 'Buka/tutup katup dari smartphone.',
            icon: Icons.cell_tower_rounded,
            iconColor: AppColors.info,
            isActive: currentState == SystemSafetyState.normal,
            activeStatusText: 'SIAGA',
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
  final bool isActive;
  final String activeStatusText;

  const _HierarchyLevelCard({
    required this.levelNumber,
    required this.badgeText,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.isActive,
    required this.activeStatusText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isActive
            ? iconColor.withValues(alpha: 0.08)
            : AppColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isActive ? iconColor.withValues(alpha: 0.25) : AppColors.border,
          width: isActive ? 1.2 : 0.8,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    if (isActive)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: iconColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          activeStatusText,
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                            color: iconColor,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: AppColors.textSecondary,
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
