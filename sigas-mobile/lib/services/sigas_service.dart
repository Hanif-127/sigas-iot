import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../constants/app_config.dart';
import '../models/kitchen_unit.dart';
import '../models/incident_log.dart';
import '../models/schedule_model.dart';

/// Notification Toast Event
class ToastMessage {
  final String title;
  final String message;
  final String type; // 'info', 'warning', 'danger', 'success'
  final DateTime timestamp;

  ToastMessage({
    required this.title,
    required this.message,
    this.type = 'info',
  }) : timestamp = DateTime.now();
}

/// Service Utama SIGAS: Logika Hirarki 3 Lapis, Sinkronisasi Telemetri, & Multi-Unit
class SigasService extends ChangeNotifier {
  // Multi-unit sentra kuliner
  final List<KitchenUnit> _units = [
    KitchenUnit(
      id: 'U-01',
      name: 'Warung Rames',
      category: 'Tabung LPG 3 kg • Dapur Masak Utama',
      gasPpm: 86.0,
      temperature: 28.0,
      humidity: 62.0,
      valveStatus: ValveStatus.open,
      safetyState: SystemSafetyState.normal,
      isConnected: true,
      openTime: '06:00',
      closeTime: '21:00',
      activeDays: const ['S', 'S', 'R', 'K', 'J'],
      lastUpdated: DateTime.now(),
      lastLatency: '0.32s',
    ),
    KitchenUnit(
      id: 'U-02',
      name: 'Warung Ayam Goreng',
      category: 'Tabung LPG 3 kg • Rak Bawah Gerobak',
      gasPpm: 110.0,
      temperature: 29.5,
      humidity: 58.0,
      valveStatus: ValveStatus.open,
      safetyState: SystemSafetyState.normal,
      isConnected: true,
      openTime: '16:30',
      closeTime: '22:00',
      activeDays: const ['S', 'S', 'R', 'K', 'J', 'S', 'M'],
      lastUpdated: DateTime.now(),
      lastLatency: '0.28s',
    ),
    KitchenUnit(
      id: 'U-03',
      name: 'Kios Mie & Bakso',
      category: 'Tabung LPG 3 kg • Kolong Meja Kompor',
      gasPpm: 92.0,
      temperature: 31.0,
      humidity: 65.0,
      valveStatus: ValveStatus.open,
      safetyState: SystemSafetyState.normal,
      isConnected: true,
      openTime: '07:00',
      closeTime: '20:00',
      activeDays: const ['S', 'S', 'R', 'K', 'J', 'S'],
      lastUpdated: DateTime.now(),
      lastLatency: '0.35s',
    ),
  ];

  int _selectedUnitIndex = 0;
  KitchenUnit get currentUnit => _units[_selectedUnitIndex];
  List<KitchenUnit> get allUnits => List.unmodifiable(_units);
  int get selectedUnitIndex => _selectedUnitIndex;

  // Telemetri Riwayat Gas 60 Detik (Chart Stream)
  final List<double> _gasHistory = [85, 86, 85, 87, 86, 85, 88, 86, 85, 86];
  List<double> get gasHistory => List.unmodifiable(_gasHistory);

  // Jadwal Operasional Toko
  final List<ScheduleModel> _schedules = [
    const ScheduleModel(
      id: '1',
      name: 'Hari Kerja (Senin - Jumat)',
      openTime: '06:00',
      closeTime: '21:00',
      activeDays: ['S', 'S', 'R', 'K', 'J'],
      isActive: true,
    ),
    const ScheduleModel(
      id: '2',
      name: 'Akhir Pekan (Sabtu - Minggu)',
      openTime: '08:00',
      closeTime: '22:00',
      activeDays: ['S', 'M'],
      isActive: true,
    ),
  ];
  List<ScheduleModel> get schedules => List.unmodifiable(_schedules);

  // Riwayat Catatan Kejadian (Incident Logs)
  final List<IncidentLog> _incidentLogs = [
    IncidentLog(
      id: 'log-1',
      unitId: 'U-01',
      unitName: 'Warung Rames',
      type: IncidentType.normal,
      title: 'Kondisi Membaik',
      description: 'U-01 Gas turun ke rentang normal (86 PPM). Katup menunggu pembukaan manual aman.',
      timeStr: '09:30 - Hari ini',
      timestamp: DateTime.now().subtract(const Duration(hours: 1)),
      valveStatus: 'TERBUKA',
    ),
    IncidentLog(
      id: 'log-2',
      unitId: 'U-01',
      unitName: 'Warung Rames',
      type: IncidentType.danger,
      title: 'DARURAT — Kebocoran Gas',
      description: 'U-01 Terdeteksi 1.479 PPM di atas ambang batas. Katup servo otomatis diputus (<0.4s) & sirine aktif.',
      timeStr: '13:00 - Hari ini',
      timestamp: DateTime.now().subtract(const Duration(hours: 3)),
      valveStatus: 'TERKUNCI TUTUP',
    ),
    IncidentLog(
      id: 'log-3',
      unitId: 'U-01',
      unitName: 'Warung Rames',
      type: IncidentType.warning,
      title: 'Waspada Rembesan Gas',
      description: 'U-01 Sensor mendeteksi 386 PPM melewati batas waspada 200 PPM. Notifikasi dikirim.',
      timeStr: '12:00 - Hari ini',
      timestamp: DateTime.now().subtract(const Duration(hours: 4)),
      valveStatus: 'TERBUKA',
    ),
    IncidentLog(
      id: 'log-4',
      unitId: 'U-02',
      unitName: 'Warung Ayam Goreng',
      type: IncidentType.schedule,
      title: 'Auto-Lock Terjadwal (Malam)',
      description: 'U-02 Katup diputus otomatis sesuai jadwal tutup kios (22:00). Dapur aman saat ditinggal.',
      timeStr: '22:00 - Kemarin',
      timestamp: DateTime.now().subtract(const Duration(hours: 16)),
      valveStatus: 'TERKUNCI TUTUP',
    ),
    IncidentLog(
      id: 'log-5',
      unitId: 'U-01',
      unitName: 'Warung Rames',
      type: IncidentType.manual,
      title: 'Manual — Sakelar Dibuka Pengguna',
      description: 'U-01 Pemilik membuka aliran gas via aplikasi untuk persiapan memasak pagi.',
      timeStr: '06:00 - Kemarin',
      timestamp: DateTime.now().subtract(const Duration(hours: 32)),
      valveStatus: 'TERBUKA',
    ),
  ];
  List<IncidentLog> get incidentLogs => List.unmodifiable(_incidentLogs);

  // Status Simulasi & Realtime Tick
  Timer? _tickerTimer;
  bool _naturalDriftEnabled = true;
  bool get naturalDriftEnabled => _naturalDriftEnabled;

  // Active Toast
  ToastMessage? _activeToast;
  ToastMessage? get activeToast => _activeToast;

  // Diagnostic State
  bool _isDiagnosticRunning = false;
  bool _isDiagnosticSuccess = false;
  bool get isDiagnosticRunning => _isDiagnosticRunning;
  bool get isDiagnosticSuccess => _isDiagnosticSuccess;

  SigasService() {
    _startTelemetryTicker();
  }

  @override
  void dispose() {
    _tickerTimer?.cancel();
    super.dispose();
  }

  void selectUnit(int index) {
    if (index >= 0 && index < _units.length) {
      _selectedUnitIndex = index;
      notifyListeners();
    }
  }

  void setNaturalDrift(bool value) {
    _naturalDriftEnabled = value;
    notifyListeners();
  }

  /// Timer detak per 1 detik: simulasi fluktuasi sensor halus & pembaruan grafik
  void _startTelemetryTicker() {
    _tickerTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final unit = currentUnit;

      if (_naturalDriftEnabled && unit.safetyState == SystemSafetyState.normal) {
        final rand = Random();
        final gasNoise = (rand.nextDouble() - 0.5) * 3.0;
        final tempNoise = (rand.nextDouble() - 0.5) * 0.15;

        final newGas = (unit.gasPpm + gasNoise).clamp(50.0, 160.0);
        final newTemp = (unit.temperature + tempNoise).clamp(24.0, 36.0);

        _units[_selectedUnitIndex] = unit.copyWith(
          gasPpm: double.parse(newGas.toStringAsFixed(1)),
          temperature: double.parse(newTemp.toStringAsFixed(1)),
          lastUpdated: DateTime.now(),
        );
      }

      // Update gas history buffer (maksimal 20 titik)
      _gasHistory.add(currentUnit.gasPpm);
      if (_gasHistory.length > 20) {
        _gasHistory.removeAt(0);
      }

      notifyListeners();
    });
  }

  /// Tampilkan Pesan Toast Notifikasi
  void showToast(String title, String message, {String type = 'info'}) {
    _activeToast = ToastMessage(title: title, message: message, type: type);
    notifyListeners();

    Timer(const Duration(seconds: 4), () {
      if (_activeToast?.title == title) {
        _activeToast = null;
        notifyListeners();
      }
    });
  }

  void dismissToast() {
    _activeToast = null;
    notifyListeners();
  }

  /// ------------------------------------------------------------------------
  /// LOGIKA HIRARKI KEAMANAN 3 LAPIS
  /// ------------------------------------------------------------------------

  /// Buka / Tutup Katup Gas secara Manual dari HP
  bool toggleValveManual() {
    final unit = currentUnit;

    // Safety Interlock: Katup dilarang keras dibuka saat gas/suhu bahaya!
    if (unit.safetyState == SystemSafetyState.emergency) {
      showToast(
        'Aksi Ditolak: Interlock Keamanan!',
        'Katup gas tidak boleh dibuka saat gas atau suhu masih dalam kondisi darurat.',
        type: 'danger',
      );
      return false;
    }

    final newStatus = unit.isValveOpen ? ValveStatus.closed : ValveStatus.open;
    final latency = '${(0.25 + Random().nextDouble() * 0.12).toStringAsFixed(2)}s';

    _units[_selectedUnitIndex] = unit.copyWith(
      valveStatus: newStatus,
      lastLatency: '$latency (Manual)',
      lastUpdated: DateTime.now(),
    );

    if (newStatus == ValveStatus.closed) {
      showToast('Katup Gas Diputus', 'Aliran gas berhasil ditutup secara manual dari HP.', type: 'warning');
      _addLog(
        IncidentType.manual,
        'Manual — Katup Ditutup Pengguna',
        'Pengguna mematikan aliran gas regulator dari aplikasi SIGAS Mobile.',
        'TUTUP',
      );
    } else {
      showToast('Katup Gas Dibuka', 'Aliran gas dibuka kembali untuk operasional dapur.', type: 'success');
      _addLog(
        IncidentType.manual,
        'Manual — Katup Dibuka Pengguna',
        'Pengguna membuka kembali aliran gas regulator dari aplikasi SIGAS Mobile.',
        'TERBUKA',
      );
    }

    notifyListeners();
    return true;
  }

  /// Bisukan Sirine Buzzer Darurat
  void muteBuzzer() {
    final unit = currentUnit;
    _units[_selectedUnitIndex] = unit.copyWith(isBuzzerMuted: true);
    showToast('Buzzer Dibisukan', 'Alarm lokal dapur telah dibisukan. Segera periksa sumber gas.', type: 'warning');
    notifyListeners();
  }

  /// Reset Sistem Setelah Kondisi Darurat Tertangani
  void resetSystemAfterEmergency() {
    _units[_selectedUnitIndex] = currentUnit.copyWith(
      gasPpm: 86.0,
      temperature: 28.0,
      safetyState: SystemSafetyState.normal,
      valveStatus: ValveStatus.open,
      isBuzzerActive: false,
      isBuzzerMuted: false,
      lastUpdated: DateTime.now(),
    );

    showToast('Sistem Direset Normal', 'Kondisi dapur telah dinormalkan dan katup dibuka kembali.', type: 'success');
    _addLog(
      IncidentType.normal,
      'Sistem Direset ke Normal',
      'Operator mereset sistem setelah verifikasi ventilasi dapur aman.',
      'TERBUKA',
    );
    notifyListeners();
  }

  /// Skenario Preset Instan untuk Demonstrasi Dewan Juri
  void applyScenario(String scenarioKey) {
    final unit = currentUnit;
    switch (scenarioKey) {
      case 'normal':
        _units[_selectedUnitIndex] = unit.copyWith(
          gasPpm: 86.0,
          temperature: 28.0,
          humidity: 62.0,
          valveStatus: ValveStatus.open,
          safetyState: SystemSafetyState.normal,
          isBuzzerActive: false,
          isBuzzerMuted: false,
        );
        showToast('Skenario: Dapur Normal', 'Kondisi dapur aman, gas mengalir normal.', type: 'info');
        break;

      case 'warning':
        _units[_selectedUnitIndex] = unit.copyWith(
          gasPpm: 275.0,
          temperature: 32.5,
          safetyState: SystemSafetyState.warning,
        );
        showToast('Skenario: Rembesan Gas', 'Kadar gas 275 PPM melewati batas waspada (200 PPM).', type: 'warning');
        _addLog(
          IncidentType.warning,
          'Waspada — Rembesan Gas Terdeteksi',
          'Konsentrasi gas mencapai 275 PPM. Segera periksa sambungan selang regulator.',
          unit.isValveOpen ? 'TERBUKA' : 'TUTUP',
        );
        break;

      case 'danger_gas':
        // Level 1: Auto-Cutoff Seketika
        _units[_selectedUnitIndex] = unit.copyWith(
          gasPpm: 680.0,
          temperature: 34.0,
          safetyState: SystemSafetyState.emergency,
          valveStatus: ValveStatus.closed,
          isBuzzerActive: true,
          isBuzzerMuted: false,
          lastLatency: '0.36s (Auto Cutoff)',
        );
        showToast(
          '🚨 DARURAT KEBOCORAN GAS!',
          'Gas pekat 680 PPM! Katup servo otomatis diputus (<0.4s) & alarm sirine aktif.',
          type: 'danger',
        );
        _addLog(
          IncidentType.danger,
          'DARURAT — Kebocoran Gas Kritis',
          'Gas pekat 680 PPM terdeteksi! Servo otomatis memutar tuas ke posisi tutup & buzzer aktif.',
          'TERKUNCI TUTUP',
        );
        break;

      case 'danger_temp':
        // Overheat kompor / kebakaran
        _units[_selectedUnitIndex] = unit.copyWith(
          gasPpm: 120.0,
          temperature: 68.0,
          safetyState: SystemSafetyState.emergency,
          valveStatus: ValveStatus.closed,
          isBuzzerActive: true,
          isBuzzerMuted: false,
          lastLatency: '0.31s (Auto Cutoff)',
        );
        showToast(
          '🔥 DARURAT OVERHEAT / API!',
          'Suhu kompor 68°C berbahaya! Aliran gas dipadamkan otomatis.',
          type: 'danger',
        );
        _addLog(
          IncidentType.danger,
          'DARURAT — Suhu Panas Ekstrem',
          'Suhu ruang dapur melonjak ke 68°C. Katup diputus otomatis demi proteksi kebakaran.',
          'TERKUNCI TUTUP',
        );
        break;

      case 'schedule_lock':
        // Level 2: Scheduled Auto-Lock
        _units[_selectedUnitIndex] = unit.copyWith(
          gasPpm: 75.0,
          safetyState: SystemSafetyState.scheduled,
          valveStatus: ValveStatus.closed,
          isBuzzerActive: false,
          lastLatency: '0.34s (Scheduled)',
        );
        showToast('🌙 Mode Toko Tutup', 'Katup gas otomatis dikunci di luar jam operasional dapur UMKM.', type: 'warning');
        _addLog(
          IncidentType.schedule,
          'Jadwal — Katup Terkunci Malam',
          'Waktu melewati jam tutup toko (21:00). Aliran gas dikunci otomatis agar aman ditinggal.',
          'TERKUNCI TUTUP',
        );
        break;
    }
    notifyListeners();
  }

  /// Tambah Log Baru
  void _addLog(IncidentType type, String title, String desc, String valve) {
    final now = DateTime.now();
    final timeStr = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')} - Hari ini';
    _incidentLogs.insert(
      0,
      IncidentLog(
        id: 'log-${DateTime.now().millisecondsSinceEpoch}',
        unitId: currentUnit.id,
        unitName: currentUnit.name,
        type: type,
        title: title,
        description: desc,
        timeStr: timeStr,
        timestamp: now,
        valveStatus: valve,
      ),
    );
    if (_incidentLogs.length > 50) {
      _incidentLogs.removeLast();
    }
  }

  /// Simpan Pengaturan Jam Operasional Baru
  void saveOperatingHours(String openTime, String closeTime, List<String> activeDays) {
    final unit = currentUnit;
    _units[_selectedUnitIndex] = unit.copyWith(
      openTime: openTime,
      closeTime: closeTime,
      activeDays: activeDays,
      lastUpdated: DateTime.now(),
    );

    // Update list schedules
    _schedules.insert(
      0,
      ScheduleModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: 'Jadwal Operasional Tambahan',
        openTime: openTime,
        closeTime: closeTime,
        activeDays: activeDays,
        isActive: true,
      ),
    );

    showToast('Jadwal Disimpan', 'Sinkronisasi jam operasional $openTime - $closeTime berhasil.', type: 'success');
    notifyListeners();
  }

  void deleteSchedule(String id) {
    _schedules.removeWhere((item) => item.id == id);
    showToast('Jadwal Dihapus', 'Jadwal berhasil dihapus dari daftar.', type: 'info');
    notifyListeners();
  }

  /// Uji Mandiri Diagnostik Perangkat (Self-Diagnostic)
  Future<void> runSelfDiagnostic() async {
    _isDiagnosticRunning = true;
    _isDiagnosticSuccess = false;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 1800));

    _isDiagnosticRunning = false;
    _isDiagnosticSuccess = true;
    showToast('Uji Diagnostik Selesai', 'Mikrokontroler ESP32, MQ-6, RTC, dan Servo 100% Siap & Normal.', type: 'success');
    notifyListeners();

    // Auto reset diagnostic badge after 4 seconds
    Timer(const Duration(seconds: 4), () {
      _isDiagnosticSuccess = false;
      notifyListeners();
    });
  }

  /// Ekspor Riwayat Kejadian ke Format CSV
  String generateCsvReport() {
    final buffer = StringBuffer();
    buffer.writeln('ID Kejadian,Waktu,Unit,Kategori,Judul Insiden,Tindakan / Keterangan,Status Katup');
    for (final log in _incidentLogs) {
      buffer.writeln(
        '"${log.id}","${log.timeStr}","${log.unitName}","${log.categoryLabel}","${log.title}","${log.description}","${log.valveStatus}"',
      );
    }
    return buffer.toString();
  }
}
