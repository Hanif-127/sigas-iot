import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_config.dart';

/// Widget Custom Radial Gauge 270 Derajat untuk Kadar Gas LPG (MQ-6)
class CircularGasGauge extends StatelessWidget {
  final double gasPpm;
  final bool isEmergency;

  const CircularGasGauge({
    super.key,
    required this.gasPpm,
    this.isEmergency = false,
  });

  @override
  Widget build(BuildContext context) {
    final ppm = gasPpm.round();

    // Tentukan warna dan teks status berdasarkan PPM
    Color arcColor;
    Color badgeBg;
    Color badgeBorder;
    Color badgeTextColor;
    String statusText;

    if (ppm >= AppConfig.gasEmergencyPpm || isEmergency) {
      arcColor = AppColors.danger;
      badgeBg = AppColors.dangerLight;
      badgeBorder = AppColors.dangerBorder;
      badgeTextColor = AppColors.dangerDark;
      statusText = 'Bahaya Kebocoran Gas!';
    } else if (ppm >= AppConfig.gasWarningPpm) {
      arcColor = AppColors.warning;
      badgeBg = AppColors.warningLight;
      badgeBorder = AppColors.warningBorder;
      badgeTextColor = AppColors.warningDark;
      statusText = 'Waspada Rembesan Ringan';
    } else {
      arcColor = AppColors.primary;
      badgeBg = AppColors.primaryLight;
      badgeBorder = const Color(0xFFA7F3D0);
      badgeTextColor = AppColors.primaryDark;
      statusText = 'Kondisi Normal (Aman)';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: (ppm >= AppConfig.gasEmergencyPpm) ? AppColors.dangerBorder : AppColors.border,
          width: (ppm >= AppConfig.gasEmergencyPpm) ? 1.5 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Header Card
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.local_fire_department_rounded,
                  color: AppColors.primaryDark,
                  size: 18,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'KONSENTRASI GAS LPG',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: AppColors.textSecondary,
                ),
              ),
              const Spacer(),
              Text(
                'Ambang: ${AppConfig.gasEmergencyPpm.toInt()} PPM',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Radial Gauge Canvas
          SizedBox(
            width: 200,
            height: 180,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: const Size(200, 180),
                  painter: _GaugePainter(
                    ppm: ppm,
                    maxPpm: AppConfig.gasGaugeMax.toInt(),
                    activeColor: arcColor,
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      ppm >= 1000 ? _formatNumber(ppm) : '$ppm',
                      style: TextStyle(
                        fontSize: 38,
                        fontWeight: FontWeight.w900,
                        color: arcColor,
                        letterSpacing: -1,
                      ),
                    ),
                    const Text(
                      'PPM (Kadar Gas)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // Status Badge Pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              color: badgeBg,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: badgeBorder),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: arcColor,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  statusText,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: badgeTextColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _formatNumber(int val) {
    return val.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }
}

/// CustomPainter untuk menggambar busur radial 270 derajat
class _GaugePainter extends CustomPainter {
  final int ppm;
  final int maxPpm;
  final Color activeColor;

  _GaugePainter({
    required this.ppm,
    required this.maxPpm,
    required this.activeColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2 + 10);
    final radius = math.min(size.width, size.height) / 2 - 16;

    // Busur 270 derajat (mulai dari 135 derajat = 3*pi/4, melengkung 270 derajat = 1.5*pi)
    const startAngle = 3 * math.pi / 4;
    const sweepAngle = 3 * math.pi / 2;

    // Background track busur
    final bgPaint = Paint()
      ..color = AppColors.chartTrack
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      bgPaint,
    );

    // Active progress busur
    final progress = (ppm / maxPpm).clamp(0.0, 1.0);
    final activeSweep = sweepAngle * progress;

    if (activeSweep > 0.01) {
      final activePaint = Paint()
        ..color = activeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        activeSweep,
        false,
        activePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _GaugePainter oldDelegate) {
    return oldDelegate.ppm != ppm || oldDelegate.activeColor != activeColor;
  }
}
