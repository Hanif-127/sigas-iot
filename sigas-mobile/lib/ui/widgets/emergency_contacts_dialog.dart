import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../constants/app_colors.dart';
import '../../services/auth_service.dart';
import '../../services/language_service.dart';

/// Dialog Pusat Kontak Darurat & Bantuan Teknis untuk Pemilik Kios
class EmergencyContactsDialog extends StatelessWidget {
  final AuthService? authService;

  const EmergencyContactsDialog({super.key, this.authService});

  @override
  Widget build(BuildContext context) {
    final lang = LanguageService.instance;
    final customEmergency = authService?.userProfile?.emergencyPhone ?? '';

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
                    child: const Icon(Icons.phone_in_talk_rounded,
                        color: AppColors.danger, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lang.t('Pusat Panggilan Darurat', 'Emergency Contact Center'),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          lang.t('Akses cepat layanan darurat & teknisi gas', 'Quick access to emergency services & gas technicians'),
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

              // Daftar Kontak
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      // Pemadam Kebakaran
                      _buildContactTile(
                        context,
                        title: lang.t('Pemadam Kebakaran (Damkar)', 'Fire Department (Damkar)'),
                        number: '113',
                        subtitle: lang.t('Siaga penanganan kebakaran & kebocoran gas masif', 'Firefighting & major gas leak emergency response'),
                        icon: Icons.fire_truck_rounded,
                        color: AppColors.danger,
                      ),
                      const SizedBox(height: 10),

                      // Pertamina Contact Center
                      _buildContactTile(
                        context,
                        title: lang.t('Pertamina Call Center (LPG)', 'Pertamina LPG Call Center'),
                        number: '135',
                        subtitle: lang.t('Informasi pasokan, kendala tabung & regulator resmi', 'Official LPG cylinder issues, supply & safety support'),
                        icon: Icons.local_gas_station_rounded,
                        color: AppColors.info,
                      ),
                      const SizedBox(height: 10),

                      // Ambulans & Medis
                      _buildContactTile(
                        context,
                        title: lang.t('Layanan Medis & Ambulans', 'Ambulance & Medical Services'),
                        number: '119',
                        subtitle: lang.t('Pertolongan pertama sesak napas akibat gas / luka', 'First aid for smoke/gas inhalation or burns'),
                        icon: Icons.medical_services_outlined,
                        color: AppColors.warning,
                      ),
                      const SizedBox(height: 10),

                      // Teknisi Servis Perangkat SIGAS
                      _buildContactTile(
                        context,
                        title: lang.t('Customer Care & Teknisi SIGAS', 'SIGAS Care & Technical Support'),
                        number: '0812-9900-7442',
                        subtitle: lang.t('Bantuan klaim garansi, kalibrasi sensor & suku cadang', 'Warranty claims, sensor calibration & spare parts'),
                        icon: Icons.support_agent_rounded,
                        color: AppColors.primary,
                      ),

                      // Kontak Khusus Kios jika ada
                      if (customEmergency.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        _buildContactTile(
                          context,
                          title: lang.t('Kontak Darurat Kios Anda', 'Your Kitchen Emergency Contact'),
                          number: customEmergency,
                          subtitle: lang.t('Nomor keamanan pasar / pengelola sentra kuliner', 'Market security or food court management'),
                          icon: Icons.contact_emergency_outlined,
                          color: const Color(0xFF7C3AED),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Tombol Tutup
              SizedBox(
                height: 46,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.border),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: Text(lang.t('Tutup', 'Close'), style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContactTile(
    BuildContext context, {
    required String title,
    required String number,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    final lang = LanguageService.instance;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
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
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    number,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      color: color,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: lang.t('Salin Nomor', 'Copy Number'),
            icon: const Icon(Icons.copy_rounded, size: 18, color: AppColors.textMuted),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: number));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(lang.t('Nomor $number berhasil disalin ke papan klip', 'Number $number copied to clipboard')),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
