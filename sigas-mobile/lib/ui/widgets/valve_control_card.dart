import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../models/kitchen_unit.dart';
import '../../services/language_service.dart';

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
    final lang = LanguageService.instance;
    if (isEmergency) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          backgroundColor: AppColors.surfaceElevated,
          title: Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: AppColors.danger, size: 28),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  lang.t('Interlock Keselamatan', 'Safety Interlock'),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          content: Text(
            lang.t(
              'Katup gas terkunci otomatis demi keselamatan karena kadar gas atau suhu terdeteksi berbahaya.\n\nPastikan ventilasi dapur dibuka dan sumber gas diperiksa sebelum mereset sistem.',
              'Gas valve is locked for safety due to hazardous gas or temperature levels detected.\n\nPlease ensure kitchen is well-ventilated before resetting.',
            ),
            style: const TextStyle(fontSize: 14, color: AppColors.textSecondary, height: 1.4),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(
                lang.t('Mengerti', 'Understood'),
                style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryAccent),
              ),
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
            Expanded(
              child: Text(
                willClose ? lang.t('Putus Aliran Gas?', 'Cut Off Gas Supply?') : lang.t('Buka Aliran Gas?', 'Open Gas Supply?'),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Text(
          willClose
              ? lang.t(
                  'Katup pengaman akan memutus suplai gas instan (<0.2 detik) untuk menghentikan aliran ke kompor.',
                  'The safety valve will immediately cut gas supply (<0.2s) to stop fuel flow to the stove.',
                )
              : lang.t(
                  'Pastikan kompor dan selang berada dalam kondisi aman sebelum menyalakan kembali aliran gas regulator.',
                  'Ensure stove and hoses are safe before reopening gas regulator valve.',
                ),
          style: const TextStyle(fontSize: 14, color: AppColors.textSecondary, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(lang.t('Batal', 'Cancel'), style: const TextStyle(color: AppColors.textMuted)),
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
            child: Text(willClose ? lang.t('Ya, Putus Gas', 'Yes, Cut Gas') : lang.t('Ya, Buka Gas', 'Yes, Open Gas')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = LanguageService.instance;
    final statusColor = isOpen ? AppColors.accent : AppColors.danger;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isEmergency ? AppColors.dangerLight : AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isEmergency ? AppColors.dangerBorder : Colors.transparent,
          width: isEmergency ? 1.5 : 0.0,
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
                    Text(
                      lang.t('Kendali Katup Gas', 'Gas Valve Control'),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 6,
                      runSpacing: 2,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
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
                            Flexible(
                              child: Text(
                                isOpen ? lang.t('Gas Mengalir', 'Gas Flow Active') : lang.t('Gas Diputus', 'Gas Cut Off'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: statusColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (latency != null)
                          Text(
                            '• $latency',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                          ),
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
