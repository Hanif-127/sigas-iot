import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';

/// Widget Baris Metrik Sensor: Suhu Dapur (°C) & Kelembapan Ruang (%)
class SensorMetricsRow extends StatelessWidget {
  final double temperature;
  final double humidity;

  const SensorMetricsRow({
    super.key,
    required this.temperature,
    required this.humidity,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Kartu Suhu Dapur
        Expanded(
          child: _MetricCard(
            icon: Icons.thermostat_rounded,
            iconColor: AppColors.warning,
            iconBg: AppColors.warningLight,
            label: 'Suhu Dapur',
            value: '${temperature.toStringAsFixed(1)}°C',
            isWarning: temperature >= 45.0,
          ),
        ),

        const SizedBox(width: 12),

        // Kartu Kelembapan Ruang
        Expanded(
          child: _MetricCard(
            icon: Icons.water_drop_rounded,
            iconColor: AppColors.info,
            iconBg: AppColors.infoLight,
            label: 'Kelembapan',
            value: '${humidity.round()}%',
            isWarning: false,
          ),
        ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String label;
  final String value;
  final bool isWarning;

  const _MetricCard({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.label,
    required this.value,
    this.isWarning = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isWarning ? AppColors.warningBorder : AppColors.border,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: isWarning ? AppColors.warningDark : AppColors.textPrimary,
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
