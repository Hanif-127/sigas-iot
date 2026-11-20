import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../services/language_service.dart';

/// Widget Baris Metrik Sensor — Light mode, aksen biru.
class SensorMetricsRow extends StatelessWidget {
  final double temperature;
  final double humidity;
  final bool isConnected;
  final bool dhtValid;

  const SensorMetricsRow({
    super.key,
    required this.temperature,
    required this.humidity,
    this.isConnected = true,
    this.dhtValid = true,
  });

  @override
  Widget build(BuildContext context) {
    final lang = LanguageService.instance;
    final bool hasTemp = isConnected && dhtValid && temperature > 0.0;
    final bool hasHum = isConnected && dhtValid && humidity > 0.0;

    return Row(
      children: [
        Expanded(
          child: _MetricCard(
            icon: Icons.thermostat_rounded,
            iconColor: hasTemp ? AppColors.warning : AppColors.textMuted,
            iconBg: hasTemp ? AppColors.warningLight : AppColors.surfaceSubtle,
            label: lang.t('Suhu Dapur', 'Kitchen Temp'),
            value: hasTemp ? '${temperature.toStringAsFixed(1)}°' : '--',
            unit: hasTemp ? 'C' : '',
            subText: hasTemp ? null : (!isConnected ? lang.t('Alat Offline', 'Device Offline') : lang.t('Belum Ada Sensor', 'No Sensor Detected')),
            isWarning: hasTemp && temperature >= 45.0,
            hasData: hasTemp,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _MetricCard(
            icon: Icons.water_drop_rounded,
            iconColor: hasHum ? AppColors.accent : AppColors.textMuted,
            iconBg: hasHum ? AppColors.accentLight : AppColors.surfaceSubtle,
            label: lang.t('Kelembapan', 'Humidity'),
            value: hasHum ? '${humidity.round()}' : '--',
            unit: hasHum ? '%' : '',
            subText: hasHum ? null : (!isConnected ? lang.t('Alat Offline', 'Device Offline') : lang.t('Belum Ada Sensor', 'No Sensor Detected')),
            isWarning: false,
            hasData: hasHum,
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
  final String unit;
  final String? subText;
  final bool isWarning;
  final bool hasData;

  const _MetricCard({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.label,
    required this.value,
    required this.unit,
    this.subText,
    this.isWarning = false,
    this.hasData = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isWarning ? AppColors.warningBorder : AppColors.border,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(10)),
                child: Icon(icon, color: iconColor, size: 18),
              ),
              const Spacer(),
              // Mini bar indicator
              Row(
                children: List.generate(5, (i) {
                  return Container(
                    width: 3,
                    height: 6 + (i * 2.5),
                    margin: const EdgeInsets.only(left: 2),
                    decoration: BoxDecoration(
                      color: iconColor.withValues(alpha: 0.15 + (i * 0.15)),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  );
                }),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textMuted)),
          const SizedBox(height: 4),
          if (subText != null) ...[
            Text(
              value,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.textMuted,
                height: 1,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subText!,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: AppColors.textMuted,
              ),
            ),
          ] else ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      value,
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        color: isWarning ? AppColors.warningDark : AppColors.textPrimary,
                        height: 1,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 2, left: 2),
                  child: Text(
                    unit,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: isWarning ? AppColors.warningDark : AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
