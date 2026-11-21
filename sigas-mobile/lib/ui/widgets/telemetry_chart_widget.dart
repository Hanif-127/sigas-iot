import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_config.dart';
import '../../services/language_service.dart';

/// Widget Grafik Tren Konsentrasi Gas Tersimpan (Lokal + Cloud)
class TelemetryChartWidget extends StatelessWidget {
  final List<double> history;
  final double currentPpm;
  final String unitName;
  final DateTime? historyStartTime;

  const TelemetryChartWidget({
    super.key,
    required this.history,
    required this.currentPpm,
    this.unitName = 'U-01 Warung Rames',
    this.historyStartTime,
  });

  @override
  Widget build(BuildContext context) {
    final lang = LanguageService.instance;
    final curVal = currentPpm.round();
    Color statusColor = AppColors.primary;
    if (curVal >= AppConfig.gasEmergencyPpm) {
      statusColor = AppColors.danger;
    } else if (curVal >= AppConfig.gasWarningPpm) {
      statusColor = AppColors.warning;
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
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
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.show_chart_rounded,
                        color: AppColors.primaryDark,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        lang.t('Tren Konsentrasi Gas', 'Gas Concentration Trend'),
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                constraints: const BoxConstraints(maxWidth: 130),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  unitName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 6),

          // Current Value Subheader
          Row(
            children: [
              Text(
                '$curVal PPM',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: statusColor,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  lang.t(
                    '• ${history.length} sampel tersimpan',
                    '• ${history.length} persisted samples',
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Chart Canvas
          SizedBox(
            height: 120,
            width: double.infinity,
            child: CustomPaint(
              painter: _TelemetryChartPainter(
                dataPoints: history,
                actionThreshold: AppConfig.gasActionThreshold,
                maxPpm: 1200.0,
                lineColor: statusColor,
                thresholdLabel: lang.t('ambang 1.000', 'threshold 1,000'),
              ),
            ),
          ),

          const SizedBox(height: 10),

          // Legend & Timestamps (Full-width Responsive Wrap to prevent overflow)
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 10,
              runSpacing: 6,
              children: [
                Wrap(
                  spacing: 10,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(width: 8, height: 3, color: AppColors.primary),
                        const SizedBox(width: 4),
                        Text(lang.t('Tersaring', 'Filtered'), style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(width: 8, height: 2, color: AppColors.danger),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            lang.t('Ambang (1000 ppm)', 'Threshold (1000 ppm)'),
                            style: const TextStyle(fontSize: 10, color: AppColors.danger),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Text(
                  historyStartTime != null
                      ? '${_formatStartClock(historyStartTime!, lang)} → ${lang.t('sekarang', 'now')}'
                      : lang.t('sekarang', 'now'),
                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.primaryDark),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _formatStartClock(DateTime dt, LanguageService lang) {
    final hhmm =
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    return lang.formatClock(hhmm);
  }
}

/// CustomPainter untuk menggambar grafik bezier dan garis ambang tindakan 1.000 PPM
class _TelemetryChartPainter extends CustomPainter {
  final List<double> dataPoints;
  final double actionThreshold;
  final double maxPpm;
  final Color lineColor;
  final String thresholdLabel;

  _TelemetryChartPainter({
    required this.dataPoints,
    required this.actionThreshold,
    required this.maxPpm,
    required this.lineColor,
    required this.thresholdLabel,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (dataPoints.isEmpty) return;

    final width = size.width;
    final height = size.height;

    // 1. Gambar Garis Grid Horizontal
    final gridPaint = Paint()
      ..color = AppColors.border
      ..strokeWidth = 1;

    canvas.drawLine(Offset(0, height), Offset(width, height), gridPaint);
    canvas.drawLine(Offset(0, height / 2), Offset(width, height / 2), gridPaint);

    // 2. Gambar Garis Ambang Tindakan (1.000 PPM) - Garis Merah Putus-putus
    final thresholdY = height * (1 - (actionThreshold / maxPpm).clamp(0.0, 1.0));
    final thresholdPaint = Paint()
      ..color = AppColors.danger
      ..strokeWidth = 1.5;

    // Dashed line
    double dashWidth = 5;
    double dashSpace = 4;
    double startX = 0;
    while (startX < width) {
      canvas.drawLine(
        Offset(startX, thresholdY),
        Offset(math.min(startX + dashWidth, width), thresholdY),
        thresholdPaint,
      );
      startX += dashWidth + dashSpace;
    }

    // Teks Label ambang tindakan
    final textPainter = TextPainter(
      text: TextSpan(
        text: thresholdLabel,
        style: const TextStyle(fontSize: 9, color: AppColors.danger, fontWeight: FontWeight.bold),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(canvas, Offset(width - 65, thresholdY - 14));

    // 3. Hitung Titik-titik Koordinat Data
    final points = <Offset>[];
    final stepX = width / math.max(dataPoints.length - 1, 1);

    for (int i = 0; i < dataPoints.length; i++) {
      final x = i * stepX;
      final clampedPpm = dataPoints[i].clamp(0.0, maxPpm);
      final y = height * (1 - (clampedPpm / maxPpm));
      points.add(Offset(x, y));
    }

    // 4. Bangun Path Bezier Halus
    final path = Path();
    path.moveTo(points.first.dx, points.first.dy);

    for (int i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final midX = (p0.dx + p1.dx) / 2;
      path.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
    }

    // 5. Gambar Fill Area di bawah kurva
    final areaPath = Path.from(path)
      ..lineTo(points.last.dx, height)
      ..lineTo(points.first.dx, height)
      ..close();

    final areaPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          lineColor.withValues(alpha: 0.25),
          lineColor.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, width, height));

    canvas.drawPath(areaPath, areaPaint);

    // 6. Gambar Garis Kurva
    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2.8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(path, linePaint);

    // 7. Pulsing Dot pada Titik Terakhir
    final lastPoint = points.last;
    final dotOuterPaint = Paint()
      ..color = lineColor.withValues(alpha: 0.3)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(lastPoint, 7, dotOuterPaint);

    final dotInnerPaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.fill;
    canvas.drawCircle(lastPoint, 4, dotInnerPaint);

    final dotCenterWhite = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(lastPoint, 1.5, dotCenterWhite);
  }

  @override
  bool shouldRepaint(covariant _TelemetryChartPainter oldDelegate) {
    return true;
  }
}
