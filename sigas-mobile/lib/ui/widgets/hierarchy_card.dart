import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../models/kitchen_unit.dart';

/// Widget Kartu Panduan 3 Tingkat Perlindungan Otomatis (Proposal Halaman 2 & 10)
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
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.shield_outlined,
                  color: AppColors.primaryDark,
                  size: 18,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                '3 TINGKAT PERLINDUNGAN OTOMATIS',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                  color: AppColors.primaryDark,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Tingkat 1: Darurat Kebocoran
          _HierarchyItem(
            levelNumber: '1',
            levelColor: AppColors.danger,
            levelBg: AppColors.dangerLight,
            title: 'Pemutusan Otomatis Saat Darurat',
            subtitle: 'Gas bocor / suhu api panas ➔ langsung padamkan aliran <1 detik',
            isActive: currentState == SystemSafetyState.emergency,
          ),

          const SizedBox(height: 10),

          // Tingkat 2: Jadwal Jam Operasional
          _HierarchyItem(
            levelNumber: '2',
            levelColor: const Color(0xFF7C3AED),
            levelBg: const Color(0xFFEDE9FE),
            title: 'Penguncian Otomatis Jam Tutup Toko',
            subtitle: 'Pukul $closeTime ➔ otomatis terkunci via RTC DS3231 agar aman ditinggal malam',
            isActive: currentState == SystemSafetyState.scheduled,
          ),

          const SizedBox(height: 10),

          // Tingkat 3: Kendali Sakelar Manual Jarak Jauh
          _HierarchyItem(
            levelNumber: '3',
            levelColor: AppColors.primary,
            levelBg: AppColors.primaryLight,
            title: 'Kendali Sakelar Jarak Jauh',
            subtitle: 'Buka / tutup katup gas langsung dari smartphone saat jam kerja',
            isActive: currentState == SystemSafetyState.normal,
          ),
        ],
      ),
    );
  }
}

class _HierarchyItem extends StatelessWidget {
  final String levelNumber;
  final Color levelColor;
  final Color levelBg;
  final String title;
  final String subtitle;
  final bool isActive;

  const _HierarchyItem({
    required this.levelNumber,
    required this.levelColor,
    required this.levelBg,
    required this.title,
    required this.subtitle,
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isActive ? levelBg.withOpacity(0.5) : AppColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isActive ? levelColor : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: levelColor,
            ),
            child: Text(
              levelNumber,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: isActive ? levelColor : AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                    height: 1.3,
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
