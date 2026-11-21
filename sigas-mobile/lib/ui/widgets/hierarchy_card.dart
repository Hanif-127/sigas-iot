import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../models/kitchen_unit.dart';
import '../../services/language_service.dart';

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
    final lang = LanguageService.instance;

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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lang.t('3 LAPIS PROTEKSI', '3 LAYERS OF PROTECTION'),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.5,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      lang.t('Sistem Keamanan Gas Terpadu', 'Integrated Gas Safety System'),
                      style: const TextStyle(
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
                child: Row(
                  children: [
                    const Icon(Icons.check_circle_rounded, size: 12, color: AppColors.primaryAccent),
                    const SizedBox(width: 4),
                    Text(
                      lang.t('Aktif', 'Active'),
                      style: const TextStyle(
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
            badgeText: lang.t('DARURAT <1 DETIK', 'EMERGENCY <1 SEC'),
            title: lang.t('Pemutusan Otomatis Darurat', 'Emergency Auto Cut-Off'),
            subtitle: lang.t(
              'Sensor gas bocor / panas api ➔ katup langsung menutup.',
              'Gas leak / extreme heat ➔ valve cuts off instantly.',
            ),
            icon: Icons.local_fire_department_rounded,
            iconColor: AppColors.danger,
            isActive: currentState == SystemSafetyState.emergency,
            activeStatusText: lang.t('TERPICU', 'TRIGGERED'),
          ),
          const SizedBox(height: 8),
          _HierarchyLevelCard(
            levelNumber: '2',
            badgeText: 'AUTO-LOCK ${lang.formatClock(closeTime)} & TIMER',
            title: lang.t('Penguncian Jadwal & Timer Masak', 'Schedule Lock & Cooking Timer'),
            subtitle: lang.t(
              'Aliran gas terkunci otomatis sesuai jadwal tutup & timer masak.',
              'Gas locks automatically by schedule & cooking timer.',
            ),
            icon: Icons.lock_clock_rounded,
            iconColor: AppColors.primaryAccent,
            isActive: currentState == SystemSafetyState.scheduled,
            activeStatusText: lang.t('TERKUNCI', 'LOCKED'),
          ),
          const SizedBox(height: 8),
          _HierarchyLevelCard(
            levelNumber: '3',
            badgeText: lang.t('IOT 24 JAM', '24/7 IOT'),
            title: lang.t('Kendali Jarak Jauh', 'Remote Valve Control'),
            subtitle: lang.t('Buka/tutup katup dari smartphone.', 'Open/close valve securely from smartphone.'),
            icon: Icons.cell_tower_rounded,
            iconColor: AppColors.info,
            isActive: currentState == SystemSafetyState.normal,
            activeStatusText: lang.t('SIAGA', 'ARMED'),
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
          color: Colors.transparent,
          width: 0.0,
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
                    if (isActive) ...[
                      const SizedBox(width: 8),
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
