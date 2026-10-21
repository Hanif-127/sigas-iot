import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_config.dart';

/// Dialog Modal Analisis Numerasi Kontekstual & Kalkulator BEP (Proposal Bab 6.2)
class BepCalculatorDialog extends StatefulWidget {
  const BepCalculatorDialog({super.key});

  @override
  State<BepCalculatorDialog> createState() => _BepCalculatorDialogState();
}

class _BepCalculatorDialogState extends State<BepCalculatorDialog> {
  int _activeTab = 0; // 0: Kalkulator & BEP, 1: Rincian HPP
  double _simUnits = 10.0; // Slider simulasi unit penjualan ke UMKM

  @override
  Widget build(BuildContext context) {
    const sellingPrice = AppConfig.sellingPriceSimulation; // Rp850.000
    const hpp = AppConfig.hppMinimumPerUnit; // Rp549.780
    const fixedCost = AppConfig.initialInvestmentCost; // Rp458.500
    const marginPerUnit = sellingPrice - hpp; // Rp300.220

    final totalRevenue = (_simUnits * sellingPrice).round();
    final totalVariableCost = (_simUnits * hpp).round();
    final netProfit = totalRevenue - (fixedCost + totalVariableCost);
    final roi = ((netProfit / fixedCost) * 100).toStringAsFixed(1);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Container(
        padding: const EdgeInsets.all(20),
        constraints: const BoxConstraints(maxWidth: 500, maxHeight: 680),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Modal Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.warningLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.calculate_rounded,
                    color: AppColors.warningDark,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Analisis Numerasi Bisnis & BEP',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        'Kelayakan Finansial & HPP Proposal Bab 6.2',
                        style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, color: AppColors.textMuted),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Tab Buttons
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => setState(() => _activeTab = 0),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _activeTab == 0 ? AppColors.primary : AppColors.surfaceSubtle,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Target & Simulasi BEP',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: _activeTab == 0 ? Colors.white : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => setState(() => _activeTab = 1),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _activeTab == 1 ? AppColors.primary : AppColors.surfaceSubtle,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Tabel Rincian HPP',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: _activeTab == 1 ? Colors.white : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Konten Tab
            Expanded(
              child: SingleChildScrollView(
                child: _activeTab == 0
                    ? _buildSimulationTab(
                        marginPerUnit: marginPerUnit,
                        totalRevenue: totalRevenue,
                        netProfit: netProfit,
                        roi: roi,
                      )
                    : _buildHppTableTab(),
              ),
            ),

            const SizedBox(height: 14),

            // Tombol Tutup
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onPressed: () => Navigator.pop(context),
                child: const Text('Tutup Analisis Numerasi', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSimulationTab({
    required int marginPerUnit,
    required int totalRevenue,
    required int netProfit,
    required String roi,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 4 Key Metric Highlight
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 1.6,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          children: [
            _buildHighlightItem('Harga Jual Simulasi', 'Rp850.000', 'Berdasarkan survei UMKM', AppColors.textPrimary),
            _buildHighlightItem('Margin Kontribusi', '35,3%', 'Rp300.220 per unit', AppColors.primaryDark),
            _buildHighlightItem('Investasi Awal', 'Rp458.500', 'Alat rakit & APAR uji', AppColors.textSecondary),
            _buildHighlightItem('Titik Impas (BEP)', '2 Unit', 'Formula: Rp458rb ÷ Rp300rb', AppColors.warningDark),
          ],
        ),

        const SizedBox(height: 16),

        // Rasio Proteksi Aset Highlight Card
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.primarySubtle,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFA7F3D0)),
          ),
          child: const Row(
            children: [
              Icon(Icons.verified_user_rounded, color: AppColors.primaryDark, size: 24),
              SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Rasio Nilai Proteksi Aset: 6,8%',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.primaryDark),
                    ),
                    Text(
                      'Harga alat Rp850.000 berada jauh di bawah nilai rata-rata kerugian aset kios (Rp12,5 Juta).',
                      style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 18),

        // Simulator Slider Penjualan Sentra UMKM
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surfaceSubtle,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Simulasi Penjualan ke UMKM:',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                  ),
                  Text(
                    '${_simUnits.toInt()} Unit',
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: AppColors.primaryDark),
                  ),
                ],
              ),
              Slider(
                value: _simUnits,
                min: 1,
                max: 50,
                divisions: 49,
                activeColor: AppColors.primary,
                inactiveColor: AppColors.borderDark,
                onChanged: (val) => setState(() => _simUnits = val),
              ),
              const Divider(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildResultItem('Total Omset', 'Rp${_formatNumber(totalRevenue)}', AppColors.textPrimary),
                  _buildResultItem(
                    'Laba Bersih',
                    'Rp${_formatNumber(netProfit)}',
                    netProfit >= 0 ? AppColors.primaryDark : AppColors.danger,
                  ),
                  _buildResultItem('ROI', '$roi%', AppColors.infoDark),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHppTableTab() {
    final items = [
      {'item': 'ESP32 DevKit Mikrokontroler', 'harga': 79000},
      {'item': 'Sensor Gas MQ-6 LPG', 'harga': 23000},
      {'item': 'Motor Servo TD8120MG 20 kg', 'harga': 154000},
      {'item': 'RTC DS3231 Modul Clock', 'harga': 51000},
      {'item': 'Adaptor 12V 5A', 'harga': 65000},
      {'item': 'Buzzer Aktif 12V', 'harga': 38000},
      {'item': 'Casing 3D Print Custom Dudukan', 'harga': 124000},
      {'item': 'Kabel AWG 24 (1 Meter)', 'harga': 7300},
      {'item': 'Timah Solder Paragon', 'harga': 4480},
      {'item': 'Air Sabun Uji Habis Pakai', 'harga': 4000},
    ];

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: const BoxDecoration(
              color: AppColors.surfaceSubtle,
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Komponen Perangkat', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                Text('Harga Satuan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              ],
            ),
          ),
          ...items.map(
            (it) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: AppColors.border, width: 0.5)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      it['item'] as String,
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                    ),
                  ),
                  Text(
                    'Rp${_formatNumber(it['harga'] as int)}',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                  ),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: AppColors.primarySubtle,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'HPP Minimum per Unit',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: AppColors.primaryDark),
                ),
                Text(
                  'Rp${_formatNumber(AppConfig.hppMinimumPerUnit)}',
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: AppColors.primaryDark),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHighlightItem(String label, String value, String sub, Color color) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textMuted, fontWeight: FontWeight.w600)),
          const SizedBox(height: 2),
          Text(value, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: color)),
          const SizedBox(height: 2),
          Text(sub, style: const TextStyle(fontSize: 9, color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildResultItem(String label, String val, Color color) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
        const SizedBox(height: 2),
        Text(val, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: color)),
      ],
    );
  }

  static String _formatNumber(int number) {
    return number.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }
}
