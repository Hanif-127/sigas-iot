import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../models/kitchen_unit.dart';

/// Widget Kartu Kendali Katup Gas Manual dengan Safety Interlock & Konfirmasi Perintah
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
              child: const Text('Mengerti', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryDark)),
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
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isEmergency ? AppColors.dangerBorder : AppColors.border,
          width: isEmergency ? 1.5 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Sisi Kiri: Informasi Status Katup
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: isOpen ? AppColors.primaryLight : AppColors.dangerLight,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.power_settings_new_rounded,
                        color: isOpen ? AppColors.primaryDark : AppColors.danger,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Kendali Katup Gas',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Text(
                      'Status: ',
                      style: TextStyle(fontSize: 12, color: AppColors.textMuted, fontWeight: FontWeight.w500),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: isOpen ? AppColors.primaryLight : AppColors.dangerLight,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isOpen ? const Color(0xFFA7F3D0) : AppColors.dangerBorder,
                        ),
                      ),
                      child: Text(
                        isOpen ? 'Gas Mengalir (Terbuka)' : 'Gas Diputus (Tertutup)',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: isOpen ? AppColors.primaryDark : AppColors.danger,
                        ),
                      ),
                    ),
                  ],
                ),
                if (latency != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Latensi: $latency',
                    style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
                  ),
                ],
              ],
            ),
          ),

          // Sisi Kanan: Switch atau Interlock Badge
          if (isEmergency)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.dangerLight,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.danger),
              ),
              child: const Text(
                'TERKUNCI\nDARURAT',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  color: AppColors.danger,
                  height: 1.1,
                ),
              ),
            )
          else
            Switch(
              value: isOpen,
              activeColor: AppColors.primary,
              activeTrackColor: AppColors.primaryLight,
              inactiveThumbColor: AppColors.danger,
              inactiveTrackColor: AppColors.dangerLight,
              onChanged: (_) => _showConfirmationDialog(context),
            ),
        ],
      ),
    );
  }
}
