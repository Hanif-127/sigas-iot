import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_config.dart';
import '../../services/sigas_service.dart';
import '../widgets/steam_dialog.dart';
import '../widgets/bep_calculator_dialog.dart';
import '../widgets/scenario_selector_sheet.dart';

/// Tab 4: Pusat Pengaturan, Diagnostik Perangkat, & Materi Pitch Deck STEAM
class SettingsTab extends StatelessWidget {
  final SigasService service;

  const SettingsTab({super.key, required this.service});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'PUSAT PENGATURAN DAPUR',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
              color: AppColors.textMuted,
            ),
          ),

          const SizedBox(height: 10),

          // 1. Status Kesehatan Alat Pengaman
          _buildDeviceHealthCard(context),

          const SizedBox(height: 14),

          // 2. Standar Parameter Keselamatan Otomatis
          _buildSafetyStandardsCard(),

          const SizedBox(height: 14),

          // 3. Tombol Khusus Dewan Juri & Pitching STEAMPreneur
          const Text(
            'FITUR DEMO & PRESENTASI JURI',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 10),

          // Tombol Buka 5 Pilar STEAM
          _buildPitchDeckButton(
            icon: Icons.auto_awesome_rounded,
            color: AppColors.primary,
            title: 'Penjelasan 5 Pilar STEAM',
            subtitle: 'Dasar ilmiah Sains, Teknologi, Rekayasa, Seni, & Matematika',
            onTap: () {
              showDialog(
                context: context,
                builder: (ctx) => const SteamDialog(),
              );
            },
          ),

          const SizedBox(height: 10),

          // Tombol Buka Numerasi HPP & BEP
          _buildPitchDeckButton(
            icon: Icons.calculate_rounded,
            color: AppColors.warning,
            title: 'Analisis Numerasi HPP & BEP',
            subtitle: 'Rincian biaya Rp549rb, simulasi harga Rp850rb, BEP 2 unit',
            onTap: () {
              showDialog(
                context: context,
                builder: (ctx) => const BepCalculatorDialog(),
              );
            },
          ),

          const SizedBox(height: 10),

          // Tombol Buka Simulator Skenario Juri
          _buildPitchDeckButton(
            icon: Icons.tune_rounded,
            color: const Color(0xFF7C3AED),
            title: 'Buka Sandbox Skenario Juri',
            subtitle: 'Preset instan: Normal, Rembesan 275 PPM, Darurat 680 PPM, Api',
            onTap: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                builder: (ctx) => ScenarioSelectorSheet(service: service),
              );
            },
          ),

          const SizedBox(height: 20),

          // Footer Info Lomba
          Center(
            child: Column(
              children: [
                Text(
                  '${AppConfig.appName} • v${AppConfig.version}',
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Karya Inovasi Lomba STEAMPreneur SMK Tingkat Nasional 2026',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 10, color: AppColors.textMuted),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildDeviceHealthCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'STATUS ALAT PENGAMAN',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                  color: AppColors.primaryDark,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'Siap 100%',
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primaryDark),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          _buildSpecRow('Nama Unit', 'SIGAS IoT Dapur #${service.currentUnit.id}'),
          _buildSpecRow('Mikrokontroler', 'ESP32 DevKit V1 (Wi-Fi Online)'),
          _buildSpecRow('Sensor Gas', 'MQ-6 LPG (Terkalibrasi 1.000 PPM)'),
          _buildSpecRow('Sensor Suhu', 'DHT22 Termistor Digital'),
          _buildSpecRow('Aktuator Katup', 'Servo TD8120MG 20 kg Metal Gear'),
          _buildSpecRow('Modul Waktu', 'RTC DS3231 (Presisi ±2 ppm)'),

          const SizedBox(height: 14),

          // Tombol Uji Mandiri Diagnostik
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: service.isDiagnosticSuccess ? AppColors.primaryDark : AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              onPressed: service.isDiagnosticRunning ? null : () => service.runSelfDiagnostic(),
              icon: service.isDiagnosticRunning
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : Icon(
                      service.isDiagnosticSuccess ? Icons.check_circle_rounded : Icons.refresh_rounded,
                      size: 18,
                    ),
              label: Text(
                service.isDiagnosticRunning
                    ? 'Sedang Menguji Komponen...'
                    : service.isDiagnosticSuccess
                        ? 'Semua Komponen 100% Siap'
                        : 'Uji Mandiri Fungsi Pengaman',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSafetyStandardsCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'STANDAR KESELAMATAN OTOMATIS',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
              color: AppColors.primaryDark,
            ),
          ),
          const SizedBox(height: 12),
          _buildSpecRow('Peringatan Rembesan Gas', '200 PPM', valColor: AppColors.warningDark),
          _buildSpecRow('Tutup Otomatis Kebocoran', '400 PPM', valColor: AppColors.danger),
          _buildSpecRow('Ambang Tindakan Kritis', '1.000 PPM (~5% LEL)', valColor: AppColors.danger),
          _buildSpecRow('Tutup Otomatis Suhu Panas', '55.0 °C', valColor: AppColors.danger),
          _buildSpecRow('Kecepatan Pemutusan Gas', '< 0.4 Detik (Seketika)', valColor: AppColors.primaryDark),
        ],
      ),
    );
  }

  Widget _buildSpecRow(String label, String value, {Color? valColor}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: valColor ?? AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPitchDeckButton({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3)),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded, size: 14, color: color),
          ],
        ),
      ),
    );
  }
}
