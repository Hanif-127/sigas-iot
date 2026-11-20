/// Jenis Kejadian Log Insiden
enum IncidentType {
  danger,   // Darurat Kebocoran Gas / Api Panas
  warning,  // Waspada Rembesan Ringan
  schedule, // Penguncian Otomatis Jadwal Tutup Toko
  timer,    // Timer Masak Otomatis (Mulai & Cut-Off)
  manual,   // Kendali Sakelar Katup Manual dari Aplikasi
  normal,   // Kondisi Membaik / Normal
}

/// Model Riwayat Kejadian (Incident & Safety Log)
class IncidentLog {
  final String id;
  final String unitId;
  final String unitName;
  final IncidentType type;
  final String title;
  final String description;
  final String timeStr;
  final DateTime timestamp;
  final String valveStatus; // "TERKUNCI TUTUP", "TERBUKA", "TUTUP"
  final String? scheduleRole; // 'setting' | 'action_open' | 'action_close'
  final String? parentLogId;

  const IncidentLog({
    required this.id,
    required this.unitId,
    required this.unitName,
    required this.type,
    required this.title,
    required this.description,
    required this.timeStr,
    required this.timestamp,
    required this.valveStatus,
    this.scheduleRole,
    this.parentLogId,
  });

  bool get isScheduleSetting {
    if (type != IncidentType.schedule) return false;
    if (scheduleRole == 'setting') return true;
    return title.contains('Pengaturan Jadwal') || title.contains('Jadwal Operasional Dihapus');
  }

  bool get isScheduleOpenAction {
    if (type != IncidentType.schedule) return false;
    if (scheduleRole == 'action_open') return true;
    return title.contains('Toko Buka') || title.contains('Katup Dibuka');
  }

  bool get isScheduleCloseAction {
    if (type != IncidentType.schedule) return false;
    if (scheduleRole == 'action_close') return true;
    return title.contains('Toko Tutup') ||
        title.contains('Auto-Lock') ||
        title.contains('Katup Terkunci Malam');
  }

  bool get isScheduleAction => isScheduleOpenAction || isScheduleCloseAction;

  String get categoryLabel {
    switch (type) {
      case IncidentType.danger:
        return 'Darurat';
      case IncidentType.warning:
        return 'Darurat';
      case IncidentType.schedule:
        return 'Jadwal';
      case IncidentType.timer:
        return 'Timer';
      case IncidentType.manual:
        return 'Manual';
      case IncidentType.normal:
        return 'Normal';
    }
  }

  factory IncidentLog.fromJson(Map<String, dynamic> json) {
    final typeStr = json['type'] as String? ?? 'danger';
    IncidentType type;
    switch (typeStr.toLowerCase()) {
      case 'danger':
      case 'darurat':
        type = IncidentType.danger;
        break;
      case 'warning':
      case 'waspada':
        type = IncidentType.warning;
        break;
      case 'schedule':
      case 'jadwal':
        type = IncidentType.schedule;
        break;
      case 'timer':
      case 'timer_masak':
        type = IncidentType.timer;
        break;
      case 'manual':
        type = IncidentType.manual;
        break;
      default:
        type = IncidentType.normal;
    }

    // Kompatibilitas mundur log lama di RTDB: riwayat Timer Masak terdahulu disimpan bertipe 'schedule'
    if (type == IncidentType.schedule) {
      final rawTitle = (json['title'] as String? ?? '').toLowerCase();
      if (rawTitle.contains('timer masak') || rawTitle.contains('cooking timer')) {
        type = IncidentType.timer;
      }
    }

    DateTime resolvedTimestamp = DateTime.now();
    final rawIso = json['timestamp']?.toString();
    final parsedIso = rawIso != null ? DateTime.tryParse(rawIso) : null;
    if (parsedIso != null) {
      resolvedTimestamp = parsedIso.toLocal();
    } else if (json['server_ts'] is num) {
      resolvedTimestamp = DateTime.fromMillisecondsSinceEpoch(
        (json['server_ts'] as num).toInt(),
      ).toLocal();
    } else if (json['epoch_ms'] is num) {
      resolvedTimestamp = DateTime.fromMillisecondsSinceEpoch(
        (json['epoch_ms'] as num).toInt(),
      ).toLocal();
    }

    String resolvedTimeStr = json['time_str'] as String? ?? '';
    if (resolvedTimeStr.isEmpty || resolvedTimeStr.endsWith('- Perangkat')) {
      final hh = resolvedTimestamp.hour.toString().padLeft(2, '0');
      final mm = resolvedTimestamp.minute.toString().padLeft(2, '0');
      final now = DateTime.now();
      final isToday = resolvedTimestamp.year == now.year &&
          resolvedTimestamp.month == now.month &&
          resolvedTimestamp.day == now.day;
      final isYesterday = resolvedTimestamp.year == now.subtract(const Duration(days: 1)).year &&
          resolvedTimestamp.month == now.subtract(const Duration(days: 1)).month &&
          resolvedTimestamp.day == now.subtract(const Duration(days: 1)).day;
      final dayPart = isToday
          ? 'Hari ini'
          : (isYesterday
              ? 'Kemarin'
              : '${resolvedTimestamp.day.toString().padLeft(2, '0')}/${resolvedTimestamp.month.toString().padLeft(2, '0')}');
      resolvedTimeStr = '$hh:$mm - $dayPart';
    }

    return IncidentLog(
      id: json['id'] as String? ?? DateTime.now().millisecondsSinceEpoch.toString(),
      unitId: json['unit_id'] as String? ?? 'U-01',
      unitName: json['unit_name'] as String? ?? 'Warung Rames',
      type: type,
      title: json['title'] as String? ?? 'Perubahan Status',
      description: json['description'] as String? ?? '',
      timeStr: resolvedTimeStr,
      timestamp: resolvedTimestamp,
      valveStatus: json['valve_status'] as String? ?? 'TERBUKA',
      scheduleRole: json['schedule_role'] as String?,
      parentLogId: json['parent_log_id'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'unit_id': unitId,
      'unit_name': unitName,
      'type': type.name,
      'title': title,
      'description': description,
      'time_str': timeStr,
      'timestamp': timestamp.toIso8601String(),
      'valve_status': valveStatus,
      if (scheduleRole != null) 'schedule_role': scheduleRole,
      if (parentLogId != null) 'parent_log_id': parentLogId,
    };
  }
}
