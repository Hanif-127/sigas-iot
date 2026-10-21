import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../models/kitchen_unit.dart';
import '../../services/sigas_service.dart';
import '../widgets/circular_gas_gauge.dart';
import '../widgets/sensor_metrics_row.dart';
import '../widgets/valve_control_card.dart';
import '../widgets/hierarchy_card.dart';

/// Tab 1: Beranda / Pemantauan Telemetri Real-time Dapur (Proposal Hal 6)
class HomeTab extends StatelessWidget {
  final SigasService service;

  const HomeTab({super.key, required this.service});

  @override
  Widget build(BuildContext context) {
    final unit = service.currentUnit;
    final isEmergency = unit.safetyState == SystemSafetyState.emergency;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Profil Kios & Pemilih Multi-Unit Sentra Kuliner
          _buildKitchenProfileCard(context, unit),

          const SizedBox(height: 12),

          // 2. Info Chips Baris Cepat
          _buildQuickChipsRow(unit),

          const SizedBox(height: 12),

          // 3. Banner Status Dapur (Aman vs Darurat dengan Tombol Bisukan)
          _buildStatusBanner(context, unit, isEmergency),

          const SizedBox(height: 14),

          // 4. Circular Gas Gauge 270 Derajat
          CircularGasGauge(
            gasPpm: unit.gasPpm,
            isEmergency: isEmergency,
          ),

          const SizedBox(height: 14),

          // 5. Metrik Suhu Dapur & Kelembapan
          SensorMetricsRow(
            temperature: unit.temperature,
            humidity: unit.humidity,
          ),

          const SizedBox(height: 14),

          // 6. Kendali Katup Gas Manual
          ValveControlCard(
            valveStatus: unit.valveStatus,
            isEmergency: isEmergency,
            latency: unit.lastLatency,
            onToggle: () => service.toggleValveManual(),
          ),

          const SizedBox(height: 14),

          // 7. Hirarki 3 Lapis Perlindungan
          HierarchyCard(
            currentState: unit.safetyState,
            closeTime: unit.closeTime,
          ),

          const SizedBox(height: 16),

          // 8. Bagian Sentra Kuliner: Unit Lain di Kawasan
          _buildOtherUnitsSection(context),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  /// Kartu Profil Kios & Dropdown Pemilih Unit Sentra
  Widget _buildKitchenProfileCard(BuildContext context, KitchenUnit unit) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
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
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.storefront_rounded,
              color: AppColors.primaryDark,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      unit.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceSubtle,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        unit.id,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  unit.category,
                  style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              children: [
                Icon(Icons.circle, color: AppColors.primaryAccent, size: 8),
                SizedBox(width: 5),
                Text(
                  'Aktif',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryDark,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Baris Tiga Chip Informasi Cepat
  Widget _buildQuickChipsRow(KitchenUnit unit) {
    return Row(
      children: [
        _buildChip(Icons.shield_outlined, AppColors.primaryDark, 'Proteksi 24 Jam'),
        const SizedBox(width: 8),
        _buildChip(Icons.schedule_rounded, AppColors.warningDark, 'Tutup ${unit.closeTime}'),
        const SizedBox(width: 8),
        _buildChip(Icons.air_rounded, AppColors.infoDark, 'Sirkulasi Normal'),
      ],
    );
  }

  Widget _buildChip(IconData icon, Color color, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Banner Status Dapur Dinamis (Sesuai Proposal Hal 6)
  Widget _buildStatusBanner(BuildContext context, KitchenUnit unit, bool isEmergency) {
    if (isEmergency) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.danger,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: AppColors.danger.withOpacity(0.3),
              blurRadius: 10,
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
                    color: Colors.white.withOpacity(0.2),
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
                        'Katup Ditutup Otomatis',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Periksa penyebab sebelum membuka kembali katup',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.white70,
                          height: 1.25,
                        ),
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
                // Tombol Bisukan Buzzer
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
                // Tombol Reset Sistem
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

    // Kondisi Normal / Aman
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check_circle_outline_rounded, color: Colors.white, size: 24),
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
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Alat pengaman gas aktif memantau dapur Anda.',
                  style: TextStyle(fontSize: 11, color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Bagian Unit Lain di Sentra Kuliner
  Widget _buildOtherUnitsSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'UNIT LAIN DI SENTRA KULINER',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.5,
            color: AppColors.textMuted,
          ),
        ),
        const SizedBox(height: 8),
        ...List.generate(service.allUnits.length, (index) {
          final u = service.allUnits[index];
          final isSelected = service.selectedUnitIndex == index;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => service.selectUnit(index),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primarySubtle : AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : AppColors.border,
                    width: isSelected ? 1.5 : 1.0,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primary : AppColors.surfaceSubtle,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        u.id,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          color: isSelected ? Colors.white : AppColors.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            u.name,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: isSelected ? AppColors.primaryDark : AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            'Gas: ${u.gasPpm.round()} PPM • Suhu: ${u.temperature.toStringAsFixed(1)}°C',
                            style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: u.isValveOpen ? AppColors.primaryLight : AppColors.dangerLight,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        u.isValveOpen ? 'Terbuka' : 'Terkunci',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: u.isValveOpen ? AppColors.primaryDark : AppColors.danger,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}
