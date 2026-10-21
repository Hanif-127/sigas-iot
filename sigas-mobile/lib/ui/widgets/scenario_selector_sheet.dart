import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../services/sigas_service.dart';

/// Bottom Sheet untuk Memilih Skenario Pengujian Juri STEAMPreneur
class ScenarioSelectorSheet extends StatelessWidget {
  final SigasService service;

  const ScenarioSelectorSheet({super.key, required this.service});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag Handle
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.borderDark,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Header
          const Row(
            children: [
              Icon(Icons.tune_rounded, color: AppColors.primary, size: 22),
              SizedBox(width: 8),
              Text(
                'Sandbox Skenario Juri (Simulasi)',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Uji reaksi otomatis katup servo, buzzer, dan notifikasi seketika.',
            style: TextStyle(fontSize: 12, color: AppColors.textMuted),
          ),
          const SizedBox(height: 16),

          // 5 Skenario Cards
          _buildScenarioTile(
            context,
            icon: Icons.check_circle_rounded,
            color: AppColors.primary,
            title: '🟢 1. Skenario Operasional Normal',
            desc: 'Gas 86 PPM, suhu 28°C. Katup terbuka, aliran gas normal.',
            onTap: () {
              service.applyScenario('normal');
              Navigator.pop(context);
            },
          ),
          const SizedBox(height: 8),

          _buildScenarioTile(
            context,
            icon: Icons.warning_amber_rounded,
            color: AppColors.warning,
            title: '🟡 2. Skenario Rembesan Gas Waspada',
            desc: 'Gas 275 PPM melewati batas waspada (200 PPM). Kirim notifikasi.',
            onTap: () {
              service.applyScenario('warning');
              Navigator.pop(context);
            },
          ),
          const SizedBox(height: 8),

          _buildScenarioTile(
            context,
            icon: Icons.dangerous_rounded,
            color: AppColors.danger,
            title: '🔴 3. Skenario Darurat Kebocoran Gas',
            desc: 'Gas pekat 680 PPM! Auto-cutoff servo <0.4s, alarm sirine aktif.',
            onTap: () {
              service.applyScenario('danger_gas');
              Navigator.pop(context);
            },
          ),
          const SizedBox(height: 8),

          _buildScenarioTile(
            context,
            icon: Icons.local_fire_department_rounded,
            color: const Color(0xFFE11D48),
            title: '🔥 4. Skenario Darurat Overheat / Api',
            desc: 'Suhu 68°C di area kompor. Katup dipadamkan otomatis.',
            onTap: () {
              service.applyScenario('danger_temp');
              Navigator.pop(context);
            },
          ),
          const SizedBox(height: 8),

          _buildScenarioTile(
            context,
            icon: Icons.nightlight_round,
            color: const Color(0xFF7C3AED),
            title: '🌙 5. Skenario Toko Tutup (Auto-Lock)',
            desc: 'Jam operasional selesai. Katup terkunci otomatis via RTC.',
            onTap: () {
              service.applyScenario('schedule_lock');
              Navigator.pop(context);
            },
          ),
          const SizedBox(height: 14),

          // Drift Toggle
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text(
              'Fluktuasi Sensor Alami (Live Drift)',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            ),
            subtitle: const Text(
              'Simulasi variasi gas & suhu secara realtime per detik',
              style: TextStyle(fontSize: 11, color: AppColors.textMuted),
            ),
            value: service.naturalDriftEnabled,
            activeColor: AppColors.primary,
            onChanged: (val) => service.setNaturalDrift(val),
          ),
        ],
      ),
    );
  }

  Widget _buildScenarioTile(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String title,
    required String desc,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color)),
                  const SizedBox(height: 2),
                  Text(desc, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
