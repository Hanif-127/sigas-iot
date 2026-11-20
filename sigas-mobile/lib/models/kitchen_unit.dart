import 'package:flutter/material.dart';
import '../constants/app_config.dart';

/// Status Keamanan Hirarki SIGAS
enum SystemSafetyState {
  normal,    // Dapur Aman, Gas Mengalir
  warning,   // Waspada Rembesan Ringan
  emergency, // Darurat Kebocoran Gas / Suhu Api Ekstrem (Katup Diputus Otomatis)
  scheduled, // Katup Terkunci Otomatis di Luar Jam Operasional
}

/// Status Katup Gas Regulator
enum ValveStatus {
  open,   // Gas Mengalir (Terbuka)
  closed, // Gas Diputus (Tertutup)
}

/// Model Unit Dapur SIGAS (Mendukung Multi-Unit Sentra Kuliner)
class KitchenUnit {
  final String id;
  final String name;
  final String category; // e.g. "Tabung LPG 3 kg • Dapur Masak Utama"
  final double gasPpm;
  final double temperature;
  final double humidity;
  final double sensorR0;
  final double mq6Mv;
  final bool mq6Valid;
  final bool dhtValid;
  final bool rtcValid;
  final ValveStatus valveStatus;
  final SystemSafetyState safetyState;
  final bool isConnected;
  final bool isBuzzerActive;
  final bool isBuzzerMuted;
  final String openTime;  // e.g. "06:00"
  final String closeTime; // e.g. "21:00"
  final List<String> activeDays; // e.g. ["Sen", "Sel", "Rab", "Kam", "Jum"]
  final bool scheduleEnabled;
  final bool timerActive;
  final bool timerPaused;
  final int timerRemainingSec;
  final int timerTargetSec;
  final bool timerExpired;
  final bool manualOverrideClosed;
  final DateTime lastUpdated;
  final String? lastLatency;
  final String pairingPin; // PIN / token verifikasi lokal (bukan untuk penyimpanan plaintext cloud)
  final String iconKey;    // 'stove', 'wok', 'grill', 'store', 'bakery', 'cafe', 'tank'
  final String userRole;   // 'OWNER' (Pemilik Penuh) | 'STAFF' (Karyawan Operasional)

  bool get isOwner => userRole.toUpperCase() != 'STAFF';
  bool get isStaff => userRole.toUpperCase() == 'STAFF';

  const KitchenUnit({
    required this.id,
    required this.name,
    required this.category,
    required this.gasPpm,
    required this.temperature,
    required this.humidity,
    this.sensorR0 = 0.0,
    this.mq6Mv = 0.0,
    this.mq6Valid = true,
    this.dhtValid = true,
    this.rtcValid = true,
    required this.valveStatus,
    required this.safetyState,
    this.isConnected = true,
    this.isBuzzerActive = false,
    this.isBuzzerMuted = false,
    this.openTime = '06:00',
    this.closeTime = '21:00',
    this.activeDays = const ['Sen', 'Sel', 'Rab', 'Kam', 'Jum'],
    this.scheduleEnabled = true,
    this.timerActive = false,
    this.timerPaused = false,
    this.timerRemainingSec = 0,
    this.timerTargetSec = 0,
    this.timerExpired = false,
    this.manualOverrideClosed = false,
    required this.lastUpdated,
    this.lastLatency = '0.32s',
    this.pairingPin = '123456',
    this.iconKey = 'stove',
    this.userRole = 'OWNER',
  });

  /// Bit 0 = Minggu, Bit 1 = Senin .. Bit 6 = Sabtu (sesuai ESP32 RTClib dayOfTheWeek)
  static int bitmaskFromDays(List<String> days) {
    int mask = 0;
    for (final d in days) {
      final norm = d.trim().toUpperCase();
      if (norm == 'MIN' || norm == 'M') mask |= (1 << 0);
      if (norm == 'SEN') mask |= (1 << 1);
      if (norm == 'SEL') mask |= (1 << 2);
      if (norm == 'RAB' || norm == 'R') mask |= (1 << 3);
      if (norm == 'KAM' || norm == 'K') mask |= (1 << 4);
      if (norm == 'JUM' || norm == 'J') mask |= (1 << 5);
      if (norm == 'SAB') mask |= (1 << 6);
      if (norm == 'S') {
        // Kompatibilitas format singkat lama 'S' -> Senin, Selasa, Sabtu
        mask |= (1 << 1) | (1 << 2) | (1 << 6);
      }
    }
    return mask == 0 ? 0x7F : mask;
  }

  /// Konversi bitmask hari ESP32 menjadi label 3 huruf terurut Sen..Min
  static List<String> daysFromBitmask(int mask) {
    const orderedBits = [
      (1, 'Sen'),
      (2, 'Sel'),
      (3, 'Rab'),
      (4, 'Kam'),
      (5, 'Jum'),
      (6, 'Sab'),
      (0, 'Min'),
    ];
    final result = <String>[];
    for (final entry in orderedBits) {
      if ((mask & (1 << entry.$1)) != 0) {
        result.add(entry.$2);
      }
    }
    return result.isEmpty ? ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'] : result;
  }

  /// Format sisa waktu timer menjadi MM:SS
  String get formattedTimer {
    final m = (timerRemainingSec ~/ 60).toString().padLeft(2, '0');
    final s = (timerRemainingSec % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  /// Ikon representatif untuk perangkat
  IconData get iconData {
    switch (iconKey.toLowerCase()) {
      case 'wok':
        return Icons.restaurant_rounded;
      case 'grill':
        return Icons.outdoor_grill_rounded;
      case 'bakery':
        return Icons.bakery_dining_rounded;
      case 'cafe':
        return Icons.local_cafe_rounded;
      case 'tank':
        return Icons.propane_tank_rounded;
      case 'store':
        return Icons.storefront_rounded;
      case 'stove':
      default:
        return Icons.soup_kitchen_rounded;
    }
  }

  /// Evaluasi tingkat bahaya berdasarkan gas dan suhu
  bool get isGasEmergency => gasPpm >= AppConfig.gasEmergencyPpm;
  bool get isGasWarning => gasPpm >= AppConfig.gasWarningPpm && gasPpm < AppConfig.gasEmergencyPpm;
  bool get isTempEmergency => temperature >= AppConfig.tempEmergency;
  bool get isTempWarning => temperature >= AppConfig.tempWarning && temperature < AppConfig.tempEmergency;

  bool get isValveOpen => valveStatus == ValveStatus.open;

  KitchenUnit copyWith({
    String? id,
    String? name,
    String? category,
    double? gasPpm,
    double? temperature,
    double? humidity,
    double? sensorR0,
    double? mq6Mv,
    bool? mq6Valid,
    bool? dhtValid,
    bool? rtcValid,
    ValveStatus? valveStatus,
    SystemSafetyState? safetyState,
    bool? isConnected,
    bool? isBuzzerActive,
    bool? isBuzzerMuted,
    String? openTime,
    String? closeTime,
    List<String>? activeDays,
    bool? scheduleEnabled,
    bool? timerActive,
    bool? timerPaused,
    int? timerRemainingSec,
    int? timerTargetSec,
    bool? timerExpired,
    bool? manualOverrideClosed,
    DateTime? lastUpdated,
    String? lastLatency,
    String? pairingPin,
    String? iconKey,
    String? userRole,
  }) {
    return KitchenUnit(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      gasPpm: gasPpm ?? this.gasPpm,
      temperature: temperature ?? this.temperature,
      humidity: humidity ?? this.humidity,
      sensorR0: sensorR0 ?? this.sensorR0,
      mq6Mv: mq6Mv ?? this.mq6Mv,
      mq6Valid: mq6Valid ?? this.mq6Valid,
      dhtValid: dhtValid ?? this.dhtValid,
      rtcValid: rtcValid ?? this.rtcValid,
      valveStatus: valveStatus ?? this.valveStatus,
      safetyState: safetyState ?? this.safetyState,
      isConnected: isConnected ?? this.isConnected,
      isBuzzerActive: isBuzzerActive ?? this.isBuzzerActive,
      isBuzzerMuted: isBuzzerMuted ?? this.isBuzzerMuted,
      openTime: openTime ?? this.openTime,
      closeTime: closeTime ?? this.closeTime,
      activeDays: activeDays ?? this.activeDays,
      scheduleEnabled: scheduleEnabled ?? this.scheduleEnabled,
      timerActive: timerActive ?? this.timerActive,
      timerPaused: timerPaused ?? this.timerPaused,
      timerRemainingSec: timerRemainingSec ?? this.timerRemainingSec,
      timerTargetSec: timerTargetSec ?? this.timerTargetSec,
      timerExpired: timerExpired ?? this.timerExpired,
      manualOverrideClosed: manualOverrideClosed ?? this.manualOverrideClosed,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      lastLatency: lastLatency ?? this.lastLatency,
      pairingPin: pairingPin ?? this.pairingPin,
      iconKey: iconKey ?? this.iconKey,
      userRole: userRole ?? this.userRole,
    );
  }

  /// Konversi dari JSON Firebase (mendukung format telemetri ESP32 V3.0 & legacy)
  factory KitchenUnit.fromJson(Map<String, dynamic> json, {String id = 'U-01'}) {
    final telemetry = json['telemetry'] as Map<String, dynamic>? ?? {};
    final valve = json['valve'] as Map<String, dynamic>? ?? {};
    final settingsSchedule = (json['settings'] as Map<String, dynamic>?)?['schedule'] as Map<String, dynamic>?;
    final schedule = settingsSchedule ?? (json['schedule'] as Map<String, dynamic>? ?? {});
    final auth = json['auth'] as Map<String, dynamic>? ?? {};

    final gas = (telemetry['gas_ppm'] as num?)?.toDouble() ?? 0.0;
    final temp = (telemetry['temperature'] as num?)?.toDouble() ??
        (telemetry['temp_c'] as num?)?.toDouble() ??
        0.0;
    final hum = (telemetry['humidity'] as num?)?.toDouble() ?? 0.0;
    final sensorR0 = (telemetry['sensor_r0'] as num?)?.toDouble() ?? 0.0;
    final mq6Mv = (telemetry['mq6_mv'] as num?)?.toDouble() ?? 0.0;
    final mq6Valid = (telemetry['mq6_valid'] as bool?) ?? true;
    final dhtValid = (telemetry['dht_valid'] as bool?) ?? (temp > 0.0);
    final rtcValid = (telemetry['rtc_valid'] as bool?) ?? true;

    final valveStateStr = (telemetry['valve_state'] as String?) ??
        (valve['state'] as String?) ??
        'OPEN';
    final isValveOpen = valveStateStr.toUpperCase() == 'OPEN';
    final safetyStr = (telemetry['safety_state'] as String? ?? '').toUpperCase();

    SystemSafetyState state = SystemSafetyState.normal;
    if (safetyStr == 'DANGER' ||
        safetyStr == 'EMERGENCY' ||
        gas >= AppConfig.gasEmergencyPpm ||
        (dhtValid && temp >= AppConfig.tempEmergency)) {
      state = SystemSafetyState.emergency;
    } else if (safetyStr == 'WARNING' ||
        gas >= AppConfig.gasWarningPpm ||
        (dhtValid && temp >= AppConfig.tempWarning)) {
      state = SystemSafetyState.warning;
    } else if (safetyStr == 'SCHEDULED' || safetyStr == 'SCHEDULE_LOCKED') {
      state = SystemSafetyState.scheduled;
    }

    final daysMask = (schedule['active_days_mask'] as num?)?.toInt();
    final rawDays = (schedule['active_days'] as List<dynamic>?)?.map((e) => e.toString()).toList();
    final activeDays = daysMask != null
        ? daysFromBitmask(daysMask)
        : (rawDays != null && rawDays.isNotEmpty
            ? daysFromBitmask(bitmaskFromDays(rawDays))
            : const ['Sen', 'Sel', 'Rab', 'Kam', 'Jum']);

    return KitchenUnit(
      id: id,
      name: (json['info'] as Map<String, dynamic>?)?['device_name']?.toString() ??
          json['name'] as String? ??
          'SIGAS Unit $id',
      category: json['category'] as String? ?? 'Tabung LPG 3 kg • Dapur Masak Utama',
      gasPpm: gas,
      temperature: temp,
      humidity: hum,
      sensorR0: sensorR0,
      mq6Mv: mq6Mv,
      mq6Valid: mq6Valid,
      dhtValid: dhtValid,
      rtcValid: rtcValid,
      valveStatus: isValveOpen ? ValveStatus.open : ValveStatus.closed,
      safetyState: state,
      isConnected: (telemetry['is_online'] as bool?) ?? (telemetry['online'] as bool?) ?? false,
      isBuzzerActive: (telemetry['buzzer_active'] as bool?) ?? (state == SystemSafetyState.emergency),
      isBuzzerMuted: (telemetry['is_buzzer_muted'] as bool?) ?? false,
      openTime: (schedule['open_time'] as String?) ?? '06:00',
      closeTime: (schedule['close_time'] as String?) ?? '21:00',
      activeDays: activeDays,
      scheduleEnabled: (schedule['enabled'] as bool?) ?? true,
      timerActive: (telemetry['timer_active'] as bool?) ?? false,
      timerPaused: (telemetry['timer_paused'] as bool?) ?? false,
      timerRemainingSec: (telemetry['timer_remaining_sec'] as num?)?.toInt() ?? 0,
      timerTargetSec: (telemetry['timer_target_sec'] as num?)?.toInt() ?? 0,
      timerExpired: (telemetry['timer_expired'] as bool?) ?? (safetyStr == 'TIMER_LOCK'),
      manualOverrideClosed: safetyStr == 'MANUAL_OVERRIDE',
      lastUpdated: DateTime.now(),
      pairingPin: (auth['pin'] as String?) ?? (json['pairing_pin'] as String?) ?? '123456',
      iconKey: json['icon_key'] as String? ?? 'stove',
    );
  }

  /// Konversi ke JSON Firebase
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'category': category,
      'icon_key': iconKey,
      'telemetry': {
        'gas_ppm': gasPpm,
        'temp_c': temperature,
        'humidity': humidity,
        'online': isConnected,
        'timestamp': lastUpdated.toIso8601String(),
      },
      'valve': {
        'state': valveStatus == ValveStatus.open ? 'OPEN' : 'CLOSED',
        'last_latency': lastLatency,
      },
      'schedule': {
        'open_time': openTime,
        'close_time': closeTime,
      },
    };
  }
}
