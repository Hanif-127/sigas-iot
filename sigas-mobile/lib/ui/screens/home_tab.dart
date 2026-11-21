import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../models/kitchen_unit.dart';
import '../../services/auth_service.dart';
import '../../services/sigas_service.dart';
import '../../services/language_service.dart';
import '../widgets/circular_gas_gauge.dart';
import '../widgets/sensor_metrics_row.dart';
import '../widgets/valve_control_card.dart';
import '../widgets/hierarchy_card.dart';
import '../widgets/wifi_setup_wizard_dialog.dart';
import 'qr_scanner_screen.dart';

/// Tab 1: Beranda / Pemantauan Telemetri Real-time Dapur
/// Light Mode dengan Aksen Hijau Emerald + Biru IoT, Multi-Perangkat Switcher, & Manajemen Nama/Ikon.
class HomeTab extends StatelessWidget {
  final SigasService service;
  final AuthService? authService;
  final VoidCallback? onSwitchToRealAccount;

  const HomeTab({
    super.key,
    required this.service,
    this.authService,
    this.onSwitchToRealAccount,
  });

  @override
  Widget build(BuildContext context) {
    if (!service.hasDevices) {
      return _buildEmptyDevicesView(context);
    }

    final unit = service.currentUnit;
    final isEmergency = unit.safetyState == SystemSafetyState.emergency;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (service.isGuestMode) ...[
            _buildGuestSimulationBanner(context),
            const SizedBox(height: 12),
          ],

          // 1. Profil Kios & Pengalih Perangkat Aktif
          _buildKitchenProfileCard(context, unit),

          if (service.hasOwnershipMismatch(unit.id)) ...[
            const SizedBox(height: 12),
            _buildOwnershipMismatchBanner(context, unit),
          ],

          const SizedBox(height: 14),

          // 2. Banner Status Dapur (Normal vs Darurat)
          _buildStatusBanner(context, unit, isEmergency),

          const SizedBox(height: 14),

          // 5. Circular Gas Gauge 270 Derajat
          CircularGasGauge(
            gasPpm: unit.gasPpm,
            isEmergency: isEmergency,
            isConnected: unit.isConnected,
          ),

          const SizedBox(height: 14),

          // 6. Sensor Suhu & Kelembapan
          SensorMetricsRow(
            temperature: unit.temperature,
            humidity: unit.humidity,
            isConnected: unit.isConnected,
            dhtValid: unit.dhtValid,
          ),

          const SizedBox(height: 14),

          // 6b. Banner Ringkas Smart Timer Masak (Tampil saat Timer Aktif / Baru Selesai)
          if (unit.timerActive || unit.timerExpired) ...[
            _buildActiveCookingTimerBanner(unit),
            const SizedBox(height: 14),
          ],

          // 7. Kendali Katup Gas Manual
          ValveControlCard(
            valveStatus: unit.valveStatus,
            isEmergency: isEmergency,
            latency: unit.lastLatency,
            onToggle: () => service.toggleValveManual(),
          ),

          const SizedBox(height: 14),

          // 6. Hirarki 3 Lapis Perlindungan
          HierarchyCard(
            currentState: unit.safetyState,
            closeTime: unit.closeTime,
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  /// Banner Ringkas Smart Timer Masak (Tampil saat Timer sedang berjalan atau baru selesai)
  Widget _buildActiveCookingTimerBanner(KitchenUnit unit) {
    final lang = LanguageService.instance;
    final bool isExpired = unit.timerExpired && !unit.timerActive;
    final Color accentColor = isExpired
        ? AppColors.warning
        : (unit.timerPaused ? AppColors.warning : AppColors.primaryAccent);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accentColor, width: 1.4),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              isExpired ? Icons.alarm_off_rounded : Icons.timer_rounded,
              color: accentColor,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isExpired
                      ? lang.t('Timer Masak Selesai (00:00)', 'Cooking Timer Expired (00:00)')
                      : '${lang.t("Timer Masak Aktif", "Cooking Timer Active")} • ${unit.formattedTimer}',
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isExpired
                      ? lang.t('Aliran gas ditutup otomatis. Buka kembali aliran bila ingin memasak kembali.', 'Gas flow closed automatically. Reopen valve to resume cooking.')
                      : (unit.timerPaused
                          ? lang.t('Hitung mundur dijeda sementara', 'Countdown paused')
                          : lang.t('Katup akan ditutup otomatis saat mencapai 00:00', 'Valve will close automatically at 00:00')),
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (unit.timerActive)
            IconButton(
              tooltip: unit.timerPaused ? lang.t('Lanjutkan Timer', 'Resume Timer') : lang.t('Jeda Timer', 'Pause Timer'),
              visualDensity: VisualDensity.compact,
              onPressed: () => service.pauseOrResumeCookingTimer(),
              icon: Icon(
                unit.timerPaused ? Icons.play_circle_fill_rounded : Icons.pause_circle_filled_rounded,
                color: accentColor,
                size: 28,
              ),
            )
          else if (isExpired)
            TextButton(
              onPressed: () => service.acknowledgeTimerExpired(),
              child: Text(
                lang.t('Tutup Info', 'Dismiss'),
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ),
        ],
      ),
    );
  }

  /// Kartu Profil Kios & Header Perangkat Aktif
  Widget _buildKitchenProfileCard(BuildContext context, KitchenUnit unit) {
    final hasMultiple = service.allUnits.length > 1;
    final lang = LanguageService.instance;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              // Avatar Ikon Perangkat
              GestureDetector(
                onTap: () => _showRenameDialog(context, unit, service.selectedUnitIndex),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    unit.iconData,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Info Nama & ID Unit (lebar penuh agar nama kompor terbaca utuh)
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => _showDeviceManagementSheet(context),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              unit.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          if (hasMultiple) ...[
                            const SizedBox(width: 2),
                            const Icon(
                              Icons.arrow_drop_down_rounded,
                              color: AppColors.textSecondary,
                              size: 20,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceSubtle,
                              borderRadius: BorderRadius.circular(5),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Text(
                              unit.id,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: AppColors.accent,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              lang.t(
                                unit.category,
                                unit.category == 'Tabung LPG 3 kg • Dapur Masak Utama'
                                    ? '3 kg LPG Tank • Main Cooking Kitchen'
                                    : unit.category,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // Badge Status Aktif / Offline
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: unit.isConnected ? AppColors.accentLight : AppColors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.circle,
                      color: unit.isConnected ? AppColors.accent : AppColors.textMuted,
                      size: 7,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      unit.isConnected ? lang.t('Aktif', 'Online') : 'Offline',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: unit.isConnected ? AppColors.accentDark : AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => _showDeviceManagementSheet(context),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: unit.isStaff ? AppColors.warningLight : AppColors.accentLight,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            unit.isStaff ? lang.t('Karyawan', 'Staff') : lang.t('Pemilik', 'Owner'),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: unit.isStaff ? AppColors.warningDark : AppColors.accentDark,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            lang.t('Ketuk untuk kelola & pindah unit', 'Tap to manage & switch units'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted, fontWeight: FontWeight.w500),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (!unit.isStaff) ...[
                const SizedBox(width: 6),
                IconButton(
                  tooltip: lang.t('Ganti Nama & Ikon', 'Rename & Change Icon'),
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                  icon: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceSubtle,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Icon(
                      Icons.edit_outlined,
                      color: AppColors.textSecondary,
                      size: 15,
                    ),
                  ),
                  onPressed: () => _showRenameDialog(context, unit, service.selectedUnitIndex),
                ),
              ],
              const SizedBox(width: 4),
              IconButton(
                tooltip: lang.t('Tambah Perangkat', 'Add Device'),
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                icon: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceSubtle,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Icon(
                    Icons.add_rounded,
                    color: AppColors.primary,
                    size: 16,
                  ),
                ),
                onPressed: () => _showAddDeviceChoiceModal(context),
              ),
            ],
          ),
        ],
      ),
    );
  }



  Widget _buildInfoStatusBanner({
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required Color borderColor,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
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
        ],
      ),
    );
  }

  /// Banner Status Dapur Dinamis (Darurat / Offline / Waspada / Timer / Jadwal / Manual / Normal)
  Widget _buildStatusBanner(BuildContext context, KitchenUnit unit, bool isEmergency) {
    final lang = LanguageService.instance;

    // 1. Kondisi Darurat Kebocoran Gas / Overheat Nyata
    if (isEmergency) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.danger,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: AppColors.danger.withValues(alpha: 0.25),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.warning_rounded, color: Colors.white, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        lang.t('Katup Ditutup Otomatis!', 'Valve Cut Off Automatically!'),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        lang.t('Periksa penyebab sebelum membuka kembali katup', 'Inspect hazards before reopening valve'),
                        style: const TextStyle(fontSize: 11, color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white70),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    ),
                    onPressed: () => service.muteBuzzer(),
                    icon: Icon(
                      unit.isBuzzerMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                      size: 16,
                    ),
                    label: Text(
                      unit.isBuzzerMuted ? lang.t('Dibisukan', 'Muted') : lang.t('Bisukan', 'Mute'),
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.danger,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    ),
                    onPressed: () => service.resetSystemAfterEmergency(),
                    icon: const Icon(Icons.restart_alt_rounded, size: 16),
                    label: Text(lang.t('Reset Normal', 'Reset Normal'), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // 2. Perangkat Offline / Belum Mengirim Heartbeat Terbaru
    if (!unit.isConnected) {
      return _buildInfoStatusBanner(
        icon: Icons.wifi_off_rounded,
        iconColor: AppColors.warningDark,
        iconBg: AppColors.warningLight,
        borderColor: AppColors.warningBorder,
        title: lang.t('Perangkat Sedang Offline', 'Device is Offline'),
        subtitle: lang.t(
          'Belum menerima sinyal terbaru dari ${unit.id}. Pastikan unit menyala & terhubung Wi-Fi.',
          'No recent signal from ${unit.id}. Ensure unit is powered on & Wi-Fi connected.',
        ),
      );
    }

    // 3. Kondisi Waspada Rembesan Gas (200-399 PPM) atau Suhu Panas (45-54.9 C)
    if (unit.safetyState == SystemSafetyState.warning ||
        unit.isGasWarning ||
        (unit.dhtValid && unit.isTempWarning)) {
      return _buildInfoStatusBanner(
        icon: Icons.error_outline_rounded,
        iconColor: AppColors.warningDark,
        iconBg: AppColors.warningLight,
        borderColor: AppColors.warningBorder,
        title: lang.t('Waspada Rembesan Gas / Panas!', 'Gas Leak / Overheat Warning!'),
        subtitle: lang.t(
          'Terbaca ${unit.gasPpm.round()} PPM${unit.dhtValid ? ' (${unit.temperature.toStringAsFixed(1)}°C)' : ''}. Segera periksa selang, regulator & ventilasi.',
          'Reading ${unit.gasPpm.round()} PPM${unit.dhtValid ? ' (${unit.temperature.toStringAsFixed(1)}°C)' : ''}. Check hoses, regulator & ventilation immediately.',
        ),
      );
    }

    // 4. Katup Terkunci Otomatis oleh Timer Masak (00:00)
    if (unit.timerExpired && !unit.isValveOpen) {
      return _buildInfoStatusBanner(
        icon: Icons.alarm_off_rounded,
        iconColor: AppColors.warningDark,
        iconBg: AppColors.warningLight,
        borderColor: AppColors.warningBorder,
        title: lang.t('Timer Selesai — Katup Tertutup', 'Timer Expired — Valve Closed'),
        subtitle: lang.t(
          'Hitungan mundur mencapai 00:00. Buka switch di bawah bila ingin memasak kembali.',
          'Countdown reached 00:00. Toggle switch below to resume cooking.',
        ),
      );
    }

    // 5. Katup Terkunci Otomatis Sesuai Jadwal Toko
    if (unit.safetyState == SystemSafetyState.scheduled && !unit.isValveOpen) {
      return _buildInfoStatusBanner(
        icon: Icons.lock_clock_rounded,
        iconColor: AppColors.primaryDark,
        iconBg: AppColors.primaryLight,
        borderColor: AppColors.border,
        title: '${lang.t("Terkunci Jadwal", "Schedule Locked")} (${lang.formatClock(unit.openTime)}–${lang.formatClock(unit.closeTime)})',
        subtitle: lang.t(
          'Sistem mengunci gas otomatis di luar jam buka toko. Bisa dibuka manual dari tombol di bawah.',
          'System locked gas outside operating hours. Can be reopened manually using the switch below.',
        ),
      );
    }

    // 6. Katup Dimatikan Manual oleh Pengguna (Kondisi Aman)
    if (!unit.isValveOpen) {
      return _buildInfoStatusBanner(
        icon: Icons.power_settings_new_rounded,
        iconColor: AppColors.primary,
        iconBg: AppColors.primary.withValues(alpha: 0.1),
        borderColor: AppColors.border,
        title: lang.t('Katup Gas Dimatikan Manual', 'Gas Valve Turned Off Manually'),
        subtitle: lang.t(
          'Aliran gas regulator dimatikan. Tekan switch di bawah untuk membuka kembali.',
          'Regulator valve is closed. Toggle switch below to reopen.',
        ),
      );
    }

    // 7. Kondisi Normal / Aman
    return _buildInfoStatusBanner(
      icon: Icons.check_circle_outline_rounded,
      iconColor: AppColors.accentDark,
      iconBg: AppColors.accentLight,
      borderColor: Colors.transparent,
      title: lang.t('Status Dapur: Aman & Terkendali', 'Kitchen Status: Safe & Protected'),
      subtitle: lang.t(
        'Alat pengaman gas aktif memantau dapur Anda secara real-time.',
        'Gas safety unit is actively monitoring your kitchen in real-time.',
      ),
    );
  }



  /// Tampilan Beranda Kosong saat Akun Belum Memiliki Perangkat (Onboarding)
  Widget _buildEmptyDevicesView(BuildContext context) {
    final lang = LanguageService.instance;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 10),

          // Visual Icon Shield Sensors
          Container(
            padding: const EdgeInsets.all(22),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primarySubtle, AppColors.accentSubtle],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.sensors_rounded,
              size: 54,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 20),

          Text(
            lang.t('Belum Ada Perangkat Terhubung', 'No Connected Devices'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: AppColors.textPrimary,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            lang.t(
              'Hubungkan unit pengaman gas IoT Anda untuk mulai memantau kebocoran tabung LPG, suhu kompor, dan kontrol proteksi katup secara real-time.',
              'Connect your IoT gas safety unit to start real-time monitoring of LPG leaks, stove temperatures, and automatic valve protection.',
            ),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 24),

          // Shortcut Actions (Pindai QR vs Input PIN)
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.qr_code_scanner_rounded, size: 20),
                  label: Text(
                    lang.t('Pindai QR Alat', 'Scan Device QR'),
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (ctx) => QrScannerScreen(sigasService: service),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.accent,
                    side: const BorderSide(color: AppColors.accent, width: 1.5),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.pin_rounded, size: 20),
                  label: Text(
                    lang.t('Input ID & PIN', 'Enter ID & PIN'),
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                  ),
                  onPressed: () => _showManualPairModal(context),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Tombol Panduan Wizard Setup Wi-Fi Unit Baru (SIGAS-Setup / 192.168.4.1)
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primaryDark,
                backgroundColor: AppColors.primarySubtle.withValues(alpha: 0.55),
                side: BorderSide(color: AppColors.primary.withValues(alpha: 0.35)),
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.wifi_tethering_rounded, size: 19),
              label: Text(
                lang.t(
                  'Baru Beli Alat? Setup Wi-Fi Unit (192.168.4.1)',
                  'New Hardware? Setup Unit Wi-Fi (192.168.4.1)',
                ),
                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
              ),
              onPressed: () async {
                final proceed = await WifiSetupWizardDialog.show(context);
                if (proceed == true && context.mounted) {
                  _showManualPairModal(context);
                }
              },
            ),
          ),

          const SizedBox(height: 12),

          // Banner Penjelasan Multi-Device
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.devices_other_rounded,
                        color: AppColors.primaryDark,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        lang.t('1 Akun untuk Banyak Perangkat', '1 Account for Multiple Units'),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  lang.t(
                    'Anda dapat menambahkan lebih dari satu alat pengaman gas di akun yang sama. Sangat praktis untuk dapur dengan banyak kompor, warung cabang, maupun sentra kuliner.',
                    'You can add more than one gas safety unit to the same account. Perfect for kitchens with multiple burners, branches, or food courts.',
                  ),
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  /// Modal Pilihan Tambah Perangkat: Scan QR vs Manual ID + PIN
  void _showAddDeviceChoiceModal(BuildContext context) {
    final lang = LanguageService.instance;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Material(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              lang.t('Tambah Perangkat Pengaman', 'Add Safety Unit'),
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              lang.t(
                'Pilih metode untuk menghubungkan unit pengaman gas Anda:',
                'Choose a method to pair your gas safety unit:',
              ),
              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 18),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              tileColor: AppColors.surfaceSubtle,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: AppColors.border),
              ),
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.qr_code_scanner_rounded, color: AppColors.primaryDark),
              ),
              title: Text(
                lang.t('Pindai Stiker QR', 'Scan QR Sticker'),
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
              ),
              subtitle: Text(
                lang.t('Paling cepat, scan barcode stiker di bodi fisik alat', 'Fastest, scan QR barcode on the device body'),
                style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
              ),
              trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (c) => QrScannerScreen(sigasService: service),
                  ),
                );
              },
            ),
            const SizedBox(height: 10),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              tileColor: AppColors.surfaceSubtle,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: AppColors.border),
              ),
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.accentLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.pin_rounded, color: AppColors.accent),
              ),
              title: Text(
                lang.t('Hubungkan Manual (ID & PIN)', 'Connect Manually (ID & PIN)'),
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
              ),
              subtitle: Text(
                lang.t('Ketik ID Unit, PIN 6 digit, dan beri nama kustom', 'Type Unit ID, 6-digit PIN, and custom name'),
                style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
              ),
              trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
              onTap: () {
                Navigator.pop(ctx);
                _showManualPairModal(context);
              },
            ),
            const SizedBox(height: 10),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              tileColor: AppColors.primarySubtle.withValues(alpha: 0.45),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: AppColors.primary.withValues(alpha: 0.25)),
              ),
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.wifi_tethering_rounded, color: AppColors.primaryDark),
              ),
              title: Text(
                lang.t('Setup Wi-Fi Unit Baru (192.168.4.1)', 'New Unit Wi-Fi Setup (192.168.4.1)'),
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
              ),
              subtitle: Text(
                lang.t(
                  'Panduan sambungkan unit SIGAS ke Wi-Fi dapur (SIGAS-Setup)',
                  'Step-by-step guide to connect SIGAS unit to kitchen Wi-Fi',
                ),
                style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
              ),
              trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
              onTap: () async {
                Navigator.pop(ctx);
                final proceed = await WifiSetupWizardDialog.show(context);
                if (proceed == true && context.mounted) {
                  _showManualPairModal(context);
                }
              },
            ),
            const SizedBox(height: 8),
          ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Banner penanda Mode Simulasi / Tamu agar pengguna baru tahu unit demo bersifat offline
  Widget _buildGuestSimulationBanner(BuildContext context) {
    final lang = LanguageService.instance;
    final switchCallback = onSwitchToRealAccount ?? (authService != null ? () => authService!.signOut() : null);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.warningLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.science_rounded, color: AppColors.warningDark, size: 18),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  lang.t('Mode Simulasi / Tamu Aktif', 'Simulation / Guest Mode Active'),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppColors.warningDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            lang.t(
              'Unit demo seperti "Warung Rames" memakai data simulasi offline dan tidak terhubung ke perangkat ESP32 sungguhan.',
              'Demo units like "Warung Rames" use offline simulated data and are not connected to physical ESP32 hardware.',
            ),
            style: const TextStyle(
              fontSize: 11.5,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
          if (switchCallback != null) ...[
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.warningDark,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  textStyle: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
                ),
                onPressed: switchCallback,
                icon: const Icon(Icons.login_rounded, size: 15),
                label: Text(lang.t('Masuk Akun Asli', 'Sign In Real Account')),
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Sheet Pemilih & Pengelola Perangkat Aktif
  void _showDeviceManagementSheet(BuildContext context) {
    final lang = LanguageService.instance;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(20),
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.75),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    lang.t('Kelola Perangkat Saya', 'Manage My Units'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  icon: const Icon(Icons.add, size: 16),
                  label: Text(lang.t('Tambah Baru', 'Add New'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  onPressed: () {
                    Navigator.pop(ctx);
                    _showAddDeviceChoiceModal(context);
                  },
                ),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                shrinkWrap: true,
                physics: const BouncingScrollPhysics(),
                itemCount: service.allUnits.length,
                itemBuilder: (context, idx) {
                  final u = service.allUnits[idx];
                  final isCurrent = service.selectedUnitIndex == idx;
                  return InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () {
                      service.selectUnit(idx);
                      Navigator.pop(ctx);
                    },
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isCurrent ? const Color(0xFFF0FDF4) : AppColors.surfaceSubtle,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isCurrent ? AppColors.primary : AppColors.border,
                          width: isCurrent ? 1.5 : 1.0,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: isCurrent ? AppColors.primaryLight : Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  u.iconData,
                                  size: 20,
                                  color: isCurrent ? AppColors.primaryDark : AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      u.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w800,
                                        color: isCurrent ? AppColors.primaryDark : AppColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Wrap(
                                      spacing: 5,
                                      runSpacing: 4,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                                          decoration: BoxDecoration(
                                            color: isCurrent ? AppColors.primaryLight : Colors.white,
                                            borderRadius: BorderRadius.circular(6),
                                            border: Border.all(color: AppColors.border),
                                          ),
                                          child: Text(
                                            u.id,
                                            style: TextStyle(
                                              fontSize: 9.5,
                                              fontWeight: FontWeight.bold,
                                              color: isCurrent ? AppColors.primaryDark : AppColors.accent,
                                            ),
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                                          decoration: BoxDecoration(
                                            color: u.isStaff ? AppColors.warningLight : AppColors.accentLight,
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            u.isStaff
                                                ? lang.t('Karyawan', 'Staff')
                                                : lang.t('Pemilik', 'Owner'),
                                            style: TextStyle(
                                              fontSize: 9.5,
                                              fontWeight: FontWeight.w700,
                                              color: u.isStaff ? AppColors.warningDark : AppColors.accentDark,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              if (isCurrent)
                                const Padding(
                                  padding: EdgeInsets.only(left: 6),
                                  child: Icon(Icons.check_circle_rounded, color: AppColors.primary, size: 20),
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${lang.t("Gas", "Gas")}: ${u.gasPpm.round()} PPM • ${lang.t("Suhu", "Temp")}: ${u.dhtValid && u.temperature > 0 ? '${u.temperature.toStringAsFixed(0)}°C' : '--°C'} • ${u.isValveOpen ? lang.t('Katup Buka', 'Valve Open') : lang.t('Katup Tutup', 'Valve Closed')}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.shield_outlined, size: 18, color: AppColors.primary),
                                tooltip: lang.t('Akses & Peran Unit', 'Unit Access & Roles'),
                                visualDensity: VisualDensity.compact,
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                                onPressed: () {
                                  Navigator.pop(ctx);
                                  _showUnitSecurityDialog(context, u, idx);
                                },
                              ),
                              if (!u.isStaff)
                                IconButton(
                                  icon: const Icon(Icons.edit_outlined, size: 18, color: AppColors.accent),
                                  tooltip: lang.t('Ganti Nama & Ikon', 'Rename & Change Icon'),
                                  visualDensity: VisualDensity.compact,
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                                  onPressed: () {
                                    Navigator.pop(ctx);
                                    _showRenameDialog(context, u, idx);
                                  },
                                ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.danger),
                                tooltip: lang.t('Putuskan Perangkat', 'Disconnect Unit'),
                                visualDensity: VisualDensity.compact,
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                                onPressed: () {
                                  _showDeleteConfirmDialog(context, u, idx, ctx);
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  /// Dialog Konfirmasi Hapus Perangkat
  void _showDeleteConfirmDialog(BuildContext context, KitchenUnit unit, int index, BuildContext sheetContext) {
    final lang = LanguageService.instance;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Row(
          children: [
            const Icon(Icons.warning_amber_rounded, color: AppColors.danger, size: 22),
            const SizedBox(width: 8),
            Text(lang.t('Hapus Perangkat?', 'Remove Unit?'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
        content: Text(
          lang.t(
            'Apakah Anda yakin ingin menghapus dan memutuskan "${unit.name}" (${unit.id}) dari akun ini?',
            'Are you sure you want to remove and disconnect "${unit.name}" (${unit.id}) from this account?',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(lang.t('Batal', 'Cancel')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(ctx);
              if (sheetContext.mounted) {
                Navigator.pop(sheetContext);
              }
              service.unpairUnit(index);
            },
            child: Text(lang.t('Ya, Hapus', 'Yes, Remove')),
          ),
        ],
      ),
    );
  }

  /// Modal Ganti Nama & Ikon Perangkat (Khusus Pemilik)
  void _showRenameDialog(BuildContext context, KitchenUnit unit, int index) {
    final lang = LanguageService.instance;
    if (unit.isStaff) {
      service.showToast(
        lang.t('Akses Dibatasi', 'Access Restricted'),
        lang.t(
          'Hanya Pemilik yang dapat mengubah nama dan ikon perangkat.',
          'Only the Owner can rename or change the device icon.',
        ),
        type: 'warning',
      );
      return;
    }
    final nameCtrl = TextEditingController(text: unit.name);
    final categoryCtrl = TextEditingController(text: unit.category);
    String selectedIconKey = unit.iconKey;

    final availableIcons = [
      {'key': 'stove', 'name': lang.t('Kompor', 'Stove'), 'icon': Icons.soup_kitchen_rounded},
      {'key': 'wok', 'name': lang.t('Wok', 'Wok'), 'icon': Icons.restaurant_rounded},
      {'key': 'grill', 'name': lang.t('Grill', 'Grill'), 'icon': Icons.outdoor_grill_rounded},
      {'key': 'store', 'name': lang.t('Warung', 'Shop'), 'icon': Icons.storefront_rounded},
      {'key': 'bakery', 'name': lang.t('Oven', 'Oven'), 'icon': Icons.bakery_dining_rounded},
      {'key': 'cafe', 'name': lang.t('Kafe', 'Cafe'), 'icon': Icons.local_cafe_rounded},
      {'key': 'tank', 'name': lang.t('Tabung', 'Cylinder'), 'icon': Icons.propane_tank_rounded},
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Container(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Icon(Icons.edit_note_rounded, color: AppColors.primary, size: 24),
                    const SizedBox(width: 8),
                    Text(
                      '${lang.t("Edit Nama & Ikon", "Edit Name & Icon")} (${unit.id})',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  lang.t(
                    'Ubah nama perangkat dan pilih ikon agar mudah dikenali di dashboard.',
                    'Change unit name and choose icon for quick identification on dashboard.',
                  ),
                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 16),

                // Nama Perangkat
                TextField(
                  controller: nameCtrl,
                  decoration: InputDecoration(
                    labelText: lang.t('Nama Perangkat', 'Unit Name'),
                    hintText: lang.t('Misal: Kompor Wok Utama', 'e.g. Main Wok Burner'),
                    filled: true,
                    fillColor: AppColors.surfaceSubtle,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    prefixIcon: const Icon(Icons.label_outline_rounded, size: 20),
                  ),
                ),
                const SizedBox(height: 12),

                // Kategori Perangkat
                TextField(
                  controller: categoryCtrl,
                  decoration: InputDecoration(
                    labelText: lang.t('Kategori / Lokasi', 'Category / Location'),
                    hintText: lang.t('Misal: Tabung LPG 3 kg • Dapur Masak', 'e.g. LPG 3kg • Cooking Kitchen'),
                    filled: true,
                    fillColor: AppColors.surfaceSubtle,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    prefixIcon: const Icon(Icons.category_outlined, size: 20),
                  ),
                ),
                const SizedBox(height: 14),

                // Pilihan Ikon
                Text(
                  lang.t('PILIH IKON PERANGKAT', 'CHOOSE UNIT ICON'),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    children: availableIcons.map((item) {
                      final isSelected = selectedIconKey == item['key'];
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () {
                            setModalState(() {
                              selectedIconKey = item['key'] as String;
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            decoration: BoxDecoration(
                              color: isSelected ? AppColors.primaryLight : AppColors.surfaceSubtle,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected ? AppColors.primary : AppColors.border,
                                width: isSelected ? 1.6 : 1.0,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  item['icon'] as IconData,
                                  size: 18,
                                  color: isSelected ? AppColors.primaryDark : AppColors.textSecondary,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  item['name'] as String,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                                    color: isSelected ? AppColors.primaryDark : AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 18),

                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () async {
                      final newName = nameCtrl.text.trim();
                      final newCat = categoryCtrl.text.trim();
                      if (newName.isEmpty) return;

                      await service.updateUnitInfo(
                        index,
                        name: newName,
                        category: newCat.isNotEmpty ? newCat : null,
                        iconKey: selectedIconKey,
                      );
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                    child: Text(lang.t('Simpan Perubahan', 'Save Changes'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  ),
                ),
                const SizedBox(height: 10),

                // Tombol Hapus / Putuskan Perangkat
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: TextButton.icon(
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.danger,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.delete_outline_rounded, size: 18),
                    label: Text(
                      lang.t('Hapus / Putuskan Perangkat', 'Remove / Disconnect Unit'),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                    onPressed: () {
                      _showDeleteConfirmDialog(context, unit, index, ctx);
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Banner Peringatan Ketidaksesuaian UID Kepemilikan Cloud (Mismatch)
  Widget _buildOwnershipMismatchBanner(BuildContext context, KitchenUnit unit) {
    final lang = LanguageService.instance;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.dangerLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.danger.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.gpp_maybe_rounded, color: AppColors.dangerDark, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  lang.t('Akses Cloud Unit Belum Sinkron', 'Cloud Ownership Sync Issue'),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppColors.dangerDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            lang.t(
              'UID akun Anda sekarang berbeda dengan owner_uid unit ${unit.id} di server Firebase, sehingga perintah katup/jadwal ditolak server. Periksa status kepemilikan lewat tombol di bawah.',
              'Your current UID does not match the Firebase owner_uid for ${unit.id}, so commands/schedules are rejected. Inspect unit access below.',
            ),
            style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary, height: 1.4),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.dangerDark,
                side: BorderSide(color: AppColors.danger.withValues(alpha: 0.5)),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              ),
              onPressed: () => _showUnitSecurityDialog(context, unit, service.selectedUnitIndex),
              icon: const Icon(Icons.shield_outlined, size: 15),
              label: Text(lang.t('Cek Akses Unit', 'Inspect Access'), style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  /// Modal Keamanan PIN Tetap, Hak Akses Pemilik/Karyawan, Transfer Peran & Daftar Anggota Unit
  void _showUnitSecurityDialog(BuildContext context, KitchenUnit unit, int index) {
    final lang = LanguageService.instance;
    bool allowStaff = false;
    bool loadedMeta = false;
    bool isSavingAccess = false;
    String? accessError;
    UnitCloudAccessStatus? accessStatus;
    List<Map<String, dynamic>> members = const [];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          if (!loadedMeta) {
            loadedMeta = true;
            service.inspectUnitCloudAccess(index).then((status) {
              if (!ctx.mounted) return;
              setModalState(() {
                accessStatus = status;
                allowStaff = status.allowStaffPairing;
                members = status.members;
                if (status.errorMessage != null) {
                  accessError = status.errorMessage;
                }
              });
            });
          }

          final liveUnit = (index >= 0 && index < service.allUnits.length)
              ? service.allUnits[index]
              : unit;
          final currentUid = service.activeUserId;
          final hasMismatch = accessStatus?.hasOwnerMismatch ?? false;
          final cloudOwnerUid = accessStatus?.cloudOwnerUid ?? '';
          final isVerifiedCloudOwner = !liveUnit.isStaff && !hasMismatch;

          return Container(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.shield_rounded, color: AppColors.primary, size: 22),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${lang.t("Akses & Peran", "Access & Roles")} (${liveUnit.id})',
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: liveUnit.isStaff ? AppColors.warningLight : AppColors.accentLight,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          liveUnit.isStaff
                              ? lang.t('Karyawan (Staf)', 'Staff Role')
                              : lang.t('Pemilik (Owner)', 'Owner Role'),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: liveUnit.isStaff ? AppColors.warningDark : AppColors.accentDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  if (hasMismatch) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.dangerLight,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.danger.withValues(alpha: 0.4)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.warning_amber_rounded, color: AppColors.dangerDark, size: 18),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  lang.t(
                                    'Ketidakcocokan Pemilik di Cloud (${liveUnit.id})',
                                    'Cloud Owner Mismatch (${liveUnit.id})',
                                  ),
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.dangerDark,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            lang.t(
                              'Server Firebase mencatat unit ini dimiliki UID "$cloudOwnerUid"${(accessStatus?.cloudOwnerEmail ?? "").isNotEmpty ? " (${accessStatus!.cloudOwnerEmail})" : ""}, berbeda dengan UID login Anda sekarang ("${currentUid ?? '-'}").\n\nSolusi:\n1. Pastikan Rules terbaru (database.rules.json) sudah di-Publish di Firebase Console.\n2. Perbarui owner_uid di Firebase Console ke UID sekarang atau hapus node owner_uid/members lalu Putuskan (Unpair) & Pair ulang unit.',
                              'Firebase records this unit under UID "$cloudOwnerUid"${(accessStatus?.cloudOwnerEmail ?? "").isNotEmpty ? " (${accessStatus!.cloudOwnerEmail})" : ""}, which differs from your active login UID ("${currentUid ?? '-'}").\n\nFix: Publish updated database.rules.json or update owner_uid / unpair and re-pair the device.',
                            ),
                            style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary, height: 1.4),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // Info PIN Tetap Bawaan Pabrik (1 Alat = 1 QR & 1 PIN Permanen)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.primarySubtle.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.qr_code_2_rounded, color: AppColors.primaryDark, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                lang.t('PIN Keamanan Tetap Bawaan Alat', 'Permanent Factory Unit PIN'),
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primaryDark,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                lang.t(
                                  'Setiap perangkat memiliki 1 QR Code dan 1 PIN keamanan permanen bawaan pabrik sehingga sinkronisasi Pemilik & Karyawan tetap konsisten.',
                                  'Each device has 1 fixed factory QR Code & permanent security PIN so Owner & Staff pairing stays consistent.',
                                ),
                                style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary, height: 1.35),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  if (liveUnit.isStaff) ...[
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.warningLight,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.warning.withValues(alpha: 0.4)),
                      ),
                      child: Text(
                        lang.t(
                          'Anda terdaftar sebagai Karyawan (Staf) pada unit ini. Anda dapat memantau sensor, menjalankan timer masak, serta mematikan/memulihkan katup darurat. Pengaturan jadwal toko & anggota hanya dapat dilakukan oleh Pemilik.',
                          'You are linked as Staff on this unit. You can monitor sensors, run cooking timers, and operate valve safety controls. Schedule & member administration is reserved for the Owner.',
                        ),
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textPrimary,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ] else ...[
                    if (accessError != null) ...[
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.dangerLight,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.danger.withValues(alpha: 0.35)),
                        ),
                        child: Text(
                          accessError!,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.dangerDark,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                    const Divider(height: 1, color: AppColors.border),
                    Material(
                      color: Colors.transparent,
                      child: SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          lang.t('Izinkan Akses Karyawan (Multi-User)', 'Allow Staff Pairing (Multi-User)'),
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          lang.t(
                            'Karyawan dapat memindai QR / PIN unit ini lewat akun mereka sendiri tanpa akses ubah jadwal.',
                            'Staff can pair this unit using their own account without schedule admin rights.',
                          ),
                          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                        ),
                        value: allowStaff,
                        activeThumbColor: AppColors.primary,
                        onChanged: isSavingAccess
                            ? null
                            : (val) async {
                                setModalState(() {
                                  isSavingAccess = true;
                                  accessError = null;
                                  allowStaff = val;
                                });
                                final err = await service.setAllowStaffPairing(index, val);
                                if (!ctx.mounted) return;
                                setModalState(() {
                                  isSavingAccess = false;
                                  if (err != null) {
                                    allowStaff = !val;
                                    accessError = err;
                                  }
                                });
                              },
                      ),
                    ),
                    if (members.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        lang.t('Anggota Terhubung', 'Connected Members'),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 6),
                      ...members.map((m) {
                        final mUid = m['uid'] as String;
                        final isMemberOwner = m['role'] == 'OWNER';
                        final isSelfUid = currentUid != null && mUid == currentUid;
                        final email = (m['email'] as String? ?? '').isNotEmpty
                            ? m['email'] as String
                            : mUid;
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceSubtle,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    isMemberOwner ? Icons.verified_user_rounded : Icons.person_outline_rounded,
                                    size: 17,
                                    color: isMemberOwner ? AppColors.accentDark : AppColors.textSecondary,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      '$email • ${isMemberOwner ? lang.t("Pemilik", "Owner") : lang.t("Karyawan", "Staff")}${isSelfUid ? lang.t(" (Anda)", " (You)") : ""}',
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                ],
                              ),
                              if (!isMemberOwner && isVerifiedCloudOwner && !isSelfUid)
                                Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      TextButton.icon(
                                        style: TextButton.styleFrom(
                                          visualDensity: VisualDensity.compact,
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        ),
                                        onPressed: isSavingAccess
                                            ? null
                                            : () async {
                                                final confirm = await showDialog<bool>(
                                                  context: ctx,
                                                  builder: (dCtx) => AlertDialog(
                                                    title: Text(
                                                      lang.t('Pindahkan Kepemilikan?', 'Transfer Ownership?'),
                                                      style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.bold),
                                                    ),
                                                    content: Text(
                                                      lang.t(
                                                        'Jadikan "$email" sebagai Pemilik utama unit ${liveUnit.id}? Peran Anda akan berubah menjadi Karyawan (Staf).',
                                                        'Make "$email" the primary Owner of ${liveUnit.id}? Your role will become Staff.',
                                                      ),
                                                      style: const TextStyle(fontSize: 12.5),
                                                    ),
                                                    actions: [
                                                      TextButton(
                                                        onPressed: () => Navigator.pop(dCtx, false),
                                                        child: Text(lang.t('Batal', 'Cancel')),
                                                      ),
                                                      ElevatedButton(
                                                        style: ElevatedButton.styleFrom(
                                                          backgroundColor: AppColors.primary,
                                                          foregroundColor: Colors.white,
                                                        ),
                                                        onPressed: () => Navigator.pop(dCtx, true),
                                                        child: Text(lang.t('Pindahkan', 'Transfer')),
                                                      ),
                                                    ],
                                                  ),
                                                );
                                                if (confirm != true || !ctx.mounted) return;
                                                setModalState(() {
                                                  isSavingAccess = true;
                                                  accessError = null;
                                                });
                                                final err = await service.transferUnitOwnership(
                                                  unitId: liveUnit.id,
                                                  targetUid: mUid,
                                                );
                                                if (!ctx.mounted) return;
                                                if (err != null) {
                                                  setModalState(() {
                                                    isSavingAccess = false;
                                                    accessError = err;
                                                  });
                                                } else {
                                                  final refreshed = await service.inspectUnitCloudAccess(index);
                                                  if (!ctx.mounted) return;
                                                  setModalState(() {
                                                    isSavingAccess = false;
                                                    accessStatus = refreshed;
                                                    members = refreshed.members;
                                                  });
                                                }
                                              },
                                        icon: const Icon(Icons.swap_horiz_rounded, size: 15, color: AppColors.primaryDark),
                                        label: Text(
                                          lang.t('Jadikan Pemilik', 'Make Owner'),
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            color: AppColors.primaryDark,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      TextButton(
                                        style: TextButton.styleFrom(
                                          visualDensity: VisualDensity.compact,
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        ),
                                        onPressed: isSavingAccess
                                            ? null
                                            : () async {
                                                setModalState(() {
                                                  isSavingAccess = true;
                                                  accessError = null;
                                                });
                                                final err = await service.revokeUnitMember(
                                                  unitId: liveUnit.id,
                                                  targetUid: mUid,
                                                );
                                                final updated = await service.fetchUnitMembers(liveUnit.id);
                                                if (!ctx.mounted) return;
                                                setModalState(() {
                                                  isSavingAccess = false;
                                                  members = updated;
                                                  if (err != null) accessError = err;
                                                });
                                              },
                                        child: Text(
                                          lang.t('Cabut', 'Revoke'),
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            color: AppColors.danger,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// Modal Input Manual ID, Nama Perangkat, Pilihan Ikon, & 6 Digit PIN
  void _showManualPairModal(BuildContext context) {
    final lang = LanguageService.instance;
    final idController = TextEditingController();
    final nameController = TextEditingController();
    final pinController = TextEditingController();
    String selectedIconKey = 'stove';
    bool obscurePin = true;
    String? localError;
    bool isSubmitting = false;

    final availableIcons = [
      {'key': 'stove', 'name': lang.t('Kompor', 'Stove'), 'icon': Icons.soup_kitchen_rounded},
      {'key': 'wok', 'name': lang.t('Wok', 'Wok'), 'icon': Icons.restaurant_rounded},
      {'key': 'grill', 'name': lang.t('Grill', 'Grill'), 'icon': Icons.outdoor_grill_rounded},
      {'key': 'store', 'name': lang.t('Warung', 'Shop'), 'icon': Icons.storefront_rounded},
      {'key': 'bakery', 'name': lang.t('Oven', 'Oven'), 'icon': Icons.bakery_dining_rounded},
      {'key': 'cafe', 'name': lang.t('Kafe', 'Cafe'), 'icon': Icons.local_cafe_rounded},
      {'key': 'tank', 'name': lang.t('Tabung', 'Cylinder'), 'icon': Icons.propane_tank_rounded},
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Container(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Icon(Icons.add_circle_outline_rounded, color: AppColors.primary, size: 24),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        lang.t('Hubungkan Perangkat Baru', 'Connect New Unit'),
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  lang.t(
                    'Beri nama dan pilih ikon khusus untuk kompor atau unit dapur Anda.',
                    'Assign a custom name and icon for your stove or kitchen unit.',
                  ),
                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 14),

                if (localError != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.dangerLight,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.dangerBorder),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline_rounded, color: AppColors.dangerDark, size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            localError!,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.dangerDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                // 1. Nama Perangkat Kustom
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: lang.t('Nama Perangkat (Opsional)', 'Unit Name (Optional)'),
                    hintText: lang.t('Misal: Kompor Wok Utama, Kompor Gorengan', 'e.g. Main Wok, Frying Burner'),
                    filled: true,
                    fillColor: AppColors.surfaceSubtle,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    prefixIcon: const Icon(Icons.edit_note_rounded, size: 22),
                  ),
                ),
                const SizedBox(height: 12),

                // 2. Pemilih Ikon / Foto Avatar Perangkat
                Text(
                  lang.t('PILIH IKON PERANGKAT', 'CHOOSE UNIT ICON'),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    children: availableIcons.map((item) {
                      final isSelected = selectedIconKey == item['key'];
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () {
                            setModalState(() {
                              selectedIconKey = item['key'] as String;
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            decoration: BoxDecoration(
                              color: isSelected ? AppColors.primaryLight : AppColors.surfaceSubtle,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected ? AppColors.primary : AppColors.border,
                                width: isSelected ? 1.6 : 1.0,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  item['icon'] as IconData,
                                  size: 18,
                                  color: isSelected ? AppColors.primaryDark : AppColors.textSecondary,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  item['name'] as String,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                                    color: isSelected ? AppColors.primaryDark : AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 14),

                // 3. ID Perangkat
                TextField(
                  controller: idController,
                  textCapitalization: TextCapitalization.characters,
                  decoration: InputDecoration(
                    labelText: lang.t('ID Perangkat (Contoh: U-01)', 'Unit ID (e.g. U-01)'),
                    hintText: 'U-01, U-02, ...',
                    filled: true,
                    fillColor: AppColors.surfaceSubtle,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    prefixIcon: const Icon(Icons.devices_rounded, size: 20),
                  ),
                ),
                const SizedBox(height: 12),

                // 4. PIN Keamanan
                TextField(
                  controller: pinController,
                  keyboardType: TextInputType.number,
                  obscureText: obscurePin,
                  maxLength: 6,
                  decoration: InputDecoration(
                    labelText: lang.t('PIN Keamanan (6 Digit)', 'Security PIN (6 Digits)'),
                    hintText: lang.t('Masukkan 6 digit PIN alat fisik', 'Enter 6-digit physical device PIN'),
                    counterText: '',
                    filled: true,
                    fillColor: AppColors.surfaceSubtle,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    prefixIcon: const Icon(Icons.pin_rounded, size: 20),
                    suffixIcon: IconButton(
                      icon: Icon(obscurePin ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                      onPressed: () => setModalState(() => obscurePin = !obscurePin),
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // Pintasan Wizard Setup Wi-Fi Unit Baru
                InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () async {
                    await WifiSetupWizardDialog.show(ctx);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                    decoration: BoxDecoration(
                      color: AppColors.accentLight,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.wifi_tethering_rounded, size: 17, color: AppColors.accentDark),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            lang.t(
                              'Unit baru belum konek Wi-Fi? Buka Panduan Setup (192.168.4.1)',
                              'New unit offline? Open Wi-Fi Setup Wizard (192.168.4.1)',
                            ),
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.accentDark,
                            ),
                          ),
                        ),
                        const Icon(Icons.chevron_right_rounded, size: 16, color: AppColors.accentDark),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: isSubmitting
                        ? null
                        : () async {
                            final deviceId = idController.text.trim();
                            final pin = pinController.text.trim();
                            final customName = nameController.text.trim();

                            if (deviceId.isEmpty) {
                              setModalState(() => localError = lang.t('ID Perangkat wajib diisi.', 'Unit ID is required.'));
                              return;
                            }
                            if (pin.length != 6) {
                              setModalState(() => localError = lang.t('PIN keamanan harus 6 digit angka.', 'Security PIN must be 6 digits.'));
                              return;
                            }

                            setModalState(() {
                              isSubmitting = true;
                              localError = null;
                            });

                            final error = await service.pairDeviceWithPin(
                              deviceId,
                              pin,
                              customName: customName.isNotEmpty ? customName : null,
                              iconKey: selectedIconKey,
                            );
                            if (!ctx.mounted) return;

                            if (error == null) {
                              Navigator.pop(ctx);
                            } else {
                              setModalState(() {
                                isSubmitting = false;
                                localError = error;
                              });
                            }
                          },
                    child: isSubmitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : Text(
                            lang.t('Hubungkan Sekarang', 'Connect Now'),
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
