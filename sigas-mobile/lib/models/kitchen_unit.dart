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
  final ValveStatus valveStatus;
  final SystemSafetyState safetyState;
  final bool isConnected;
  final bool isBuzzerActive;
  final bool isBuzzerMuted;
  final String openTime;  // e.g. "06:00"
  final String closeTime; // e.g. "21:00"
  final List<String> activeDays; // e.g. ["S", "S", "R", "K", "J"]
  final bool scheduleEnabled;
  final bool timerActive;
  final bool timerPaused;
  final int timerRemainingSec;
  final int timerTargetSec;
  final bool timerExpired;
  final bool manualOverrideClosed;
  final DateTime lastUpdated;
  final String? lastLatency;
  final String pairingPin; // PIN Keamanan 6 Digit untuk pairing perangkat
  final String iconKey;    // 'stove', 'wok', 'grill', 'store', 'bakery', 'cafe', 'tank'

  const KitchenUnit({
    required this.id,
    required this.name,
    required this.category,
    required this.gasPpm,
    required this.temperature,
    required this.humidity,
    required this.valveStatus,
    required this.safetyState,
    this.isConnected = true,
    this.isBuzzerActive = false,
    this.isBuzzerMuted = false,
    this.openTime = '06:00',
    this.closeTime = '21:00',
    this.activeDays = const ['S', 'S', 'R', 'K', 'J'],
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
  });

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
  }) {
    return KitchenUnit(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      gasPpm: gasPpm ?? this.gasPpm,
      temperature: temperature ?? this.temperature,
      humidity: humidity ?? this.humidity,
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
    );
  }

  /// Konversi dari JSON Firebase
  factory KitchenUnit.fromJson(Map<String, dynamic> json, {String id = 'U-01'}) {
    final telemetry = json['telemetry'] as Map<String, dynamic>? ?? {};
    final valve = json['valve'] as Map<String, dynamic>? ?? {};
    final schedule = json['schedule'] as Map<String, dynamic>? ?? {};
    final auth = json['auth'] as Map<String, dynamic>? ?? {};

    final gas = (telemetry['gas_ppm'] as num?)?.toDouble() ?? 85.0;
    final temp = (telemetry['temp_c'] as num?)?.toDouble() ?? 28.0;
    final hum = (telemetry['humidity'] as num?)?.toDouble() ?? 60.0;
    final valveStateStr = (valve['state'] as String?)?.toUpperCase() ?? 'OPEN';
    final isValveOpen = valveStateStr == 'OPEN';

    SystemSafetyState state = SystemSafetyState.normal;
    if (gas >= AppConfig.gasEmergencyPpm || temp >= AppConfig.tempEmergency) {
      state = SystemSafetyState.emergency;
    } else if (gas >= AppConfig.gasWarningPpm) {
      state = SystemSafetyState.warning;
    }

    return KitchenUnit(
      id: id,
      name: json['name'] as String? ?? 'Warung Rames',
      category: json['category'] as String? ?? 'Tabung LPG 3 kg • Dapur Masak Utama',
      gasPpm: gas,
      temperature: temp,
      humidity: hum,
      valveStatus: isValveOpen ? ValveStatus.open : ValveStatus.closed,
      safetyState: state,
      isConnected: (telemetry['online'] as bool?) ?? true,
      isBuzzerActive: state == SystemSafetyState.emergency,
      openTime: (schedule['open_time'] as String?) ?? '06:00',
      closeTime: (schedule['close_time'] as String?) ?? '21:00',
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
