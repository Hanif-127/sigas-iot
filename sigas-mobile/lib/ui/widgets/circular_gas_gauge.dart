import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_config.dart';
import '../../services/language_service.dart';

/// Widget Hero Radial Gauge 270° untuk Kadar Gas LPG (MQ-6)
/// Light mode dengan glow effect, animated counter, dan aksen biru.
class CircularGasGauge extends StatefulWidget {
  final double gasPpm;
  final bool isEmergency;
  final bool isConnected;

  const CircularGasGauge({
    super.key,
    required this.gasPpm,
    this.isEmergency = false,
    this.isConnected = true,
  });

  @override
  State<CircularGasGauge> createState() => _CircularGasGaugeState();
}

class _CircularGasGaugeState extends State<CircularGasGauge>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  double _currentPpm = 0;

  @override
  void initState() {
    super.initState();
    _currentPpm = 0;
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _animation = Tween<double>(begin: 0, end: widget.gasPpm).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    _controller.forward();
  }

  @override
  void didUpdateWidget(covariant CircularGasGauge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.gasPpm != widget.gasPpm || oldWidget.isConnected != widget.isConnected) {
      _currentPpm = _animation.value;
      _animation = Tween<double>(begin: _currentPpm, end: widget.gasPpm).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
      );
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ppm = widget.gasPpm.round();
    final lang = LanguageService.instance;

    Color arcColor;
    Color glowColor;
    Color badgeBg;
    Color badgeBorder;
    String statusText;
    IconData statusIcon;

    if (!widget.isConnected) {
      arcColor = AppColors.textMuted;
      glowColor = Colors.transparent;
      badgeBg = AppColors.surfaceSubtle;
      badgeBorder = AppColors.border;
      statusText = lang.t('Perangkat Offline / Menunggu Sambungan', 'Device Offline / Waiting Connection');
      statusIcon = Icons.wifi_off_rounded;
    } else if (ppm >= AppConfig.gasEmergencyPpm) {
      arcColor = AppColors.danger;
      glowColor = AppColors.danger;
      badgeBg = AppColors.dangerLight;
      badgeBorder = AppColors.dangerBorder;
      statusText = lang.t('Bahaya Kebocoran Gas!', 'Gas Leak Danger!');
      statusIcon = Icons.warning_rounded;
    } else if (widget.isEmergency) {
      arcColor = AppColors.danger;
      glowColor = AppColors.danger;
      badgeBg = AppColors.dangerLight;
      badgeBorder = AppColors.dangerBorder;
      statusText = lang.t('Katup Terkunci (Darurat)', 'Valve Locked (Emergency)');
      statusIcon = Icons.warning_rounded;
    } else if (ppm >= AppConfig.gasWarningPpm) {
      arcColor = AppColors.warning;
      glowColor = AppColors.warning;
      badgeBg = AppColors.warningLight;
      badgeBorder = AppColors.warningBorder;
      statusText = lang.t('Waspada Rembesan', 'Seepage Warning');
      statusIcon = Icons.error_outline_rounded;
    } else if (ppm == 0) {
      arcColor = AppColors.accent;
      glowColor = AppColors.accent;
      badgeBg = AppColors.accentLight;
      badgeBorder = Colors.transparent;
      statusText = lang.t('Menunggu Data Sensor', 'Waiting for Sensor Data');
      statusIcon = Icons.sensors_rounded;
    } else {
      arcColor = AppColors.accent;
      glowColor = AppColors.accent;
      badgeBg = AppColors.accentLight;
      badgeBorder = Colors.transparent;
      statusText = lang.t('Kondisi Aman', 'Safe Condition');
      statusIcon = Icons.check_circle_outline_rounded;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: ppm >= AppConfig.gasEmergencyPpm ? AppColors.dangerBorder : AppColors.border,
        ),
        boxShadow: [
          BoxShadow(
            color: glowColor.withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.accentSubtle,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.local_fire_department_rounded, color: AppColors.accent, size: 18),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lang.t('KONSENTRASI GAS LPG', 'LPG GAS CONCENTRATION'),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      '${lang.t("Ambang:", "Threshold:")} ${AppConfig.gasEmergencyPpm.toInt()} PPM',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Gauge
          AnimatedBuilder(
            animation: _animation,
            builder: (context, _) {
              final animatedPpm = _animation.value.round();

              return SizedBox(
                width: 220,
                height: 195,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Glow
                    CustomPaint(
                      size: const Size(220, 195),
                      painter: _GaugeGlowPainter(
                        ppm: animatedPpm,
                        maxPpm: AppConfig.gasGaugeMax.toInt(),
                        glowColor: glowColor,
                        progress: 1.0,
                      ),
                    ),
                    // Main
                    CustomPaint(
                      size: const Size(220, 195),
                      painter: _GaugePainter(
                        ppm: animatedPpm,
                        maxPpm: AppConfig.gasGaugeMax.toInt(),
                        activeColor: arcColor,
                        progress: 1.0,
                      ),
                    ),
                    // Center text
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          animatedPpm >= 1000 ? _formatNumber(animatedPpm) : '$animatedPpm',
                          style: TextStyle(
                            fontSize: 42,
                            fontWeight: FontWeight.w900,
                            color: arcColor,
                            letterSpacing: -2,
                            height: 1,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          lang.t('PPM (Kadar Gas)', 'PPM (Gas Level)'),
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),

          const SizedBox(height: 10),

          // Status Badge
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
                Icon(statusIcon, size: 14, color: arcColor),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    statusText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: arcColor),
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

class _GaugeGlowPainter extends CustomPainter {
  final int ppm, maxPpm;
  final Color glowColor;
  final double progress;
  _GaugeGlowPainter({required this.ppm, required this.maxPpm, required this.glowColor, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2 + 10);
    final radius = math.min(size.width, size.height) / 2 - 18;
    const startAngle = 3 * math.pi / 4;
    const sweepAngle = 3 * math.pi / 2;
    final arcProgress = (ppm / maxPpm).clamp(0.0, 1.0) * progress;
    final activeSweep = sweepAngle * arcProgress;
    if (activeSweep > 0.01) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle, activeSweep, false,
        Paint()
          ..color = glowColor.withValues(alpha: 0.15)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 26
          ..strokeCap = StrokeCap.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _GaugeGlowPainter old) => old.ppm != ppm || old.progress != progress;
}

class _GaugePainter extends CustomPainter {
  final int ppm, maxPpm;
  final Color activeColor;
  final double progress;
  _GaugePainter({required this.ppm, required this.maxPpm, required this.activeColor, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2 + 10);
    final radius = math.min(size.width, size.height) / 2 - 18;
    const startAngle = 3 * math.pi / 4;
    const sweepAngle = 3 * math.pi / 2;

    // Track
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle, sweepAngle, false,
      Paint()..color = AppColors.chartTrack..style = PaintingStyle.stroke..strokeWidth = 14..strokeCap = StrokeCap.round,
    );

    // Active
    final arcProgress = (ppm / maxPpm).clamp(0.0, 1.0) * progress;
    final activeSweep = sweepAngle * arcProgress;
    if (activeSweep > 0.01) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle, activeSweep, false,
        Paint()..color = activeColor..style = PaintingStyle.stroke..strokeWidth = 14..strokeCap = StrokeCap.round,
      );

      // Dot at end
      final dotAngle = startAngle + activeSweep;
      final dotCenter = Offset(center.dx + radius * math.cos(dotAngle), center.dy + radius * math.sin(dotAngle));
      canvas.drawCircle(dotCenter, 4, Paint()..color = Colors.white);
      canvas.drawCircle(dotCenter, 2.5, Paint()..color = activeColor);
    }
  }

  @override
  bool shouldRepaint(covariant _GaugePainter old) => old.ppm != ppm || old.activeColor != activeColor || old.progress != progress;
}
