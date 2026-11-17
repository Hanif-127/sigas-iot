import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../constants/app_colors.dart';
import '../../models/incident_log.dart';
import '../../services/sigas_service.dart';
import '../../services/language_service.dart';
import '../widgets/telemetry_chart_widget.dart';

/// Tab 3: Riwayat Kejadian & Grafik Telemetri Real-time (Proposal Hal 6 & 7)
class HistoryTab extends StatefulWidget {
  final SigasService service;

  const HistoryTab({super.key, required this.service});

  @override
  State<HistoryTab> createState() => _HistoryTabState();
}

class _HistoryTabState extends State<HistoryTab> {
  String _selectedFilter = 'Semua'; // 'Semua', 'Darurat', 'Jadwal', 'Manual'
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _exportCsv() {
    final csvData = widget.service.generateCsvReport();
    Clipboard.setData(ClipboardData(text: csvData));

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.download_done_rounded, color: AppColors.primary, size: 26),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Ekspor Laporan CSV',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Laporan riwayat insiden dan telemetri berhasil digenerate dan disalin ke clipboard.',
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              constraints: const BoxConstraints(maxHeight: 140),
              decoration: BoxDecoration(
                color: AppColors.surfaceSubtle,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border),
              ),
              child: SingleChildScrollView(
                child: Text(
                  csvData,
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 10, color: AppColors.textSecondary),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup', style: TextStyle(color: AppColors.primaryDark, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final unit = widget.service.currentUnit;
    final allLogs = widget.service.incidentLogs;

    // Filter logs
    final filteredLogs = allLogs.where((log) {
      if (_selectedFilter != 'Semua' && log.categoryLabel != _selectedFilter) {
        return false;
      }
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        final matchTitle = log.title.toLowerCase().contains(q);
        final matchDesc = log.description.toLowerCase().contains(q);
        return matchTitle || matchDesc;
      }
      return true;
    }).toList();

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                LanguageService.instance.t('RIWAYAT KEJADIAN', 'INCIDENT HISTORY'),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.6,
                  color: AppColors.textPrimary,
                ),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryLight,
                  foregroundColor: AppColors.primaryDark,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                ),
                onPressed: _exportCsv,
                icon: const Icon(Icons.file_download_outlined, size: 16),
                label: Text(
                  LanguageService.instance.t('Ekspor CSV', 'Export CSV'),
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // 1. Grafik Telemetri Real-time 60 Detik
          TelemetryChartWidget(
            history: widget.service.gasHistory,
            currentPpm: unit.gasPpm,
            unitName: '${unit.id} • ${unit.name}',
          ),

          const SizedBox(height: 16),

          // 2. Kotak Pencarian
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Cari riwayat insiden dapur...',
              hintStyle: const TextStyle(fontSize: 12, color: AppColors.textMuted),
              prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textMuted, size: 20),
              filled: true,
              fillColor: AppColors.surface,
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
              ),
            ),
            onChanged: (val) => setState(() => _searchQuery = val),
          ),

          const SizedBox(height: 12),

          // 3. Filter Chips Kategori
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ['Semua', 'Darurat', 'Jadwal', 'Manual'].map((filter) {
                final isSelected = _selectedFilter == filter;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(filter),
                    selected: isSelected,
                    selectedColor: AppColors.primary,
                    backgroundColor: AppColors.surfaceSubtle,
                    checkmarkColor: Colors.white,
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? Colors.white : AppColors.textSecondary,
                    ),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    side: BorderSide(color: isSelected ? AppColors.primary : AppColors.border),
                    onSelected: (_) => setState(() => _selectedFilter = filter),
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 14),

          // 4. Daftar Kartu Riwayat Insiden (Proposal Hal 6 Screenshot Kanan)
          if (filteredLogs.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              alignment: Alignment.center,
              child: const Column(
                children: [
                  Icon(Icons.inbox_rounded, color: AppColors.textMuted, size: 36),
                  SizedBox(height: 8),
                  Text('Tidak ada riwayat untuk filter ini.', style: TextStyle(color: AppColors.textMuted)),
                ],
              ),
            )
          else
            ...filteredLogs.map((log) => _buildIncidentTile(log)),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildIncidentTile(IncidentLog log) {
    IconData icon;
    Color iconColor;
    Color iconBg;

    final isValveOpen = log.valveStatus.toUpperCase().contains('TERBUKA');
    final isDanger = log.type == IncidentType.danger;

    switch (log.type) {
      case IncidentType.danger:
        icon = Icons.warning_rounded;
        iconColor = AppColors.danger;
        iconBg = AppColors.dangerLight;
        break;
      case IncidentType.warning:
        icon = Icons.error_outline_rounded;
        iconColor = AppColors.warning;
        iconBg = AppColors.warningLight;
        break;
      case IncidentType.schedule:
        icon = Icons.calendar_today_rounded;
        iconColor = const Color(0xFF7C3AED);
        iconBg = const Color(0xFFEDE9FE);
        break;
      case IncidentType.manual:
        if (isValveOpen) {
          icon = Icons.lock_open_rounded;
          iconColor = AppColors.accent; // Teal Green #10A88A
          iconBg = AppColors.accentLight; // Soft Teal #D1F2EC
        } else {
          icon = Icons.lock_rounded;
          iconColor = AppColors.primary; // Primary Blue #0B4F9C
          iconBg = AppColors.primaryLight; // Soft Blue #D6E4F5
        }
        break;
      case IncidentType.normal:
        icon = Icons.check_circle_outline_rounded;
        iconColor = AppColors.accent;
        iconBg = AppColors.accentLight;
        break;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDanger ? AppColors.dangerBorder : AppColors.border,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        log.title,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: isDanger ? AppColors.dangerDark : AppColors.textPrimary,
                        ),
                      ),
                    ),
                    Text(
                      log.timeStr,
                      style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  log.description,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: isDanger
                        ? AppColors.dangerLight
                        : isValveOpen
                            ? AppColors.accentLight
                            : AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isValveOpen ? Icons.lock_open_rounded : Icons.lock_rounded,
                        size: 11,
                        color: isDanger
                            ? AppColors.dangerDark
                            : isValveOpen
                                ? AppColors.accentDark
                                : AppColors.primaryDark,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Katup: ${log.valveStatus}',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          color: isDanger
                              ? AppColors.dangerDark
                              : isValveOpen
                                  ? AppColors.accentDark
                                  : AppColors.primaryDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
