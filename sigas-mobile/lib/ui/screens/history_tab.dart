import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../constants/app_colors.dart';
import '../../models/incident_log.dart';
import '../../services/sigas_service.dart';
import '../../services/language_service.dart';
import '../../utils/csv_exporter.dart';
import '../widgets/telemetry_chart_widget.dart';

/// Tab 3: Riwayat Kejadian & Grafik Telemetri Real-time (Proposal Hal 6 & 7)
class HistoryTab extends StatefulWidget {
  final SigasService service;
  final Future<File> Function(String csvData, bool isEnglish)? onExportCsvFile;
  final Future<void> Function(File file, bool isEnglish)? onShareCsvFile;

  const HistoryTab({
    super.key,
    required this.service,
    this.onExportCsvFile,
    this.onShareCsvFile,
  });

  @override
  State<HistoryTab> createState() => _HistoryTabState();
}

class _HistoryTabState extends State<HistoryTab> {
  String _selectedFilterKey = 'all'; // 'all', 'danger', 'timer', 'schedule', 'manual'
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
      case 'Pengaturan Jadwal Operasional':
        return 'Operational Schedule Setting';
      case 'Pengaturan Jadwal Dinonaktifkan':
        return 'Operational Schedule Disabled';
      case 'Jadwal Operasional Dihapus':
        return 'Operational Schedule Deleted';
      case 'Jadwal Bertindak — Toko Buka (Katup Dibuka)':
        return 'Schedule Action — Store Open (Valve Opened)';
      case 'Jadwal Bertindak — Toko Tutup (Katup Ditutup)':
        return 'Schedule Action — Store Closed (Valve Closed)';
      case 'Auto-Lock Terjadwal (Malam)':
      case 'Auto-Lock Jadwal Toko':
      case 'Jadwal — Katup Terkunci Malam':
        return 'Schedule Action — Store Closed (Valve Closed)';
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
        return 'Gas Sensor Calibration';
      case 'Sistem Direset Operator':
        return 'System Reset by Operator';
      case 'Perubahan Status':
        return 'Status Change';
      default:
        return title;
    }
  }

  String _formatLogTime(String timeStr, LanguageService lang) {
    return lang.formatLogTimestamp(timeStr);
  }

  String _formatLogDesc(String desc, LanguageService lang) {
    // Selalu hilangkan istilah teknis hardware dari riwayat lama maupun baru agar ramah pengguna
    String res = desc
        .replaceAll('RTC DS3231 mengunci katup', 'Sistem mengunci aliran gas')
        .replaceAll('Solenoid valve otomatis', 'Aliran gas otomatis')
        .replaceAll('Katup solenoid otomatis', 'Aliran gas otomatis')
        .replaceAll('(sinkron layar OLED & knop Rotary KY-040)', '(tersinkron dengan unit SIGAS)');

    if (!lang.isEnglish) return res;

    // 1. Frasa spesifik pembukaan/penutupan katup manual & jadwal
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
    if (res.contains('Jadwal dapur diatur:')) {
      res = res
          .replaceAll('Jadwal dapur diatur:', 'Kitchen schedule set:')
          .replaceAll('Buka', 'Open')
          .replaceAll('Tutup', 'Close');
      res = lang.formatScheduleClocksInText(res);
    }
    if (res.contains('Penguncian otomatis jam operasional toko dinonaktifkan.')) {
      res = res.replaceAll(
        'Penguncian otomatis jam operasional toko dinonaktifkan.',
        'Automatic operating hours locking was disabled.',
      );
    }
    if (res.contains('Pengaturan jadwal buka & tutup dapur dihapus dari sistem.')) {
      res = res.replaceAll(
        'Pengaturan jadwal buka & tutup dapur dihapus dari sistem.',
        'Kitchen open/close schedule setting removed from system.',
      );
    }
    if (res.contains('Di luar jam operasional') && res.contains('mengunci aliran gas')) {
      res = res
          .replaceAll('Di luar jam operasional', 'Outside operating hours')
          .replaceAll('Sistem berhasil mengunci aliran gas secara otomatis.', 'System automatically closed the gas valve (Store Closed).')
          .replaceAll('Sistem mengunci aliran gas otomatis.', 'System automatically closed the gas valve.');
      res = lang.formatScheduleClocksInText(res);
    }
    if (res.contains('Melewati jam tutup dapur') && res.contains('menutup aliran gas')) {
      res = res
          .replaceAll('Melewati jam tutup dapur', 'Passed store closing hours')
          .replaceAll('Sistem berhasil menutup aliran gas secara otomatis.', 'System automatically closed the gas valve (Store Closed).');
      res = lang.formatScheduleClocksInText(res);
    }
    if (res.contains('Memasuki jam operasional') && res.contains('membuka kembali aliran gas')) {
      res = res
          .replaceAll('Memasuki jam operasional', 'Entered operating hours')
          .replaceAll('Sistem berhasil membuka kembali aliran gas secara otomatis.', 'System automatically reopened the gas valve (Store Open).');
      res = lang.formatScheduleClocksInText(res);
    }
    if (res.contains('Memasuki jam operasional') && res.contains('membuka aliran gas')) {
      res = res
          .replaceAll('Memasuki jam operasional', 'Entered operating hours')
          .replaceAll('Sistem berhasil membuka aliran gas secara otomatis.', 'System automatically opened the gas valve (Store Open).')
          .replaceAll('Sistem membuka kembali aliran gas otomatis.', 'System automatically reopened the gas valve.');
      res = lang.formatScheduleClocksInText(res);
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
            'di atas ambang batas. Aliran gas otomatis diputus (<0.2s) & sirine aktif.',
            'above safety threshold. Gas flow automatically cut off (<0.2s) & alarm triggered.',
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
      res = lang.formatScheduleClocksInText(res);
    }
    if (res.contains('Waktu melewati jam tutup toko')) {
      res = res.replaceAll(
        'Waktu melewati jam tutup toko (21:00). Aliran gas dikunci otomatis agar aman ditinggal.',
        'Time passed store closing hours (9:00 PM). Gas line auto-locked for overnight safety.',
      );
      res = lang.formatScheduleClocksInText(res);
    }
    if (res.contains('Sensor unit') && res.contains('Katup ditutup & sirine aktif.')) {
      res = res
          .replaceAll('membaca', 'read')
          .replaceAll('suhu', 'temp')
          .replaceAll('Katup ditutup & sirine aktif.', 'Valve closed & siren triggered.');
    }
    if (res.contains('melewati ambang waspada')) {
      res = res.replaceAll('melewati ambang waspada', 'exceeded warning threshold');
    }
    if (res.contains('Sistem mengunci aliran gas di luar jam operasional')) {
      res = res.replaceAll(
        'Sistem mengunci aliran gas di luar jam operasional',
        'System locked gas flow outside operating hours',
      );
    }
    if (res.contains('Hitung mundur timer masak mencapai 00:00')) {
      res = res
          .replaceAll(
            'Hitung mundur timer masak mencapai 00:00. Aliran gas otomatis ditutup & alarm penanda berbunyi.',
            'Cooking timer countdown reached 00:00. Gas flow automatically shut off & buzzer sounded.',
          )
          .replaceAll('Hitung mundur timer masak mencapai 00:00 pada unit ', 'Cooking timer reached 00:00 on unit ')
          .replaceAll('. Aliran gas ditutup otomatis.', '. Gas flow automatically shut off.');
    }
    if (res.contains('Waktu masak telah habis (00:00)')) {
      res = res.replaceAll(
        'Waktu masak telah habis (00:00). Aliran gas otomatis ditutup oleh sistem.',
        'Cooking time ended (00:00). Gas flow automatically closed by system.',
      );
    }
    if (res.contains('Perubahan posisi katup diterima langsung')) {
      res = res.replaceAll(
        'Perubahan posisi katup diterima langsung dari tombol/kontrol fisik ESP32',
        'Valve position change received directly from device control button',
      );
    }
    if (res.contains('Hitung mundur aktif selama')) {
      res = res
          .replaceAll('Hitung mundur aktif selama', 'Countdown active for')
          .replaceAll('(tersinkron dengan panel & pengatur waktu di unit SIGAS).', '(synced with SIGAS kitchen unit controls).')
          .replaceAll('(tersinkron dengan unit SIGAS).', '(synced with SIGAS kitchen unit).')
          .replaceAll('menit', 'minutes')
          .replaceAll('detik', 'seconds')
          .replaceAll('dtk', 'sec')
          .replaceAll('mnt', 'min');
    }
    if (res.contains('Perintah kalibrasi ulang baseline R0')) {
      res = res.replaceAll(
        'Perintah kalibrasi ulang baseline R0 udara bersih dikirim dari aplikasi.',
        'Clean air baseline recalibration command sent from app.',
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
        'Gas pekat 680 PPM terdeteksi! Aliran gas otomatis ditutup & buzzer aktif.',
        'Dense gas 680 PPM detected! Gas flow auto-closed & buzzer activated.',
      );
    }
    if (res.contains('Suhu ruang dapur melonjak ke 68°C')) {
      res = res.replaceAll(
        'Suhu ruang dapur melonjak ke 68°C. Katup diputus otomatis demi proteksi kebakaran.',
        'Kitchen temperature spiked to 68°C. Valve auto-cut off for fire prevention.',
      );
    }

    return lang.translateDaysInText(res);
  }

  Future<void> _exportCsv() async {
    final lang = LanguageService.instance;
    final csvData = widget.service.generateCsvReport(isEnglish: lang.isEnglish);

    File? savedFile;
    String? saveError;
    try {
      savedFile = widget.onExportCsvFile != null
          ? await widget.onExportCsvFile!(csvData, lang.isEnglish)
          : await CsvExporter.saveCsvFile(csvData, isEnglish: lang.isEnglish);
    } catch (e) {
      saveError = e.toString();
    }

    if (!mounted) return;
    final fileName = savedFile != null && savedFile.uri.pathSegments.isNotEmpty
        ? savedFile.uri.pathSegments.last
        : CsvExporter.buildFileName(isEnglish: lang.isEnglish);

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
              savedFile != null
                  ? lang.t(
                      'File laporan asli "$fileName" berhasil dibuat dan siap dibagikan ke WhatsApp, Google Drive, atau Email.',
                      'CSV report file "$fileName" has been saved and is ready to share to WhatsApp, Google Drive, or Email.',
                    )
                  : lang.t(
                      'Gagal menyimpan file (.csv) ke perangkat ($saveError). Anda masih dapat menyalin teks CSV di bawah.',
                      'Failed to save .csv file ($saveError). You can still copy the raw CSV text below.',
                    ),
              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
            if (savedFile != null) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.primarySubtle,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.insert_drive_file_outlined, size: 16, color: AppColors.primary),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        savedFile.path,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              constraints: const BoxConstraints(maxHeight: 130),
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
          if (savedFile != null)
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              icon: const Icon(Icons.share_rounded, size: 17),
              label: Text(
                lang.t('Bagikan (.csv)', 'Share (.csv)'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              onPressed: () async {
                final fileToShare = savedFile!;
                if (widget.onShareCsvFile != null) {
                  await widget.onShareCsvFile!(fileToShare, lang.isEnglish);
                } else {
                  await CsvExporter.shareCsvFile(fileToShare, isEnglish: lang.isEnglish);
                }
              },
            ),
          TextButton.icon(
            icon: const Icon(Icons.copy_rounded, size: 16),
            label: Text(lang.t('Salin Teks', 'Copy Text')),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: csvData));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    lang.t('Teks CSV disalin ke papan klip', 'CSV text copied to clipboard'),
                  ),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              lang.t('Tutup', 'Close'),
              style: const TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.bold),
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

    // Filter logs (cocokkan teks asli ID maupun terjemahan EN/ramah pengguna)
    final filteredLogs = allLogs.where((log) {
      if (_selectedFilterKey == 'danger' && log.type != IncidentType.danger && log.type != IncidentType.warning) {
        return false;
      }
      if (_selectedFilterKey == 'timer' && log.type != IncidentType.timer) {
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
        final matchTitle = log.title.toLowerCase().contains(q) ||
            _formatLogTitle(log.title, lang).toLowerCase().contains(q);
        final matchDesc = log.description.toLowerCase().contains(q) ||
            _formatLogDesc(log.description, lang).toLowerCase().contains(q);
        final matchUnit = log.unitName.toLowerCase().contains(q) ||
            log.unitId.toLowerCase().contains(q);
        return matchTitle || matchDesc || matchUnit;
      }
      return true;
    }).toList();

    final timelineEntries = _buildTimelineEntries(filteredLogs);

    final filterOptions = [
      {'key': 'all', 'label': lang.t('Semua', 'All')},
      {'key': 'danger', 'label': lang.t('Darurat', 'Emergency')},
      {'key': 'timer', 'label': lang.t('Timer', 'Timer')},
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
              Expanded(
                child: Text(
                  lang.t('RIWAYAT KEJADIAN', 'INCIDENT HISTORY'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.6,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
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

          // 1. Grafik Tren Telemetri Gas Tersimpan (Lokal + Cloud)
          TelemetryChartWidget(
            history: widget.service.gasHistory,
            currentPpm: unit.gasPpm,
            unitName: '${unit.id} • ${unit.name}',
            historyStartTime: widget.service.gasHistoryStartTime,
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

          // 4. Daftar Kartu Riwayat Insiden (dengan Sub-Histori Aksi Jadwal)
          if (timelineEntries.isEmpty)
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
            ...timelineEntries.map((entry) {
              if (entry.isScheduleGroup) {
                return _buildScheduleGroupTile(entry.primary, entry.subActions, lang);
              }
              return _buildIncidentTile(entry.primary);
            }),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  /// Kelompokkan Sub-Histori Aksi Buka/Tutup Katup ke bawah Pengaturan Jadwal terkait
  List<_TimelineEntry> _buildTimelineEntries(List<IncidentLog> logs) {
    final settings = logs.where((l) => l.isScheduleSetting).toList()
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
    final Map<String, List<IncidentLog>> attachedActions = {
      for (final s in settings) s.id: <IncidentLog>[],
    };
    final List<IncidentLog> standaloneLogs = [];

    for (final log in logs) {
      if (log.isScheduleSetting) continue;

      if (log.isScheduleAction && settings.isNotEmpty) {
        String? targetParentId;
        if (log.parentLogId != null && attachedActions.containsKey(log.parentLogId)) {
          targetParentId = log.parentLogId;
        } else {
          // Fallback untuk log lama: pasangkan ke pengaturan jadwal terakhir pada unit yang sama sebelum/tepat saat aksi
          for (final s in settings.reversed) {
            if (s.unitId == log.unitId &&
                !s.timestamp.isAfter(log.timestamp.add(const Duration(seconds: 2)))) {
              targetParentId = s.id;
              break;
            }
          }
        }
        if (targetParentId != null) {
          attachedActions[targetParentId]!.add(log);
          continue;
        }
      }
      standaloneLogs.add(log);
    }

    final List<_TimelineEntry> entries = [];
    for (final s in settings) {
      final children = attachedActions[s.id]!
        ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
      final latestTs = children.isNotEmpty && children.first.timestamp.isAfter(s.timestamp)
          ? children.first.timestamp
          : s.timestamp;
      entries.add(_TimelineEntry(
        primary: s,
        subActions: children,
        effectiveTimestamp: latestTs,
        isScheduleGroup: true,
      ));
    }
    for (final log in standaloneLogs) {
      entries.add(_TimelineEntry(
        primary: log,
        subActions: const [],
        effectiveTimestamp: log.timestamp,
        isScheduleGroup: false,
      ));
    }

    entries.sort((a, b) => b.effectiveTimestamp.compareTo(a.effectiveTimestamp));
    return entries;
  }

  /// Kartu Induk Pengaturan Jadwal + Sub-Histori Aksi Buka/Tutup Katup
  Widget _buildScheduleGroupTile(
    IncidentLog settingLog,
    List<IncidentLog> subActions,
    LanguageService lang,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDDD6FE)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Pengaturan Jadwal (Induk)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFEDE9FE),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.event_note_rounded, color: Color(0xFF7C3AED), size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 3,
                          child: Text(
                            _formatLogTitle(settingLog.title, lang),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          flex: 2,
                          child: Text(
                            _formatLogTime(settingLog.timeStr, lang),
                            textAlign: TextAlign.right,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _formatLogDesc(settingLog.description, lang),
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEDE9FE),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            lang.t('PENGATURAN JADWAL', 'SCHEDULE SETTING'),
                            style: const TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF6D28D9),
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceSubtle,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            lang.t(
                              '${subActions.length} sub-histori aksi',
                              '${subActions.length} action sub-history',
                            ),
                            style: const TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Daftar Sub-Histori Aksi Jadwal (Toko Buka / Toko Tutup)
          const SizedBox(height: 10),
          Container(
            margin: const EdgeInsets.only(left: 16),
            padding: const EdgeInsets.only(left: 12),
            decoration: const BoxDecoration(
              border: Border(
                left: BorderSide(color: Color(0xFFC4B5FD), width: 2),
              ),
            ),
            child: subActions.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      lang.t(
                        'Sub-histori akan tercatat saat jadwal membuka atau menutup katup gas.',
                        'Sub-history will record when schedule opens or closes the gas valve.',
                      ),
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontStyle: FontStyle.italic,
                        color: AppColors.textMuted,
                      ),
                    ),
                  )
                : Column(
                    children: subActions.map((sub) => _buildScheduleSubActionRow(sub, lang)).toList(),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleSubActionRow(IncidentLog sub, LanguageService lang) {
    final isOpenAction = sub.isScheduleOpenAction || sub.valveStatus.toUpperCase().contains('TERBUKA');
    final accentColor = isOpenAction ? AppColors.accent : const Color(0xFF7C3AED);
    final bgColor = isOpenAction ? AppColors.accentLight.withValues(alpha: 0.45) : const Color(0xFFF5F3FF);
    final borderColor = isOpenAction ? AppColors.accentMuted : const Color(0xFFDDD6FE);

    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              isOpenAction ? Icons.lock_open_rounded : Icons.lock_rounded,
              color: accentColor,
              size: 16,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _formatLogTitle(sub.title, lang),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _formatLogTime(sub.timeStr, lang),
                  style: const TextStyle(fontSize: 9.5, color: AppColors.textMuted, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  _formatLogDesc(sub.description, lang),
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: AppColors.textSecondary,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 5),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: borderColor),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isOpenAction ? Icons.storefront_rounded : Icons.store_mall_directory_outlined,
                        size: 11,
                        color: isOpenAction ? AppColors.accentDark : const Color(0xFF6D28D9),
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          isOpenAction
                              ? lang.t('Toko Buka • Katup TERBUKA', 'Store Open • Valve OPEN')
                              : lang.t('Toko Tutup • Katup TERTUTUP', 'Store Closed • Valve CLOSED'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            color: isOpenAction ? AppColors.accentDark : const Color(0xFF6D28D9),
                          ),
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
      case IncidentType.timer:
        icon = Icons.timer_outlined;
        iconColor = const Color(0xFF0284C7);
        iconBg = const Color(0xFFE0F2FE);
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: Text(
                        _formatLogTitle(log.title, lang),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: isDanger ? AppColors.dangerDark : AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      flex: 2,
                      child: Text(
                        _formatLogTime(log.timeStr, lang),
                        textAlign: TextAlign.right,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
                      ),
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
                      Flexible(
                        child: Text(
                          log.isScheduleOpenAction
                              ? lang.t('Toko Buka • Katup TERBUKA', 'Store Open • Valve OPEN')
                              : log.isScheduleCloseAction
                                  ? lang.t('Toko Tutup • Katup TERTUTUP', 'Store Closed • Valve CLOSED')
                                  : '${lang.t("Katup", "Valve")}: ${isValveOpen ? lang.t("TERBUKA", "OPEN") : lang.t("TERTUTUP", "CLOSED")}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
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

class _TimelineEntry {
  final IncidentLog primary;
  final List<IncidentLog> subActions;
  final DateTime effectiveTimestamp;
  final bool isScheduleGroup;

  const _TimelineEntry({
    required this.primary,
    required this.subActions,
    required this.effectiveTimestamp,
    required this.isScheduleGroup,
  });
}
