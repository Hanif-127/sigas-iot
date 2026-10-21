import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../models/kitchen_unit.dart';

/// Widget Kartu Kendali Katup Gas Manual — Dark premium design
/// Custom animated toggle, gradient background, safety interlock.
class ValveControlCard extends StatelessWidget {
  final ValveStatus valveStatus;
  final bool isEmergency;
  final String? latency;
  final VoidCallback onToggle;

  const ValveControlCard({
    super.key,
    required this.valveStatus,
    required this.isEmergency,
    this.latency,
    required this.onToggle,
  });

  bool get isOpen => valveStatus == ValveStatus.open;

  void _showConfirmationDialog(BuildContext context) {
    if (isEmergency) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          backgroundColor: AppColors.surfaceElevated,
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: AppColors.danger, size: 28),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Interlock Keselamatan',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          content: const Text(
            'Katup gas terkunci otomatis demi keselamatan karena kadar gas atau suhu terdeteksi berbahaya.\n\nPastikan ventilasi dapur dibuka dan sumber gas diperiksa sebelum mereset sistem.',
            style: TextStyle(fontSize: 14, color: AppColors.textSecondary, height: 1.4),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Mengerti', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryAccent)),
            ),
          ],
        ),
      );
      return;
    }

    final willClose = isOpen;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: AppColors.surfaceElevated,
        title: Row(
          children: [
            Icon(
              willClose ? Icons.power_settings_new_rounded : Icons.check_circle_outline_rounded,
              color: willClose ? AppColors.warning : AppColors.primary,
              size: 26,
            ),
            const SizedBox(width: 8),
            Text(
              willClose ? 'Putus Aliran Gas?' : 'Buka Aliran Gas?',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: Text(
          willClose
              ? 'Motor servo TD8120MG akan memutar tuas regulator ke posisi tertutup untuk mematikan suplai gas ke kompor.'
              : 'Pastikan kompor dan selang berada dalam kondisi aman sebelum menyalakan kembali aliran gas regulator.',
          style: const TextStyle(fontSize: 14, color: AppColors.textSecondary, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal', style: TextStyle(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: willClose ? AppColors.warning : AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              onToggle();
            },
            child: Text(willClose ? 'Ya, Putus Gas' : 'Ya, Buka Gas'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = isOpen ? AppColors.primaryAccent : AppColors.danger;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isEmergency
              ? [AppColors.dangerLight, AppColors.surface]
              : isOpen
                  ? [AppColors.primarySubtle, AppColors.surface]
                  : [AppColors.dangerSubtle, AppColors.surface],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isEmergency
              ? AppColors.dangerBorder
              : statusColor.withValues(alpha: 0.2),
          width: isEmergency ? 1.5 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: statusColor.withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Status icon
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  isOpen
                      ? Icons.local_fire_department_rounded
                      : Icons.power_settings_new_rounded,
                  color: statusColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Kendali Katup Gas',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: statusColor,
                            boxShadow: [
                              BoxShadow(
                                color: statusColor.withValues(alpha: 0.5),
                                blurRadius: 6,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          isOpen ? 'Gas Mengalir' : 'Gas Diputus',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: statusColor,
                          ),
                        ),
                        if (latency != null) ...[
                          const SizedBox(width: 8),
                          Text(
                            '• $latency',
                            style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),

              // Toggle or Lock badge
              if (isEmergency)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.danger.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.danger.withValues(alpha: 0.3)),
                  ),
                  child: const Column(
                    children: [
                      Icon(Icons.lock_rounded, color: AppColors.danger, size: 18),
                      SizedBox(height: 2),
                      Text(
                        'LOCK',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w900,
                          color: AppColors.danger,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                )
              else
                // Custom toggle button
                GestureDetector(
                  onTap: () => _showConfirmationDialog(context),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    width: 62,
                    height: 34,
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(17),
                      color: isOpen
                          ? AppColors.primary.withValues(alpha: 0.3)
                          : AppColors.danger.withValues(alpha: 0.3),
                      border: Border.all(
                        color: isOpen
                            ? AppColors.primary.withValues(alpha: 0.5)
                            : AppColors.danger.withValues(alpha: 0.5),
                      ),
                    ),
                    child: AnimatedAlign(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                      alignment: isOpen
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isOpen ? AppColors.primaryAccent : AppColors.danger,
                          boxShadow: [
                            BoxShadow(
                              color: (isOpen ? AppColors.primary : AppColors.danger)
                                  .withValues(alpha: 0.4),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: Icon(
                          isOpen
                              ? Icons.power_settings_new_rounded
                              : Icons.power_off_rounded,
                          size: 14,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
