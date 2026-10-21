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
  final DateTime lastUpdated;
  final String? lastLatency;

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
    required this.lastUpdated,
    this.lastLatency = '0.32s',
  });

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
    DateTime? lastUpdated,
    String? lastLatency,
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
      lastUpdated: lastUpdated ?? this.lastUpdated,
      lastLatency: lastLatency ?? this.lastLatency,
    );
  }

  /// Konversi dari JSON Firebase
  factory KitchenUnit.fromJson(Map<String, dynamic> json, {String id = 'U-01'}) {
    final telemetry = json['telemetry'] as Map<String, dynamic>? ?? {};
    final valve = json['valve'] as Map<String, dynamic>? ?? {};
    final schedule = json['schedule'] as Map<String, dynamic>? ?? {};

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
    );
  }

  /// Konversi ke JSON Firebase
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'category': category,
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
