import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_config.dart';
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
    final lang = LanguageService.instance;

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

          Text(
            lang.t('PUSAT PENGATURAN DAPUR', 'KITCHEN SETTINGS CENTER'),
            style: const TextStyle(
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
          Text(
            lang.t('PUSAT BANTUAN & KESELAMATAN DAPUR', 'KITCHEN SAFETY & SUPPORT CENTER'),
            style: const TextStyle(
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
            title: lang.t('SOP Tindakan Cepat Saat Gas Bocor', 'Quick SOP for Gas Leaks'),
            subtitle: lang.t('Langkah pencegahan kebakaran wajib dipatuhi jika tercium bau gas', 'Fire prevention safety rules to follow if gas is smelled'),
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
            title: lang.t('Panggilan Cepat Damkar (113) & Teknisi', 'Emergency Hotlines & Tech Support'),
            subtitle: lang.t('Akses instan pemadam kebakaran, Pertamina 135, & servis SIGAS', 'Instant access to Fire Dept, Pertamina 135 & SIGAS service'),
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
            title: lang.t('Panduan Perawatan & Garansi Unit', 'Maintenance & Warranty Guide'),
            subtitle: lang.t('Garansi resmi aktif • Tips bersihkan debu/minyak sensor dapur', 'Official warranty active • Sensor cleaning & upkeep tips'),
            onTap: () {
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: Row(
                    children: [
                      const Icon(Icons.verified_rounded, color: AppColors.accent),
                      const SizedBox(width: 8),
                      Text(lang.t('Garansi & Pemeliharaan', 'Warranty & Maintenance'), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(lang.t('Status Garansi: AKTIF (1 Tahun)', 'Warranty Status: ACTIVE (1 Year)'), style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.accentDark)),
                      const SizedBox(height: 8),
                      Text(lang.t('• Bersihkan kisi ventilasi sensor gas MQ-6 menggunakan kuas kering lembut sebulan sekali.', '• Clean gas sensor ventilation grill with soft dry brush monthly.')),
                      const SizedBox(height: 4),
                      Text(lang.t('• Hindarkan sensor dari cipratan kuah minyak panas langsung.', '• Keep sensor away from direct hot oil and liquid splatters.')),
                      const SizedBox(height: 4),
                      Text(lang.t('• Periksa sambungan klem selang dan kinerja katup pengaman secara berkala setiap pergantian tabung LPG baru.', '• Inspect hose clamp fittings and safety valve operation during each LPG replacement.')),
                    ],
                  ),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx), child: Text(lang.t('Tutup', 'Close'))),
                  ],
                ),
              );
            },
          ),

          const SizedBox(height: 20),

          // Footer Komersial Bersih
          Center(
            child: Column(
              children: [
                Text(
                  'SIGAS Smart Gas Safety System • v${AppConfig.version}',
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 2),
                Text(
                  lang.t('Platform Proteksi Kebocoran LPG & Otomatisasi Katup Terintegrasi', 'Integrated LPG Leak Protection & Valve Automation Platform'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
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
    final lang = LanguageService.instance;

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
                Text(
                  lang.t('STATUS PENGAMAN GAS', 'GAS SAFETY STATUS'),
                  style: const TextStyle(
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
                  child: Text(
                    lang.t('Belum Terhubung', 'Not Connected'),
                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textMuted),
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
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        lang.t('Belum Ada Alat Terhubung', 'No Device Connected'),
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        lang.t(
                          'Hubungkan unit SIGAS melalui menu Beranda untuk mengaktifkan pemantauan dan proteksi otomatis.',
                          'Connect a SIGAS unit via Home to activate real-time monitoring and protection.',
                        ),
                        style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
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
              Text(
                lang.t('STATUS PENGAMAN GAS', 'GAS SAFETY STATUS'),
                style: const TextStyle(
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
                  isOnline
                      ? lang.t('Aktif & Siaga', 'Armed & Active')
                      : lang.t('Offline / Menunggu Alat', 'Offline / Standby'),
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

          _buildSpecRow(
            lang.t('Unit Pengaman', 'Safety Unit'),
            '${unit.name} (${unit.id})',
          ),
          _buildSpecRow(
            lang.t('Koneksi Cloud', 'Cloud Connection'),
            isOnline
                ? lang.t('Online (Terkoneksi)', 'Online (Connected)')
                : lang.t('Offline (Putus / Mati)', 'Offline (Disconnected)'),
            valColor: isOnline ? AppColors.accentDark : AppColors.danger,
          ),
          _buildSpecRow(
            lang.t('Katup Regulator', 'Regulator Valve'),
            isValveOpen
                ? lang.t('Terbuka (Gas Mengalir)', 'Open (Gas Flowing)')
                : lang.t('Tertutup (Gas Diputus)', 'Closed (Gas Cut Off)'),
            valColor: isValveOpen ? AppColors.accentDark : AppColors.danger,
          ),
          _buildSpecRow(
            lang.t('Detektor Kebocoran Gas', 'Gas Leak Detector'),
            unit.mq6Valid
                ? '${unit.gasPpm.round()} PPM • ${lang.t("Terkalibrasi", "Calibrated")}'
                : '${unit.gasPpm.round()} PPM (${lang.t("Siaga", "Standby")})',
            valColor: unit.gasPpm < 200 ? AppColors.textPrimary : AppColors.warningDark,
          ),
          _buildSpecRow(
            lang.t('Sensor Suhu Dapur', 'Kitchen Temp Sensor'),
            (unit.dhtValid && unit.temperature > 0)
                ? '${unit.temperature.toStringAsFixed(1)} °C • ${unit.humidity.round()}% RH'
                : lang.t('Belum Terhubung', 'Not Connected'),
            valColor: (unit.dhtValid && unit.temperature > 0) ? AppColors.textPrimary : AppColors.textMuted,
          ),
          _buildSpecRow(
            lang.t('Modul Jam Operasional', 'Operational Clock Module'),
            unit.rtcValid ? lang.t('Otomatis Aktif', 'Auto Clock Active') : 'Soft-Clock / NTP',
            valColor: unit.rtcValid ? AppColors.accentDark : AppColors.warningDark,
          ),

          const SizedBox(height: 14),

          // Tombol Uji Respon & Kalibrasi Otomatis (1 Tombol Pintar Menyeluruh)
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
                    ? lang.t('Menguji Respon & Kalibrasi Sensor...', 'Testing Response & Calibrating...')
                    : service.isDiagnosticSuccess
                        ? lang.t('Sistem Siaga & Terkalibrasi', 'System Armed & Calibrated')
                        : lang.t('Uji Respon & Kalibrasi Otomatis', 'Test Response & Auto Calibrate'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSafetyStandardsCard() {
    final lang = LanguageService.instance;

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
          Text(
            lang.t('STANDAR KESELAMATAN OTOMATIS', 'AUTOMATIC SAFETY STANDARDS'),
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
              color: AppColors.primaryDark,
            ),
          ),
          const SizedBox(height: 12),
          _buildSpecRow(lang.t('Peringatan Rembesan Gas', 'Gas Seepage Warning'), '200 PPM', valColor: AppColors.warningDark),
          _buildSpecRow(lang.t('Tutup Otomatis Kebocoran', 'Auto Cut-Off Gas Leak'), '400 PPM', valColor: AppColors.danger),
          _buildSpecRow(lang.t('Ambang Tindakan Kritis', 'Critical Action Threshold'), lang.t('1.000 PPM (~5% LEL)', '1,000 PPM (~5% LEL)'), valColor: AppColors.danger),
          _buildSpecRow(lang.t('Tutup Otomatis Suhu Panas', 'High Temp Auto Cut-Off'), '55.0 °C', valColor: AppColors.danger),
          _buildSpecRow(lang.t('Kecepatan Pemutusan Gas', 'Gas Cut-Off Speed'), lang.t('< 0.2 Detik (Seketika)', '< 0.2 Seconds (Instant)'), valColor: AppColors.primaryDark),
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
    final lang = LanguageService.instance;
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
            tooltip: lang.t('Keluar Akun', 'Sign Out'),
            icon: const Icon(Icons.logout_rounded, color: AppColors.danger, size: 20),
            onPressed: () {
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: Text(lang.t('Konfirmasi Keluar', 'Confirm Sign Out'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  content: Text(lang.t('Apakah Anda yakin ingin keluar dari akun SIGAS?', 'Are you sure you want to sign out from SIGAS?')),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx), child: Text(lang.t('Batal', 'Cancel'))),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger, foregroundColor: Colors.white),
                      onPressed: () {
                        Navigator.pop(ctx);
                        auth.signOut();
                      },
                      child: Text(lang.t('Keluar', 'Sign Out')),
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
    final lang = LanguageService.instance;
    final auth = authService!;
    final profile = auth.userProfile;

    final businessName = profile?.businessName ?? lang.t('Belum Diatur', 'Not Configured');
    final category = profile?.businessCategory ?? lang.t('Warung Nasi / Warteg', 'Food Stall / Eatery');
    final location = profile?.locationAddress ?? lang.t('Sentra Kuliner UMKM', 'SME Culinary Center');
    final lpgInfo = '${profile?.lpgType ?? "LPG 3 kg"} • ${profile?.lpgCount ?? 2} ${lang.t("Tabung Aktif", "Active Tanks")}';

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
                label: Text(lang.t('Edit', 'Edit'), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary)),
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
