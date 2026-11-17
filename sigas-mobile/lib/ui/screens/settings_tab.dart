import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../services/sigas_service.dart';
import '../../services/auth_service.dart';
import '../../services/language_service.dart';
import 'edit_business_profile_dialog.dart';
import '../widgets/emergency_sop_dialog.dart';
import '../widgets/emergency_contacts_dialog.dart';

/// Tab 4: Pusat Pengaturan, Profil Usaha Kuliner, & Spesifikasi Teknis
class SettingsTab extends StatelessWidget {
  final SigasService service;
  final AuthService? authService;

  const SettingsTab({
    super.key,
    required this.service,
    this.authService,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Kartu Profil Pengguna & Usaha Kuliner
          if (authService != null) ...[
            _buildUserProfileCard(context),
            const SizedBox(height: 12),
            _buildBusinessInfoCard(context),
            const SizedBox(height: 18),
          ],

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

          // Pengaturan Pilihan Bahasa (ID / EN)
          _buildLanguageCard(context),

          const SizedBox(height: 14),

          // 1. Status Kesehatan Alat Pengaman
          _buildDeviceHealthCard(context),

          const SizedBox(height: 14),

          // 2. Standar Parameter Keselamatan Otomatis
          _buildSafetyStandardsCard(),

          const SizedBox(height: 14),

          // 3. Modul Bantuan & Keselamatan Konsumen
          const Text(
            'PUSAT BANTUAN & KESELAMATAN DAPUR',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 10),

          // Tombol SOP Darurat
          _buildSupportMenuButton(
            icon: Icons.warning_amber_rounded,
            color: AppColors.danger,
            title: 'SOP Tindakan Cepat Saat Gas Bocor',
            subtitle: 'Langkah pencegahan kebakaran wajib dipatuhi jika tercium bau gas',
            onTap: () {
              showDialog(
                context: context,
                builder: (ctx) => const EmergencySopDialog(),
              );
            },
          ),

          const SizedBox(height: 10),

          // Tombol Hotline Darurat
          _buildSupportMenuButton(
            icon: Icons.phone_in_talk_rounded,
            color: AppColors.info,
            title: 'Panggilan Cepat Damkar (113) & Teknisi',
            subtitle: 'Akses instan pemadam kebakaran, Pertamina 135, & servis SIGAS',
            onTap: () {
              showDialog(
                context: context,
                builder: (ctx) => EmergencyContactsDialog(authService: authService),
              );
            },
          ),

          const SizedBox(height: 10),

          // Tombol Panduan Perawatan Sensor
          _buildSupportMenuButton(
            icon: Icons.verified_outlined,
            color: AppColors.accent,
            title: 'Panduan Perawatan & Garansi Unit',
            subtitle: 'Garansi resmi aktif • Tips bersihkan debu/minyak sensor dapur',
            onTap: () {
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Row(
                    children: [
                      Icon(Icons.verified_rounded, color: AppColors.accent),
                      SizedBox(width: 8),
                      Text('Garansi & Pemeliharaan', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  content: const Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Status Garansi: AKTIF (1 Tahun)', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.accentDark)),
                      SizedBox(height: 8),
                      Text('• Bersihkan kisi ventilasi sensor gas MQ-6 menggunakan kuas kering lembut sebulan sekali.'),
                      SizedBox(height: 4),
                      Text('• Hindarkan sensor dari cipratan kuah minyak panas langsung.'),
                      SizedBox(height: 4),
                      Text('• Periksa sambungan klem nepel dan fungsi solenoid valve berkala setiap pergantian tabung LPG baru.'),
                    ],
                  ),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Tutup')),
                  ],
                ),
              );
            },
          ),

          const SizedBox(height: 20),

          // Footer Komersial Bersih
          const Center(
            child: Column(
              children: [
                Text(
                  'SIGAS Smart Gas Safety System • v1.0.0',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textSecondary),
                ),
                SizedBox(height: 2),
                Text(
                  'Platform Proteksi Kebocoran LPG & Otomatisasi Katup Terintegrasi',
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

  Widget _buildLanguageCard(BuildContext context) {
    final lang = LanguageService.instance;
    return Container(
      padding: const EdgeInsets.all(16),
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
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.primarySubtle,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.translate_rounded, color: AppColors.primary, size: 22),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lang.t('Bahasa Aplikasi', 'App Language'),
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    lang.isEnglish ? 'English (EN)' : 'Bahasa Indonesia (ID)',
                    style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                  ),
                ],
              ),
            ],
          ),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment<bool>(value: false, label: Text('ID', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold))),
              ButtonSegment<bool>(value: true, label: Text('EN', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold))),
            ],
            selected: {lang.isEnglish},
            onSelectionChanged: (Set<bool> newSelection) {
              lang.setEnglish(newSelection.first);
            },
            style: const ButtonStyle(
              visualDensity: VisualDensity.compact,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeviceHealthCard(BuildContext context) {
    if (!service.hasDevices) {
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'STATUS PENGAMAN GAS',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                    color: AppColors.textMuted,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceSubtle,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Text(
                    'Belum Terhubung',
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textMuted),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceSubtle,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.sensors_off_rounded, color: AppColors.textMuted, size: 24),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Belum Ada Alat Terhubung',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Hubungkan unit SIGAS melalui menu Beranda untuk mengaktifkan pemantauan dan proteksi otomatis.',
                        style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    final unit = service.currentUnit;
    final isOnline = unit.isConnected;
    final isValveOpen = unit.isValveOpen;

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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'STATUS PENGAMAN GAS',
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
                  color: isOnline ? AppColors.accentLight : AppColors.warningLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  isOnline ? 'Aktif & Siaga' : 'Offline / Menunggu Alat',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: isOnline ? AppColors.accentDark : AppColors.warningDark,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          _buildSpecRow('Unit Pengaman', '${unit.name} (${unit.id})'),
          _buildSpecRow(
            'Koneksi Cloud',
            isOnline ? 'Online (Terkoneksi)' : 'Offline (Putus / Mati)',
            valColor: isOnline ? AppColors.accentDark : AppColors.danger,
          ),
          _buildSpecRow(
            'Katup Regulator',
            isValveOpen ? 'Terbuka (Gas Mengalir)' : 'Tertutup (Gas Diputus)',
            valColor: isValveOpen ? AppColors.accentDark : AppColors.danger,
          ),
          _buildSpecRow(
            'Sensor Gas MQ-6',
            unit.mq6Valid
                ? '${unit.gasPpm.round()} PPM${unit.sensorR0 > 0 ? ' • R0 ${unit.sensorR0.toStringAsFixed(1)}k' : ''}'
                : '${unit.gasPpm.round()} PPM (Sinyal Rendah)',
            valColor: unit.gasPpm < 200 ? AppColors.textPrimary : AppColors.warningDark,
          ),
          _buildSpecRow(
            'Sensor Suhu DHT22',
            (unit.dhtValid && unit.temperature > 0)
                ? '${unit.temperature.toStringAsFixed(1)} °C • ${unit.humidity.round()}% RH'
                : 'Belum Terhubung (NaN)',
            valColor: (unit.dhtValid && unit.temperature > 0) ? AppColors.textPrimary : AppColors.textMuted,
          ),
          _buildSpecRow(
            'Modul Waktu RTC',
            unit.rtcValid ? 'DS3231 Aktif' : 'Soft-Clock / NTP',
            valColor: unit.rtcValid ? AppColors.accentDark : AppColors.warningDark,
          ),

          const SizedBox(height: 14),

          // Tombol Uji Sambungan & Respon
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: service.isDiagnosticSuccess ? AppColors.accentDark : AppColors.primary,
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
                    ? 'Memeriksa Respon Alat...'
                    : service.isDiagnosticSuccess
                        ? 'Sistem Proteksi Siap & Normal'
                        : 'Uji Respon & Sambungan Alat',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),

          const SizedBox(height: 8),

          // Tombol Kalibrasi Sensor MQ-6 Jarak Jauh
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primaryDark,
                side: const BorderSide(color: AppColors.primary),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(vertical: 11),
              ),
              onPressed: () => service.calibrateMq6Sensor(),
              icon: const Icon(Icons.tune_rounded, size: 18),
              label: const Text(
                'Kalibrasi Ulang MQ-6 (Udara Bersih)',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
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
            color: Colors.black.withValues(alpha: 0.04),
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
          _buildSpecRow('Kecepatan Pemutusan Gas', '< 0.2 Detik (Seketika)', valColor: AppColors.primaryDark),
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

  Widget _buildSupportMenuButton({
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
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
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
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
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
            const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }

  Widget _buildUserProfileCard(BuildContext context) {
    final auth = authService!;
    final isGoogle = auth.currentUser?.providerData.any((p) => p.providerId == 'google.com') ?? false;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: AppColors.primaryLight,
            backgroundImage: auth.photoUrl != null ? NetworkImage(auth.photoUrl!) : null,
            child: auth.photoUrl == null
                ? Icon(
                    auth.isGuest ? Icons.person_outline_rounded : Icons.person_rounded,
                    color: AppColors.primaryDark,
                    size: 26,
                  )
                : null,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        auth.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    if (isGoogle) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.dangerLight,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'Google',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFFDC2626)),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  auth.email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Keluar Akun',
            icon: const Icon(Icons.logout_rounded, color: AppColors.danger, size: 20),
            onPressed: () {
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Konfirmasi Keluar', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  content: const Text('Apakah Anda yakin ingin keluar dari akun SIGAS?'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger, foregroundColor: Colors.white),
                      onPressed: () {
                        Navigator.pop(ctx);
                        auth.signOut();
                      },
                      child: const Text('Keluar'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildBusinessInfoCard(BuildContext context) {
    final auth = authService!;
    final profile = auth.userProfile;

    final businessName = profile?.businessName ?? 'Belum Diatur';
    final category = profile?.businessCategory ?? 'Warung Nasi / Warteg';
    final location = profile?.locationAddress ?? 'Sentra Kuliner UMKM';
    final lpgInfo = '${profile?.lpgType ?? "LPG 3 kg"} • ${profile?.lpgCount ?? 2} Tabung Aktif';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: AppColors.primarySubtle,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.storefront_rounded, color: AppColors.primary, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      businessName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      '$category • $location',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  side: const BorderSide(color: AppColors.primary),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                icon: const Icon(Icons.edit_outlined, size: 14, color: AppColors.primary),
                label: const Text('Edit', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary)),
                onPressed: () => EditBusinessProfileDialog.show(context, auth),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.propane_tank_outlined, size: 16, color: AppColors.textMuted),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  lpgInfo,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                ),
              ),
              if (profile?.phoneNumber.isNotEmpty ?? false) ...[
                const Icon(Icons.phone_outlined, size: 14, color: AppColors.textMuted),
                const SizedBox(width: 4),
                Text(
                  profile!.phoneNumber,
                  style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
