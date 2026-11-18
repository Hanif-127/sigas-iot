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
    if (title.startsWith('Timer Masak Dimulai')) {
      return title
          .replaceAll('Timer Masak Dimulai', 'Cooking Timer Started')
          .replaceAll('menit', 'mins')
          .replaceAll('mnt', 'mins')
          .replaceAll('detik', 'secs')
          .replaceAll('dtk', 'secs');
    }
    switch (title) {
      case 'Kondisi Membaik':
        return 'Condition Normalized';
      case 'DARURAT — Kebocoran Gas':
      case 'DARURAT — Kebocoran Gas Kritis':
        return 'EMERGENCY — Gas Leak Detected';
      case 'DARURAT — Pemutusan Otomatis':
        return 'EMERGENCY — Automatic Cut-Off';
      case 'DARURAT — Suhu Panas Ekstrem':
        return 'EMERGENCY — Extreme Heat / Fire';
      case 'Waspada Rembesan Gas':
      case 'Waspada — Indikasi Rembesan':
      case 'Waspada — Rembesan Gas Terdeteksi':
        return 'Warning — Gas Seepage';
      case 'Auto-Lock Terjadwal (Malam)':
      case 'Auto-Lock Jadwal Toko':
      case 'Jadwal — Katup Terkunci Malam':
        return 'Scheduled Auto-Lock (Night)';
      case 'Manual — Sakelar Dibuka Pengguna':
      case 'Manual — Katup Dibuka Pengguna':
        return 'Manual — Valve Opened by User';
      case 'Manual — Sakelar Ditutup Pengguna':
      case 'Manual — Katup Ditutup Pengguna':
        return 'Manual — Valve Closed by User';
      case 'Katup Dibuka dari Perangkat':
        return 'Valve Opened from Hardware';
      case 'Katup Ditutup dari Perangkat':
        return 'Valve Closed from Hardware';
      case 'Timer Masak Selesai':
      case 'Timer Masak Selesai — Auto Cut-Off':
        return 'Cooking Timer Expired';
      case 'Uji Respon & Diagnostik Selesai':
      case 'Uji Respon & Kalibrasi Otomatis':
        return 'Diagnostic Self-Test Completed';
      case 'Kalibrasi Sensor MQ-6':
        return 'MQ-6 Sensor Calibration';
      case 'Sistem Direset Operator':
        return 'System Reset by Operator';
      case 'Perubahan Status':
        return 'Status Change';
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
    String res = desc;

    // 1. Frasa spesifik pembukaan/penutupan katup manual
    if (res.contains('Pemilik membuka aliran gas via aplikasi untuk persiapan memasak pagi.')) {
      res = res.replaceAll(
        'Pemilik membuka aliran gas via aplikasi untuk persiapan memasak pagi.',
        'Owner opened gas valve via app for morning cooking preparation.',
      );
    }
    if (res.contains('Pengguna membuka kembali aliran gas regulator dari aplikasi SIGAS Mobile.')) {
      res = res.replaceAll(
        'Pengguna membuka kembali aliran gas regulator dari aplikasi SIGAS Mobile.',
        'User re-opened regulator gas valve from SIGAS Mobile app.',
      );
    }
    if (res.contains('Pengguna mematikan aliran gas regulator dari aplikasi SIGAS Mobile.')) {
      res = res.replaceAll(
        'Pengguna mematikan aliran gas regulator dari aplikasi SIGAS Mobile.',
        'User shut off regulator gas valve from SIGAS Mobile app.',
      );
    }
    if (res.contains('Pengguna membuka aliran gas regulator melalui tombol aplikasi.')) {
      res = res.replaceAll(
        'Pengguna membuka aliran gas regulator melalui tombol aplikasi.',
        'User opened gas valve via mobile app toggle.',
      );
    }
    if (res.contains('Pengguna memutus aliran gas regulator melalui tombol aplikasi.')) {
      res = res.replaceAll(
        'Pengguna memutus aliran gas regulator melalui tombol aplikasi.',
        'User cut off gas valve via mobile app toggle.',
      );
    }

    // 2. Normalisasi & Insiden Kebocoran / Suhu
    if (res.contains('Gas turun ke rentang normal')) {
      res = res
          .replaceAll('Gas turun ke rentang normal', 'Gas decreased to normal range')
          .replaceAll('Katup siap digunakan.', 'Valve ready for use.');
    }
    if (res.contains('Terdeteksi') && res.contains('di atas ambang batas')) {
      res = res
          .replaceAll('Terdeteksi', 'Detected')
          .replaceAll(
            'di atas ambang batas. Solenoid valve otomatis diputus (<0.2s) & sirine aktif.',
            'above safety threshold. Solenoid valve automatically cut off (<0.2s) & alarm triggered.',
          );
    }
    if (res.contains('Sensor mendeteksi') && res.contains('melewati batas waspada')) {
      res = res
          .replaceAll('Sensor mendeteksi', 'Sensor detected')
          .replaceAll(
            'melewati batas waspada 200 PPM. Notifikasi dikirim.',
            'exceeding 200 PPM warning threshold. Alert notification sent.',
          );
    }
    if (res.contains('Katup diputus otomatis sesuai jadwal tutup')) {
      res = res
          .replaceAll('Katup diputus otomatis sesuai jadwal tutup kios', 'Valve auto-locked per kitchen closing schedule')
          .replaceAll('Dapur aman saat ditinggal.', 'Kitchen secured.');
    }
    if (res.contains('Waktu melewati jam tutup toko')) {
      res = res.replaceAll(
        'Waktu melewati jam tutup toko (21:00). Aliran gas dikunci otomatis agar aman ditinggal.',
        'Time passed store closing hours (21:00). Gas line auto-locked for overnight safety.',
      );
    }
    if (res.contains('Sensor unit') && res.contains('Katup ditutup & sirine aktif.')) {
      res = res
          .replaceAll('Sensor unit', 'Sensor unit')
          .replaceAll('membaca', 'read')
          .replaceAll('suhu', 'temp')
          .replaceAll('Katup ditutup & sirine aktif.', 'Valve closed & siren triggered.');
    }
    if (res.contains('melewati ambang waspada')) {
      res = res.replaceAll('melewati ambang waspada', 'exceeded warning threshold');
    }
    if (res.contains('RTC DS3231 mengunci katup di luar jam operasional')) {
      res = res.replaceAll(
        'RTC DS3231 mengunci katup di luar jam operasional',
        'RTC DS3231 locked valve outside operating hours',
      );
    }
    if (res.contains('Hitung mundur timer masak mencapai 00:00')) {
      res = res.replaceAll(
        'Hitung mundur timer masak mencapai 00:00. Katup solenoid otomatis diputus & alarm penanda berbunyi.',
        'Cooking timer countdown reached 00:00. Solenoid valve automatically shut off & buzzer sounded.',
      );
    }
    if (res.contains('Perubahan posisi katup diterima langsung')) {
      res = res.replaceAll(
        'Perubahan posisi katup diterima langsung dari tombol/kontrol fisik ESP32',
        'Valve position change received directly from physical ESP32 button',
      );
    }
    if (res.contains('Hitung mundur aktif selama')) {
      res = res
          .replaceAll('Hitung mundur aktif selama', 'Countdown active for')
          .replaceAll('(sinkron layar OLED & knop Rotary KY-040).', '(synced with OLED & Rotary KY-040).')
          .replaceAll('menit', 'minutes')
          .replaceAll('detik', 'seconds')
          .replaceAll('dtk', 'sec')
          .replaceAll('mnt', 'min');
    }
    if (res.contains('Perintah kalibrasi ulang baseline R0')) {
      res = res.replaceAll(
        'Perintah kalibrasi ulang baseline R0 udara bersih dikirim dari aplikasi.',
        'Clean air R0 baseline recalibration command sent from app.',
      );
    }
    if (res.contains('Sistem proteksi dan baseline sensor berhasil diverifikasi')) {
      res = res.replaceAll(
        'Sistem proteksi dan baseline sensor berhasil diverifikasi & disinkronkan.',
        'Protection system & sensor baseline successfully verified & synced.',
      );
    }
    if (res.contains('Operator meminta pemulihan status normal')) {
      res = res.replaceAll(
        'Operator meminta pemulihan status normal setelah verifikasi ventilasi dapur aman.',
        'Operator requested normal status restore after kitchen ventilation verified safe.',
      );
    }
    if (res.contains('Konsentrasi gas mencapai 275 PPM')) {
      res = res.replaceAll(
        'Konsentrasi gas mencapai 275 PPM. Segera periksa sambungan selang regulator.',
        'Gas concentration reached 275 PPM. Inspect regulator hose connections immediately.',
      );
    }
    if (res.contains('Gas pekat 680 PPM terdeteksi')) {
      res = res.replaceAll(
        'Gas pekat 680 PPM terdeteksi! Solenoid valve otomatis menutup aliran gas & buzzer aktif.',
        'Dense gas 680 PPM detected! Solenoid valve auto-cut off gas flow & buzzer activated.',
      );
    }
    if (res.contains('Suhu ruang dapur melonjak ke 68°C')) {
      res = res.replaceAll(
        'Suhu ruang dapur melonjak ke 68°C. Katup diputus otomatis demi proteksi kebakaran.',
        'Kitchen temperature spiked to 68°C. Valve auto-cut off for fire prevention.',
      );
    }

    return res;
  }

  void _exportCsv() {
    final lang = LanguageService.instance;
    final csvData = widget.service.generateCsvReport(isEnglish: lang.isEnglish);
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
