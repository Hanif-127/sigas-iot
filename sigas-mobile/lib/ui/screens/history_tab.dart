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
  String _selectedFilterKey = 'all'; // 'all', 'danger', 'schedule', 'manual'
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _formatLogTitle(String title, LanguageService lang) {
    if (!lang.isEnglish) return title;
    switch (title) {
      case 'Kondisi Membaik':
        return 'Condition Normalized';
      case 'DARURAT — Kebocoran Gas':
        return 'EMERGENCY — Gas Leak Detected';
      case 'Waspada Rembesan Gas':
        return 'Warning — Gas Seepage';
      case 'Auto-Lock Terjadwal (Malam)':
        return 'Scheduled Auto-Lock (Night)';
      case 'Manual — Sakelar Dibuka Pengguna':
        return 'Manual — Valve Opened by User';
      case 'Manual — Sakelar Ditutup Pengguna':
        return 'Manual — Valve Closed by User';
      case 'Timer Masak Selesai':
        return 'Cooking Timer Expired';
      case 'Uji Respon & Diagnostik Selesai':
        return 'Diagnostic Self-Test Completed';
      default:
        return title;
    }
  }

  String _formatLogTime(String timeStr, LanguageService lang) {
    if (!lang.isEnglish) return timeStr;
    return timeStr
        .replaceAll('Hari ini', 'Today')
        .replaceAll('Kemarin', 'Yesterday');
  }

  String _formatLogDesc(String desc, LanguageService lang) {
    if (!lang.isEnglish) return desc;
    if (desc.contains('Gas turun ke rentang normal')) {
      return desc
          .replaceAll('Gas turun ke rentang normal', 'Gas decreased to normal range')
          .replaceAll('Katup siap digunakan.', 'Valve ready for use.');
    }
    if (desc.contains('Terdeteksi') && desc.contains('di atas ambang batas')) {
      return desc
          .replaceAll('Terdeteksi', 'Detected')
          .replaceAll(
            'di atas ambang batas. Solenoid valve otomatis diputus (<0.2s) & sirine aktif.',
            'above safety threshold. Solenoid valve automatically cut off (<0.2s) & alarm triggered.',
          );
    }
    if (desc.contains('Sensor mendeteksi') && desc.contains('melewati batas waspada')) {
      return desc
          .replaceAll('Sensor mendeteksi', 'Sensor detected')
          .replaceAll(
            'melewati batas waspada 200 PPM. Notifikasi dikirim.',
            'exceeding 200 PPM warning threshold. Alert sent.',
          );
    }
    if (desc.contains('Katup diputus otomatis sesuai jadwal tutup')) {
      return desc
          .replaceAll('Katup diputus otomatis sesuai jadwal tutup kios', 'Valve auto-locked per kitchen closing schedule')
          .replaceAll('Dapur aman saat ditinggal.', 'Kitchen secured.');
    }
    if (desc.contains('Pengguna membuka aliran gas regulator melalui tombol aplikasi.')) {
      return desc.replaceAll('Pengguna membuka aliran gas regulator melalui tombol aplikasi.', 'User opened gas valve via mobile app toggle.');
    }
    if (desc.contains('Pengguna memutus aliran gas regulator melalui tombol aplikasi.')) {
      return desc.replaceAll('Pengguna memutus aliran gas regulator melalui tombol aplikasi.', 'User cut off gas valve via mobile app toggle.');
    }
    return desc;
  }

  void _exportCsv() {
    final lang = LanguageService.instance;
    final csvData = widget.service.generateCsvReport();
    Clipboard.setData(ClipboardData(text: csvData));

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.download_done_rounded, color: AppColors.primary, size: 26),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                lang.t('Ekspor Laporan CSV', 'Export CSV Report'),
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              lang.t(
                'Laporan riwayat insiden dan telemetri berhasil digenerate dan disalin ke clipboard.',
                'Incident history and telemetry report copied to clipboard.',
              ),
              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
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
            child: Text(
              lang.t('Tutup', 'Close'),
              style: const TextStyle(color: AppColors.primaryDark, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = LanguageService.instance;
    final unit = widget.service.currentUnit;
    final allLogs = widget.service.incidentLogs;

    // Filter logs
    final filteredLogs = allLogs.where((log) {
      if (_selectedFilterKey == 'danger' && log.type != IncidentType.danger && log.type != IncidentType.warning) {
        return false;
      }
      if (_selectedFilterKey == 'schedule' && log.type != IncidentType.schedule) {
        return false;
      }
      if (_selectedFilterKey == 'manual' && log.type != IncidentType.manual) {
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

    final filterOptions = [
      {'key': 'all', 'label': lang.t('Semua', 'All')},
      {'key': 'danger', 'label': lang.t('Darurat', 'Emergency')},
      {'key': 'schedule', 'label': lang.t('Jadwal', 'Schedule')},
      {'key': 'manual', 'label': lang.t('Manual', 'Manual')},
    ];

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
                lang.t('RIWAYAT KEJADIAN', 'INCIDENT HISTORY'),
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
                  lang.t('Ekspor CSV', 'Export CSV'),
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
              hintText: lang.t('Cari riwayat insiden dapur...', 'Search kitchen incident history...'),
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
              children: filterOptions.map((opt) {
                final isSelected = _selectedFilterKey == opt['key'];
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(opt['label'] as String),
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
                    onSelected: (_) => setState(() => _selectedFilterKey = opt['key'] as String),
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 14),

          // 4. Daftar Kartu Riwayat Insiden
          if (filteredLogs.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              alignment: Alignment.center,
              child: Column(
                children: [
                  const Icon(Icons.inbox_rounded, color: AppColors.textMuted, size: 36),
                  const SizedBox(height: 8),
                  Text(
                    lang.t('Tidak ada riwayat untuk filter ini.', 'No incident history for this filter.'),
                    style: const TextStyle(color: AppColors.textMuted),
                  ),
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
    final lang = LanguageService.instance;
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
          iconColor = AppColors.accent;
          iconBg = AppColors.accentLight;
        } else {
          icon = Icons.lock_rounded;
          iconColor = AppColors.primary;
          iconBg = AppColors.primaryLight;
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
                        _formatLogTitle(log.title, lang),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: isDanger ? AppColors.dangerDark : AppColors.textPrimary,
                        ),
                      ),
                    ),
                    Text(
                      _formatLogTime(log.timeStr, lang),
                      style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  _formatLogDesc(log.description, lang),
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
                        '${lang.t("Katup", "Valve")}: ${isValveOpen ? lang.t("TERBUKA", "OPEN") : lang.t("TERTUTUP", "CLOSED")}',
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
