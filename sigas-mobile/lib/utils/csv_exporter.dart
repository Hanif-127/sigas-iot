import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Utilitas ekspor laporan riwayat SIGAS ke file .csv asli & lembar bagikan (Share Sheet).
class CsvExporter {
  static String buildFileName({required bool isEnglish, DateTime? timestamp}) {
    final dt = timestamp ?? DateTime.now();
    final yyyy = dt.year.toString().padLeft(4, '0');
    final mm = dt.month.toString().padLeft(2, '0');
    final dd = dt.day.toString().padLeft(2, '0');
    final hh = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    final ss = dt.second.toString().padLeft(2, '0');
    final prefix = isEnglish ? 'sigas_incident_report' : 'sigas_laporan_insiden';
    return '${prefix}_$yyyy$mm${dd}_$hh$min$ss.csv';
  }

  static Future<Directory> _resolveExportDirectory() async {
    try {
      final ext = await getExternalStorageDirectory();
      if (ext != null) return ext;
    } catch (_) {}
    try {
      return await getApplicationDocumentsDirectory();
    } catch (_) {}
    try {
      return await getTemporaryDirectory();
    } catch (_) {}
    return Directory.systemTemp;
  }

  /// Simpan konten CSV ke file .csv UTF-8 (dengan BOM agar terbaca rapi di Excel & Sheets).
  static Future<File> saveCsvFile(
    String csvData, {
    bool isEnglish = false,
    String? customDirectoryPath,
    DateTime? timestamp,
  }) async {
    final baseDir = customDirectoryPath != null
        ? Directory(customDirectoryPath)
        : await _resolveExportDirectory();

    final exportDir = Directory('${baseDir.path}${Platform.pathSeparator}sigas_exports');
    if (!await exportDir.exists()) {
      await exportDir.create(recursive: true);
    }

    final fileName = buildFileName(isEnglish: isEnglish, timestamp: timestamp);
    final file = File('${exportDir.path}${Platform.pathSeparator}$fileName');
    final encoded = utf8.encode('\uFEFF$csvData');
    return file.writeAsBytes(encoded, flush: true);
  }

  /// Buka Android/iOS Share Sheet untuk mengirim file .csv ke WhatsApp, Drive, Email, dll.
  static Future<ShareResult> shareCsvFile(
    File file, {
    required bool isEnglish,
  }) async {
    final fileName = file.uri.pathSegments.isNotEmpty
        ? file.uri.pathSegments.last
        : 'sigas_report.csv';
    return SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'text/csv', name: fileName)],
        subject: isEnglish
            ? 'SIGAS Kitchen Gas Safety Incident Report ($fileName)'
            : 'Laporan Riwayat Keamanan Gas SIGAS ($fileName)',
        text: isEnglish
            ? 'Attached is the kitchen gas safety & telemetry history report from SIGAS Mobile.'
            : 'Terlampir laporan riwayat insiden & telemetri keamanan gas dari SIGAS Mobile.',
      ),
    );
  }
}
