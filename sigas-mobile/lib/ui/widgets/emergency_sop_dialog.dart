import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../services/language_service.dart';

/// Dialog Panduan SOP Tanggap Darurat Kebocoran Gas untuk Pemilik Kios / Konsumen
class EmergencySopDialog extends StatelessWidget {
  const EmergencySopDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = LanguageService.instance;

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
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lang.t('SOP Darurat Kebocoran Gas', 'Emergency Gas Leak SOP'),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          lang.t('Tindakan keselamatan wajib di ruang dapur', 'Mandatory kitchen safety emergency protocol'),
                          style: const TextStyle(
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
                        title: lang.t('Jangan Menyalakan Sumber Api / Listrik', 'Do Not Ignite Fire or Switch Electrical Devices'),
                        desc: lang.t(
                          'DILARANG menyalakan korek api, kompor, sakelar lampu, atau mencabut colokan listrik. Percikan sakelar kecil dapat menyulut gas yang terakumulasi di udara.',
                          'DO NOT ignite lighters, stoves, electrical switches, or unplug devices. Small sparks can ignite accumulated gas vapor.',
                        ),
                        icon: Icons.flash_off_rounded,
                        color: AppColors.danger,
                      ),
                      const SizedBox(height: 12),
                      _buildStepItem(
                        number: '2',
                        title: lang.t('Katup Regulator Telah Diputus Otomatis', 'Regulator Valve Automatically Cut Off'),
                        desc: lang.t(
                          'Unit pengaman SIGAS secara otomatis telah memutus aliran gas instan (<0.2s). Pastikan status katup tertutup di aplikasi.',
                          'SIGAS safety system has instantaneously cut off gas flow (<0.2s). Verify closed valve status on the app.',
                        ),
                        icon: Icons.shield_rounded,
                        color: AppColors.primary,
                      ),
                      const SizedBox(height: 12),
                      _buildStepItem(
                        number: '3',
                        title: lang.t('Buka Seluruh Ventilasi Udara', 'Open All Air Vents & Windows'),
                        desc: lang.t(
                          'Buka jendela, pintu kios, dan ventilasi selebar mungkin. Gas LPG lebih berat dari udara dan berkumpul di lantai; biarkan sirkulasi udara luar mengalir.',
                          'Open windows, doors, and vents fully. LPG is heavier than air and sinks to the floor; allow fresh outside air to circulate.',
                        ),
                        icon: Icons.air_rounded,
                        color: AppColors.info,
                      ),
                      const SizedBox(height: 12),
                      _buildStepItem(
                        number: '4',
                        title: lang.t('Lepas Regulator & Periksa Karet Seal', 'Disconnect Regulator & Inspect Rubber Seal'),
                        desc: lang.t(
                          'Lepaskan dudukan regulator secara manual. Periksa apakah karet silinder tabung LPG kendor, sobek, atau selang kompor retak.',
                          'Manually detach the regulator. Check whether the LPG cylinder rubber seal is loose or torn, or if hose is cracked.',
                        ),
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
                  child: Text(
                    lang.t('Saya Paham Prosedur Ini', 'I Understand This Procedure'),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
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
