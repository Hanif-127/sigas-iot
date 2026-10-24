import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../models/kitchen_unit.dart';
import '../../services/sigas_service.dart';
import '../widgets/circular_gas_gauge.dart';
import '../widgets/sensor_metrics_row.dart';
import '../widgets/valve_control_card.dart';
import '../widgets/hierarchy_card.dart';
import 'qr_scanner_screen.dart';

/// Tab 1: Beranda / Pemantauan Telemetri Real-time Dapur
/// Light Mode dengan Aksen Hijau Emerald + Biru IoT, Multi-Perangkat Switcher, & Manajemen Nama/Ikon.
class HomeTab extends StatelessWidget {
  final SigasService service;

  const HomeTab({super.key, required this.service});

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
          // 1. Profil Kios & Pengalih Perangkat Aktif
          _buildKitchenProfileCard(context, unit),

          const SizedBox(height: 14),

          // 2. Banner Status Dapur (Normal vs Darurat)
          _buildStatusBanner(context, unit, isEmergency),

          const SizedBox(height: 14),

          // 3. Circular Gas Gauge 270 Derajat
          CircularGasGauge(
            gasPpm: unit.gasPpm,
            isEmergency: isEmergency,
            isConnected: unit.isConnected,
          ),

          const SizedBox(height: 14),

          // 4. Sensor Suhu & Kelembapan
          SensorMetricsRow(
            temperature: unit.temperature,
            humidity: unit.humidity,
            isConnected: unit.isConnected,
          ),

          const SizedBox(height: 14),

          // 5. Kendali Katup Gas Manual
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

          // KHUSUS MODE TAMU: Panel Uji Coba Skenario Demo Interaktif ditaruh di paling bawah
          // agar tangkapan layar (screenshot) dashboard utama tetap bersih & otentik
          if (service.isGuestMode) ...[
            const SizedBox(height: 16),
            _buildDemoScenarioBar(context),
          ],

          const SizedBox(height: 28),
        ],
      ),
    );
  }

  /// Kartu Profil Kios & Header Perangkat Aktif
  Widget _buildKitchenProfileCard(BuildContext context, KitchenUnit unit) {
    final hasMultiple = service.allUnits.length > 1;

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
      child: Row(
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

          // Info Nama & ID Unit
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
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceSubtle,
                          borderRadius: BorderRadius.circular(6),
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
                      if (hasMultiple) ...[
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.arrow_drop_down_rounded,
                          color: AppColors.textSecondary,
                          size: 20,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    unit.category,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6),

          // Tombol Edit / Ganti Nama
          IconButton(
            tooltip: 'Ganti Nama & Ikon',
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

          const SizedBox(width: 4),

          // Tombol Tambah Perangkat Cepat
          IconButton(
            tooltip: 'Tambah Perangkat',
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            icon: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.surfaceSubtle,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.transparent),
              ),
              child: const Icon(
                Icons.add_rounded,
                color: AppColors.primary,
                size: 16,
              ),
            ),
            onPressed: () => _showAddDeviceChoiceModal(context),
          ),

          const SizedBox(width: 6),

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
                  unit.isConnected ? 'Aktif' : 'Offline',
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
    );
  }



  /// Panel Uji Coba Skenario Cepat (Khusus Mode Tamu / Demo Lomba)
  Widget _buildDemoScenarioBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.primarySubtle.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.science_rounded, size: 14, color: Colors.white),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Mode Demo Interaktif (Akun Tamu)',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(100),
                ),
                child: const Text(
                  'Pratinjau Juri',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: [
                _buildDemoChip(
                  label: 'Normal (86 PPM)',
                  icon: Icons.check_circle_outline_rounded,
                  color: AppColors.accent,
                  onTap: () => service.applyScenario('normal'),
                ),
                const SizedBox(width: 8),
                _buildDemoChip(
                  label: 'Rembesan (275 PPM)',
                  icon: Icons.warning_amber_rounded,
                  color: AppColors.warning,
                  onTap: () => service.applyScenario('warning'),
                ),
                const SizedBox(width: 8),
                _buildDemoChip(
                  label: 'Bocor Kritis (1.479 PPM)',
                  icon: Icons.local_fire_department_rounded,
                  color: AppColors.danger,
                  onTap: () => service.applyScenario('danger_gas'),
                ),
                const SizedBox(width: 8),
                _buildDemoChip(
                  label: 'Auto-Lock Jam Tutup',
                  icon: Icons.lock_clock_rounded,
                  color: Colors.blueGrey,
                  onTap: () => service.applyScenario('schedule_lock'),
                ),
                const SizedBox(width: 8),
                _buildDemoChip(
                  label: 'Reset Aman',
                  icon: Icons.refresh_rounded,
                  color: AppColors.primary,
                  onTap: () => service.resetSystemAfterEmergency(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDemoChip({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.35)),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.08),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Banner Status Dapur Dinamis (Normal / Darurat)
  Widget _buildStatusBanner(BuildContext context, KitchenUnit unit, bool isEmergency) {
    // 1. Kondisi Darurat Kebocoran Gas Nyata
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
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Katup Ditutup Otomatis!',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Periksa penyebab sebelum membuka kembali katup',
                        style: TextStyle(fontSize: 11, color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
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
                    unit.isBuzzerMuted ? 'Dibisukan' : 'Bisukan',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.danger,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  ),
                  onPressed: () => service.resetSystemAfterEmergency(),
                  icon: const Icon(Icons.restart_alt_rounded, size: 16),
                  label: const Text('Reset Normal', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ],
        ),
      );
    }

    // 2. Katup Dimatikan Manual oleh Pengguna (Kondisi Aman)
    if (!unit.isValveOpen) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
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
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.power_settings_new_rounded, color: AppColors.primary, size: 22),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Katup Gas Dimatikan Manual',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Aliran gas regulator dimatikan. Tekan switch di bawah untuk membuka kembali.',
                    style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // Kondisi Normal / Aman: Gradien Segar Emerald -> Biru Lembut
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.transparent),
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
            decoration: const BoxDecoration(
              color: AppColors.accentLight,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check_circle_outline_rounded, color: AppColors.accentDark, size: 22),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Status Dapur: Aman & Terkendali',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Alat pengaman gas aktif memantau dapur Anda secara real-time.',
                  style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }



  /// Tampilan Beranda Kosong saat Akun Belum Memiliki Perangkat (Onboarding)
  Widget _buildEmptyDevicesView(BuildContext context) {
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
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primarySubtle, AppColors.accentSubtle],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.transparent),
            ),
            child: const Icon(
              Icons.sensors_rounded,
              size: 54,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 20),

          const Text(
            'Belum Ada Perangkat Terhubung',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: AppColors.textPrimary,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Hubungkan unit pengaman gas IoT Anda untuk mulai memantau kebocoran tabung LPG, suhu kompor, dan kontrol proteksi katup secara real-time.',
            textAlign: TextAlign.center,
            style: TextStyle(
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
                  label: const Text(
                    'Pindai QR Alat',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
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
                  label: const Text(
                    'Input ID & PIN',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                  ),
                  onPressed: () => _showManualPairModal(context),
                ),
              ),
            ],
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
                    const Text(
                      '1 Akun untuk Banyak Perangkat',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Anda dapat menambahkan lebih dari satu alat pengaman gas di akun yang sama. Sangat praktis untuk dapur dengan banyak kompor, warung cabang, maupun sentra kuliner.',
                  style: TextStyle(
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
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(20),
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
            const Text(
              'Tambah Perangkat Pengaman',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Pilih metode untuk menghubungkan unit pengaman gas Anda:',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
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
              title: const Text(
                'Pindai Stiker QR',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
              ),
              subtitle: const Text(
                'Paling cepat, scan barcode stiker di bodi fisik alat',
                style: TextStyle(fontSize: 11, color: AppColors.textMuted),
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
              title: const Text(
                'Hubungkan Manual (ID & PIN)',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
              ),
              subtitle: const Text(
                'Ketik ID Unit, PIN 6 digit, dan beri nama kustom',
                style: TextStyle(fontSize: 11, color: AppColors.textMuted),
              ),
              trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
              onTap: () {
                Navigator.pop(ctx);
                _showManualPairModal(context);
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  /// Sheet Pemilih & Pengelola Perangkat Aktif
  void _showDeviceManagementSheet(BuildContext context) {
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
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Kelola Perangkat Saya',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                TextButton.icon(
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Tambah Baru', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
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
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                      tileColor: isCurrent ? const Color(0xFFF0FDF4) : AppColors.surfaceSubtle,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: isCurrent ? AppColors.primary : AppColors.border,
                          width: isCurrent ? 1.5 : 1.0,
                        ),
                      ),
                      leading: Container(
                        width: 36,
                        height: 36,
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
                      title: Row(
                        children: [
                          Flexible(
                            child: Text(
                              u.name,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: isCurrent ? AppColors.primaryDark : AppColors.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                            decoration: BoxDecoration(
                              color: isCurrent ? AppColors.primaryLight : Colors.white,
                              borderRadius: BorderRadius.circular(6),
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
                        ],
                      ),
                      subtitle: Text(
                        'Gas: ${u.gasPpm.round()} PPM • Suhu: ${u.temperature.toStringAsFixed(0)}°C • ${u.isValveOpen ? 'Katup Buka' : 'Katup Tutup'}',
                        style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit_outlined, size: 18, color: AppColors.accent),
                            tooltip: 'Ganti Nama & Ikon',
                            onPressed: () {
                              Navigator.pop(ctx);
                              _showRenameDialog(context, u, idx);
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.danger),
                            tooltip: 'Putuskan Perangkat',
                            onPressed: () {
                              _showDeleteConfirmDialog(context, u, idx, ctx);
                            },
                          ),
                          if (isCurrent)
                            const Icon(Icons.check_circle_rounded, color: AppColors.primary, size: 20),
                        ],
                      ),
                      onTap: () {
                        service.selectUnit(idx);
                        Navigator.pop(ctx);
                      },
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
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: AppColors.danger, size: 22),
            SizedBox(width: 8),
            Text('Hapus Perangkat?', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
        content: Text('Apakah Anda yakin ingin menghapus dan memutuskan "${unit.name}" (${unit.id}) dari akun ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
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
            child: const Text('Ya, Hapus'),
          ),
        ],
      ),
    );
  }

  /// Modal Ganti Nama & Ikon Perangkat
  void _showRenameDialog(BuildContext context, KitchenUnit unit, int index) {
    final nameCtrl = TextEditingController(text: unit.name);
    final categoryCtrl = TextEditingController(text: unit.category);
    String selectedIconKey = unit.iconKey;

    final availableIcons = [
      {'key': 'stove', 'name': 'Kompor', 'icon': Icons.soup_kitchen_rounded},
      {'key': 'wok', 'name': 'Wok', 'icon': Icons.restaurant_rounded},
      {'key': 'grill', 'name': 'Grill', 'icon': Icons.outdoor_grill_rounded},
      {'key': 'store', 'name': 'Warung', 'icon': Icons.storefront_rounded},
      {'key': 'bakery', 'name': 'Oven', 'icon': Icons.bakery_dining_rounded},
      {'key': 'cafe', 'name': 'Kafe', 'icon': Icons.local_cafe_rounded},
      {'key': 'tank', 'name': 'Tabung', 'icon': Icons.propane_tank_rounded},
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
                      'Edit Nama & Ikon (${unit.id})',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  'Ubah nama perangkat dan pilih ikon agar mudah dikenali di dashboard.',
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 16),

                // Nama Perangkat
                TextField(
                  controller: nameCtrl,
                  decoration: InputDecoration(
                    labelText: 'Nama Perangkat',
                    hintText: 'Misal: Kompor Wok Utama',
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
                    labelText: 'Kategori / Lokasi',
                    hintText: 'Misal: Tabung LPG 3 kg • Dapur Masak',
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
                const Text(
                  'PILIH IKON PERANGKAT',
                  style: TextStyle(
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
                    child: const Text('Simpan Perubahan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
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
                    label: const Text(
                      'Hapus / Putuskan Perangkat',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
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

  /// Modal Input Manual ID, Nama Perangkat, Pilihan Ikon, & 6 Digit PIN
  void _showManualPairModal(BuildContext context) {
    final idController = TextEditingController();
    final nameController = TextEditingController();
    final pinController = TextEditingController();
    String selectedIconKey = 'stove';
    bool obscurePin = true;
    String? localError;
    bool isSubmitting = false;

    final availableIcons = [
      {'key': 'stove', 'name': 'Kompor', 'icon': Icons.soup_kitchen_rounded},
      {'key': 'wok', 'name': 'Wok', 'icon': Icons.restaurant_rounded},
      {'key': 'grill', 'name': 'Grill', 'icon': Icons.outdoor_grill_rounded},
      {'key': 'store', 'name': 'Warung', 'icon': Icons.storefront_rounded},
      {'key': 'bakery', 'name': 'Oven', 'icon': Icons.bakery_dining_rounded},
      {'key': 'cafe', 'name': 'Kafe', 'icon': Icons.local_cafe_rounded},
      {'key': 'tank', 'name': 'Tabung', 'icon': Icons.propane_tank_rounded},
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
                const Row(
                  children: [
                    Icon(Icons.add_circle_outline_rounded, color: AppColors.primary, size: 24),
                    SizedBox(width: 10),
                    Text(
                      'Hubungkan Perangkat Baru',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  'Beri nama dan pilih ikon khusus untuk kompor atau unit dapur Anda.',
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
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
                    labelText: 'Nama Perangkat (Opsional)',
                    hintText: 'Misal: Kompor Wok Utama, Kompor Gorengan',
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
                const Text(
                  'PILIH IKON PERANGKAT',
                  style: TextStyle(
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
                    labelText: 'ID Perangkat (Contoh: U-01)',
                    hintText: 'U-01, U-02, dst.',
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
                    labelText: 'PIN Keamanan (6 Digit)',
                    hintText: 'Masukkan 6 digit PIN alat fisik',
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
                              setModalState(() => localError = 'ID Perangkat wajib diisi.');
                              return;
                            }
                            if (pin.length != 6) {
                              setModalState(() => localError = 'PIN keamanan harus 6 digit angka.');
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
                        : const Text(
                            'Hubungkan Sekarang',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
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
