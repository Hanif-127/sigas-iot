import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';

/// Dialog Panduan SOP Tanggap Darurat Kebocoran Gas untuk Pemilik Kios / Konsumen
class EmergencySopDialog extends StatelessWidget {
  const EmergencySopDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: AppColors.surfaceElevated,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480, maxHeight: 600),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.dangerLight,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.warning_amber_rounded,
                        color: AppColors.danger, size: 24),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'SOP Darurat Kebocoran Gas',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          'Tindakan keselamatan wajib di ruang dapur',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 20),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Divider(height: 1, color: AppColors.border),
              const SizedBox(height: 14),

              // Langkah-langkah
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _buildStepItem(
                        number: '1',
                        title: 'Jangan Menyalakan Sumber Api / Listrik',
                        desc:
                            'DILARANG menyalakan korek api, kompor, sakelar lampu, atau mencabut colokan listrik. Percikan sakelar kecil dapat menyulut gas yang terakumulasi di udara.',
                        icon: Icons.flash_off_rounded,
                        color: AppColors.danger,
                      ),
                      const SizedBox(height: 12),
                      _buildStepItem(
                        number: '2',
                        title: 'Katup Regulator Telah Diputus Otomatis',
                        desc:
                            'Unit pengaman SIGAS secara otomatis telah memutar tuas regulator ke posisi mati (90°). Pastikan lampu indikator katup tertutup.',
                        icon: Icons.shield_rounded,
                        color: AppColors.primary,
                      ),
                      const SizedBox(height: 12),
                      _buildStepItem(
                        number: '3',
                        title: 'Buka Seluruh Ventilasi Udara',
                        desc:
                            'Buka jendela, pintu kios, dan ventilasi selebar mungkin. Gas LPG lebih berat dari udara dan berkumpul di lantai; biarkan sirkulasi udara luar mengalir.',
                        icon: Icons.air_rounded,
                        color: AppColors.info,
                      ),
                      const SizedBox(height: 12),
                      _buildStepItem(
                        number: '4',
                        title: 'Lepas Regulator & Periksa Karet Seal',
                        desc:
                            'Lepaskan dudukan regulator secara manual. Periksa apakah karet silinder tabung LPG kendor, sobek, atau selang kompor retak.',
                        icon: Icons.build_circle_outlined,
                        color: AppColors.warning,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Tombol Tutup
              SizedBox(
                height: 46,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Saya Paham Prosedur Ini',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepItem({
    required String number,
    required String title,
    required String desc,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Icon(icon, color: color, size: 18),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  desc,
                  style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
