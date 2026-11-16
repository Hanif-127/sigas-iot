import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:firebase_database/firebase_database.dart';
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
  // Daftar unit perangkat milik pengguna (Kosong saat akun baru, terisi jika mode tamu atau sudah pairing)
  List<KitchenUnit> _units = [];
  bool _isGuestMode = false;
  String? _activeUserId;
  StreamSubscription<DatabaseEvent>? _userDevicesSubscription;

  int _selectedUnitIndex = 0;
  bool get hasDevices => _units.isNotEmpty;
  bool get isGuestMode => _isGuestMode;

  KitchenUnit get currentUnit {
    if (_units.isEmpty) {
      return KitchenUnit(
        id: '-',
        name: 'Belum Ada Perangkat',
        category: 'Belum Terhubung',
        gasPpm: 0.0,
        temperature: 0.0,
        humidity: 0.0,
        valveStatus: ValveStatus.closed,
        safetyState: SystemSafetyState.normal,
        isConnected: false,
        lastUpdated: DateTime.now(),
      );
    }
    if (_selectedUnitIndex >= _units.length) {
      _selectedUnitIndex = 0;
    }
    return _units[_selectedUnitIndex];
  }

  List<KitchenUnit> get allUnits => List.unmodifiable(_units);
  int get selectedUnitIndex => _selectedUnitIndex;

  /// Hubungkan status login akun (Manusia Asli vs Mode Tamu)
  void attachUser(String? uid, {required bool isGuest}) {
    if (_activeUserId == uid && _isGuestMode == isGuest) {
      return;
    }
    _activeUserId = uid;
    _isGuestMode = isGuest;

    _userDevicesSubscription?.cancel();
    _telemetrySubscription?.cancel();

    if (_isGuestMode) {
      // Mode Tamu / Demo: Siapkan 3 unit simulasi
      _units = [
        KitchenUnit(
          id: 'U-01',
          name: 'Warung Rames (Demo)',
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
          pairingPin: '123456',
          iconKey: 'store',
        ),
        KitchenUnit(
          id: 'U-02',
          name: 'Warung Ayam Goreng (Demo)',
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
          pairingPin: '234567',
          iconKey: 'wok',
        ),
        KitchenUnit(
          id: 'U-03',
          name: 'Kios Mie & Bakso (Demo)',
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
          pairingPin: '345678',
          iconKey: 'stove',
        ),
      ];
      _selectedUnitIndex = 0;
      notifyListeners();
      _listenToCurrentUnitTelemetry();
    } else if (uid != null) {
      // Akun Manusia Asli: Mulai dari kosong dan dengarkan daftar perangkat yang dimiliki
      _units = [];
      _selectedUnitIndex = 0;
      notifyListeners();
      _listenToUserDevices(uid);
    } else {
      _units = [];
      _selectedUnitIndex = 0;
      notifyListeners();
    }
  }

  /// Sinkronisasi daftar perangkat yang dimiliki oleh akun pengguna dari Firebase
  void _listenToUserDevices(String uid) {
    if (_firebaseDb == null) return;
    _userDevicesSubscription?.cancel();
    _userDevicesSubscription = _firebaseDb!.ref('users/$uid/devices').onValue.listen((event) {
      final snap = event.snapshot;
      if (snap.exists && snap.value != null && snap.value is Map) {
        final devicesMap = snap.value as Map;
        final List<KitchenUnit> loadedUnits = [];
        devicesMap.forEach((key, val) {
          if (val is Map) {
            final id = val['id']?.toString() ?? key.toString();
            final name = val['name']?.toString() ?? 'Unit $id';
            final cat = val['category']?.toString() ?? 'Tabung LPG • Dapur Kios';
            final pin = val['pin']?.toString() ?? '123456';
            final iconKey = val['icon_key']?.toString() ?? 'stove';

            // Pertahankan data telemetri jika unit sudah ada
            final existingIndex = _units.indexWhere((u) => u.id == id);
            if (existingIndex >= 0) {
              loadedUnits.add(_units[existingIndex].copyWith(
                name: name,
                category: cat,
                pairingPin: pin,
                iconKey: iconKey,
              ));
            } else {
              final isDemoU07 = (id == 'U-07');
              loadedUnits.add(KitchenUnit(
                id: id,
                name: name,
                category: cat,
                gasPpm: isDemoU07 ? 82.0 : 0.0,
                temperature: isDemoU07 ? 28.5 : 0.0,
                humidity: isDemoU07 ? 62.0 : 0.0,
                valveStatus: ValveStatus.open,
                safetyState: SystemSafetyState.normal,
                isConnected: isDemoU07 ? true : false,
                lastUpdated: DateTime.now(),
                pairingPin: pin,
                iconKey: iconKey,
              ));
            }
          }
        });

        _units = loadedUnits;
        if (_selectedUnitIndex >= _units.length) {
          _selectedUnitIndex = _units.isNotEmpty ? 0 : 0;
        }
        notifyListeners();
        if (_units.isNotEmpty) {
          _listenToCurrentUnitTelemetry();
        }
      } else {
        // Akun belum menghubungkan perangkat apapun
        _units = [];
        _selectedUnitIndex = 0;
        notifyListeners();
      }
    });
  }

  /// Hubungkan unit baru menggunakan ID dan PIN Keamanan 6 Digit serta Nama & Ikon Kustom
  Future<String?> pairDeviceWithPin(
    String unitId,
    String pin, {
    String? customName,
    String? iconKey,
  }) async {
    final cleanId = unitId.trim().toUpperCase();
    final cleanPin = pin.trim();
    final chosenIcon = (iconKey != null && iconKey.isNotEmpty) ? iconKey : 'stove';

    // Validasi format PIN
    if (cleanPin.length != 6) {
      return 'PIN keamanan harus 6 digit angka.';
    }

    // 0. KHUSUS UNIT DEMO U-07 (PIN: 127127)
    // Berfungsi langsung di akun apa pun tanpa memerlukan perangkat keras ESP32 fisik
    if (cleanId == 'U-07') {
      if (cleanPin != '127127') {
        return 'PIN Keamanan salah! PIN resmi untuk Unit Demo U-07 adalah: 127127';
      }

      final existingIndex = _units.indexWhere((u) => u.id == 'U-07');
      final finalName = (customName != null && customName.trim().isNotEmpty)
          ? customName.trim()
          : 'Kompor Demo (U-07)';

      final demoUnit = KitchenUnit(
        id: 'U-07',
        name: finalName,
        category: 'Unit Demo • Dapur Simulasi',
        gasPpm: 82.0,
        temperature: 28.5,
        humidity: 62.0,
        valveStatus: ValveStatus.open,
        safetyState: SystemSafetyState.normal,
        pairingPin: '127127',
        lastUpdated: DateTime.now(),
        isConnected: true,
        openTime: '06:00',
        closeTime: '22:00',
        iconKey: chosenIcon,
        isBuzzerMuted: false,
      );

      if (existingIndex >= 0) {
        _units[existingIndex] = demoUnit;
        _selectedUnitIndex = existingIndex;
      } else {
        _units.add(demoUnit);
        _selectedUnitIndex = _units.length - 1;
      }

      // Simpan ke Firebase Realtime Database jika sedang login akun pengguna
      if (_firebaseDb != null && _activeUserId != null) {
        try {
          await _firebaseDb!.ref('users/$_activeUserId/devices/U-07').set({
            'id': 'U-07',
            'name': finalName,
            'category': 'Unit Demo • Dapur Simulasi',
            'pin': '127127',
            'icon_key': chosenIcon,
            'paired_at': DateTime.now().toIso8601String(),
          });
        } catch (_) {}
      }

      showToast(
        'Perangkat Demo Terhubung! 🎉',
        'Unit Demo U-07 berhasil dipasangkan. Anda dapat menguji kendali katup dan sensor langsung di aplikasi.',
        type: 'success',
      );
      notifyListeners();
      return null;
    }

    // 1. Cek Mode Tamu / Demo
    if (_isGuestMode) {
      final index = _units.indexWhere((u) => u.id.toUpperCase() == cleanId);
      if (index >= 0) {
        final unit = _units[index];
        if (unit.pairingPin == cleanPin) {
          _selectedUnitIndex = index;
          if (customName != null && customName.isNotEmpty) {
            _units[index] = unit.copyWith(name: customName, iconKey: chosenIcon);
          }
          showToast(
            'Perangkat Terhubung',
            'Unit ${_units[index].name} berhasil diverifikasi dengan PIN keamanan.',
            type: 'success',
          );
          notifyListeners();
          return null;
        } else {
          return 'PIN Keamanan salah! Periksa stiker di bawah unit fisik.';
        }
      }
      return 'Unit ID "$cleanId" tidak terdaftar di daftar demo.';
    }

    // 2. Akun Manusia Asli: Wajib Verifikasi Alat Fisik Nyata, PIN Cloud, & Koneksi Online Riil
    if (_firebaseDb == null) {
      return 'Koneksi ke database gagal. Pastikan ponsel Anda terhubung ke internet.';
    }

    try {
      final devRef = _firebaseDb!.ref('devices/$cleanId');
      final devSnap = await devRef.get();

      if (!devSnap.exists || devSnap.value == null) {
        return 'Alat "$cleanId" tidak ditemukan di server. Pastikan alat menyala dan sudah terhubung ke Wi-Fi (bip 3x).';
      }

      // Validasi PIN Keamanan resmi unit dari Cloud (fallback default '123456')
      String expectedPin = devSnap.child('auth/pin').value?.toString().trim() ?? '';
      if (expectedPin.isEmpty) {
        expectedPin = '123456';
      }

      if (cleanPin != expectedPin) {
        return 'PIN Keamanan salah! Periksa stiker di bawah unit fisik.';
      }

      // Validasi status online perangkat fisik (alat harus bener-bener ON & terhubung internet)
      final telemetrySnap = devSnap.child('telemetry');
      final bool isOnline = telemetrySnap.child('is_online').value == true;
      final dynamic connectedAt = telemetrySnap.child('connected_at').value;
      final dynamic lastSeen = telemetrySnap.child('last_seen').value;

      if (!isOnline && connectedAt == null && lastSeen == null) {
        return 'Alat "$cleanId" sedang mati atau belum terhubung ke internet. Pastikan alat menyala dan berbunyi bip 3x.';
      }

      // Tentukan Nama Perangkat yang ramah konsumen
      final unitNumber = _units.length + 1;
      final finalName = (customName != null && customName.trim().isNotEmpty)
          ? customName.trim()
          : 'Kompor #$unitNumber ($cleanId)';

      // Ambil nilai sensor fisik nyata (jika belum ada sensor/dht, default 0.0 bukan angka palsu)
      final double gasPpm = (telemetrySnap.child('gas_ppm').value as num?)?.toDouble() ?? 0.0;
      final double temp = (telemetrySnap.child('temperature').value as num?)?.toDouble() ?? 0.0;
      final double hum = (telemetrySnap.child('humidity').value as num?)?.toDouble() ?? 0.0;
      final String valveStr = telemetrySnap.child('valve_state').value?.toString() ?? 'OPEN';
      final ValveStatus vStatus = (valveStr.toUpperCase() == 'CLOSED') ? ValveStatus.closed : ValveStatus.open;

      // 3. Simpan perangkat yang dipairing ke akun pengguna di Firebase
      if (_activeUserId != null) {
        await _firebaseDb!.ref('users/$_activeUserId/devices/$cleanId').set({
          'id': cleanId,
          'name': finalName,
          'category': 'Tabung LPG • Dapur Utama',
          'pin': cleanPin,
          'icon_key': chosenIcon,
          'paired_at': ServerValue.timestamp,
        });

        // Sinkronisasi jam HP ke modul hardware RTC DS3231 di ESP32
        final currentEpoch = DateTime.now().millisecondsSinceEpoch ~/ 1000;
        _firebaseDb!.ref('devices/$cleanId/settings/schedule/sync_rtc_epoch').set(currentEpoch);
      }

      // Masukkan unit yang terhubung ke state aplikasi
      final newUnit = KitchenUnit(
        id: cleanId,
        name: finalName,
        category: 'Tabung LPG • Dapur Utama',
        gasPpm: gasPpm,
        temperature: temp,
        humidity: hum,
        valveStatus: vStatus,
        safetyState: SystemSafetyState.normal,
        isConnected: true,
        lastUpdated: DateTime.now(),
        pairingPin: cleanPin,
        iconKey: chosenIcon,
      );

      final existingIndex = _units.indexWhere((u) => u.id == cleanId);
      if (existingIndex >= 0) {
        _units[existingIndex] = newUnit;
        _selectedUnitIndex = existingIndex;
      } else {
        _units.add(newUnit);
        _selectedUnitIndex = _units.length - 1;
      }

      showToast(
        'Perangkat Terhubung',
        'Unit $finalName berhasil diverifikasi online dan dipasangkan ke akun Anda.',
        type: 'success',
      );
      notifyListeners();
      _listenToCurrentUnitTelemetry();
      return null;
    } catch (e) {
      debugPrint('Error pairing device: $e');
      return 'Gagal memverifikasi alat: $e';
    }
  }

  /// Update info perangkat (nama, kategori, ikon)
  Future<void> updateUnitInfo(
    int index, {
    required String name,
    String? category,
    String? iconKey,
  }) async {
    if (index < 0 || index >= _units.length) return;
    final unit = _units[index];
    final updatedUnit = unit.copyWith(
      name: name.trim().isNotEmpty ? name.trim() : unit.name,
      category: category ?? unit.category,
      iconKey: iconKey ?? unit.iconKey,
    );
    _units[index] = updatedUnit;

    if (_firebaseDb != null && _activeUserId != null) {
      try {
        await _firebaseDb!.ref('users/$_activeUserId/devices/${unit.id}').update({
          'name': updatedUnit.name,
          'category': updatedUnit.category,
          'icon_key': updatedUnit.iconKey,
        });
      } catch (e) {
        debugPrint('Error updating unit info in Firebase: $e');
      }
    }

    showToast(
      'Perangkat Diperbarui',
      'Nama perangkat berhasil diubah menjadi "${updatedUnit.name}".',
      type: 'success',
    );
    notifyListeners();
  }

  /// Hapus / Putuskan perangkat dari akun
  Future<void> unpairUnit(int index) async {
    if (index < 0 || index >= _units.length) return;
    final unit = _units[index];
    final unitName = unit.name;

    if (_firebaseDb != null && _activeUserId != null) {
      try {
        await _firebaseDb!.ref('users/$_activeUserId/devices/${unit.id}').remove();
      } catch (e) {
        debugPrint('Error removing device in Firebase: $e');
      }
    }

    _units.removeAt(index);
    if (_selectedUnitIndex >= _units.length) {
      _selectedUnitIndex = max(0, _units.length - 1);
    }

    showToast(
      'Perangkat Dihapus',
      'Unit "$unitName" telah diputuskan dari akun Anda.',
      type: 'info',
    );
    notifyListeners();
  }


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
      description: 'U-01 Terdeteksi 1.479 PPM di atas ambang batas. Solenoid valve otomatis diputus (<0.2s) & sirine aktif.',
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
  Timer? _cookingTimerTicker;
  bool _naturalDriftEnabled = true;
  bool get naturalDriftEnabled => _naturalDriftEnabled;

  // Firebase Realtime Database
  FirebaseDatabase? _firebaseDb;
  StreamSubscription<DatabaseEvent>? _telemetrySubscription;
  bool _isFirebaseLive = false;
  bool get isFirebaseLive => _isFirebaseLive;

  // Active Toast
  ToastMessage? _activeToast;
  ToastMessage? get activeToast => _activeToast;

  // Diagnostic State
  bool _isDiagnosticRunning = false;
  bool _isDiagnosticSuccess = false;
  bool get isDiagnosticRunning => _isDiagnosticRunning;
  bool get isDiagnosticSuccess => _isDiagnosticSuccess;

  SigasService() {
    _initFirebase();
    _startTelemetryTicker();
    _startCookingTimerTicker();
  }

  @override
  void dispose() {
    _telemetrySubscription?.cancel();
    _tickerTimer?.cancel();
    _cookingTimerTicker?.cancel();
    super.dispose();
  }

  void _initFirebase() {
    try {
      if (AppConfig.firebaseRtdbBaseUrl.isNotEmpty) {
        _firebaseDb = FirebaseDatabase.instanceFor(
          app: FirebaseDatabase.instance.app,
          databaseURL: AppConfig.firebaseRtdbBaseUrl,
        );
        _listenToCurrentUnitTelemetry();
      }
    } catch (e) {
      debugPrint('Firebase RTDB initialization error: $e');
    }
  }

  void _listenToCurrentUnitTelemetry() {
    _telemetrySubscription?.cancel();
    if (_firebaseDb == null) return;

    final unitId = currentUnit.id;
    if (unitId == 'U-07') {
      _isFirebaseLive = false;
      notifyListeners();
      return;
    }

    final ref = _firebaseDb!.ref('devices/$unitId/telemetry');

    _telemetrySubscription = ref.onValue.listen((event) {
      if (!event.snapshot.exists || event.snapshot.value == null) return;
      try {
        final rawMap = event.snapshot.value;
        if (rawMap is! Map) return;

        final data = Map<String, dynamic>.from(rawMap);
        final double gasPpm = (data['gas_ppm'] as num?)?.toDouble() ?? 0.0;
        final double temp = (data['temperature'] as num?)?.toDouble() ?? 0.0;
        final double hum = (data['humidity'] as num?)?.toDouble() ?? 0.0;
        final String valveStr = (data['valve_state'] as String?) ??
            (data['valve_physical_state'] as String?) ??
            'OPEN';
        final String safetyStr = ((data['safety_state'] as String?) ??
                (data['safety_level'] as String?) ??
                'NORMAL')
            .toUpperCase();
        final bool isOnline = (data['is_online'] as bool?) ?? false;
        final bool buzzer = (data['buzzer_active'] as bool?) ?? false;
        final bool buzzerMuted = (data['is_buzzer_muted'] as bool?) ?? currentUnit.isBuzzerMuted;

        final bool tActive = (data['timer_active'] as bool?) ?? false;
        final bool tPaused = (data['timer_paused'] as bool?) ?? false;
        final int tRemaining = (data['timer_remaining_sec'] as num?)?.toInt() ?? 0;
        final int tTarget = (data['timer_target_sec'] as num?)?.toInt() ?? 0;
        final bool tExpired = (data['timer_expired'] as bool?) ?? (safetyStr == 'TIMER_LOCK');
        final bool manualClosed = safetyStr == 'MANUAL_OVERRIDE';

        final ValveStatus vStatus =
            (valveStr.toUpperCase() == 'CLOSED') ? ValveStatus.closed : ValveStatus.open;

        SystemSafetyState sState = SystemSafetyState.normal;
        if (safetyStr == 'WARNING') {
          sState = SystemSafetyState.warning;
        } else if (safetyStr == 'DANGER' || safetyStr == 'EMERGENCY') {
          sState = SystemSafetyState.emergency;
        } else if (safetyStr == 'SCHEDULED' || safetyStr == 'SCHEDULE_LOCKED') {
          sState = SystemSafetyState.scheduled;
        }

        final bool wasExpired = currentUnit.timerExpired;

        _isFirebaseLive = isOnline;
        _units[_selectedUnitIndex] = currentUnit.copyWith(
          gasPpm: gasPpm,
          temperature: temp,
          humidity: hum,
          valveStatus: vStatus,
          safetyState: sState,
          isBuzzerActive: buzzer,
          isBuzzerMuted: buzzerMuted,
          timerActive: tActive,
          timerPaused: tPaused,
          timerRemainingSec: tRemaining,
          timerTargetSec: tTarget,
          timerExpired: tExpired,
          manualOverrideClosed: manualClosed,
          isConnected: isOnline,
          lastUpdated: DateTime.now(),
          lastLatency: isOnline ? '0.18s (Firebase Live)' : 'Offline',
        );

        if (tExpired && !wasExpired) {
          showToast(
            'Timer Masak Selesai (00:00)',
            'Waktu masak habis! Solenoid valve telah menutup aliran gas kompor secara otomatis.',
            type: 'warning',
          );
          _addLog(
            IncidentType.schedule,
            'Timer Masak Selesai — Auto Cut-Off',
            'Hitung mundur timer masak mencapai 00:00. Katup solenoid otomatis diputus & alarm penanda berbunyi.',
            'TERKUNCI TUTUP',
          );
        }

        // Update riwayat chart gas
        _gasHistory.add(gasPpm);
        if (_gasHistory.length > 20) {
          _gasHistory.removeAt(0);
        }

        notifyListeners();
      } catch (e) {
        debugPrint('Error parsing telemetry from Firebase: $e');
      }
    }, onError: (err) {
      debugPrint('Telemetry stream error: $err');
      _isFirebaseLive = false;
    });
  }

  /// Ticker 1 detik untuk interpolasi mulus hitung mundur Timer Masak (Real & Demo Mode)
  void _startCookingTimerTicker() {
    _cookingTimerTicker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_units.isEmpty) return;
      final unit = currentUnit;
      if (!unit.timerActive || unit.timerPaused) return;

      if (unit.timerRemainingSec > 1) {
        _units[_selectedUnitIndex] = unit.copyWith(
          timerRemainingSec: unit.timerRemainingSec - 1,
        );
        notifyListeners();
      } else {
        // Waktu habis (00:00) -> Tutup katup otomatis (Langsung di Demo Mode, atau sambil menunggu paket ESP32)
        _units[_selectedUnitIndex] = unit.copyWith(
          timerRemainingSec: 0,
          timerActive: false,
          timerPaused: false,
          timerExpired: true,
          valveStatus: ValveStatus.closed,
          lastLatency: '0.19s (Timer Cut-Off)',
          lastUpdated: DateTime.now(),
        );
        showToast(
          'Timer Masak Selesai (00:00)!',
          'Katup solenoid otomatis ditutup untuk mematikan kompor dengan aman.',
          type: 'warning',
        );
        _addLog(
          IncidentType.schedule,
          'Timer Masak Selesai — Auto Cut-Off',
          'Waktu masak telah habis (00:00). Katup gas regulator otomatis ditutup oleh sistem.',
          'TERKUNCI TUTUP',
        );
        notifyListeners();
      }
    });
  }

  void selectUnit(int index) {
    if (index >= 0 && index < _units.length) {
      _selectedUnitIndex = index;
      _listenToCurrentUnitTelemetry();
      notifyListeners();
    }
  }

  void setNaturalDrift(bool value) {
    _naturalDriftEnabled = value;
    notifyListeners();
  }

  int _driftStepCount = 0;
  static const List<double> _tempOffsets = [0.0, -0.1, 0.0, 0.1, 0.0, -0.1, 0.0, 0.1];
  static const List<double> _humOffsets = [0.0, -0.2, 0.1, -0.1, 0.2, 0.0, -0.2, 0.1];

  /// Timer detak per 4 detik: simulasi fluktuasi sensor halus & natural (tanpa lonjakan cepat)
  void _startTelemetryTicker() {
    _tickerTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (_units.isEmpty) return;
      final unit = currentUnit;
      final isDemoUnit = _isGuestMode || unit.id == 'U-07';
      if (!isDemoUnit || _isFirebaseLive) return;

      if (_naturalDriftEnabled && unit.safetyState == SystemSafetyState.normal) {
        _driftStepCount++;
        final rand = Random();
        // Fluktuasi gas PPM sangat halus (+-0.2 sampai 0.4 PPM)
        final gasNoise = (rand.nextDouble() - 0.5) * 0.5;
        final newGas = (unit.gasPpm + gasNoise).clamp(79.0, 84.5);

        // Suhu & kelembaban berganti halus dan natural per 4 detik
        // (misal 28.5 -> 28.4 -> 28.5 -> 28.6)
        final baseTemp = 28.5;
        final tempOffset = _tempOffsets[_driftStepCount % _tempOffsets.length];
        final newTemp = baseTemp + tempOffset;

        final baseHum = 62.0;
        final humOffset = _humOffsets[_driftStepCount % _humOffsets.length];
        final newHum = baseHum + humOffset;

        _units[_selectedUnitIndex] = unit.copyWith(
          gasPpm: double.parse(newGas.toStringAsFixed(1)),
          temperature: double.parse(newTemp.toStringAsFixed(1)),
          humidity: double.parse(newHum.toStringAsFixed(1)),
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

    // Safety Interlock: Katup dilarang keras dibuka HANYA jika sensor mendeteksi bahaya gas/suhu nyata!
    if (!unit.isValveOpen && (unit.isGasEmergency || unit.isTempEmergency)) {
      showToast(
        'Aksi Ditolak: Interlock Keamanan!',
        'Katup gas tidak dapat dibuka karena sensor mendeteksi kebocoran gas atau api.',
        type: 'danger',
      );
      return false;
    }

    final newStatus = unit.isValveOpen ? ValveStatus.closed : ValveStatus.open;
    final latency = '${(0.25 + Random().nextDouble() * 0.12).toStringAsFixed(2)}s';

    _units[_selectedUnitIndex] = unit.copyWith(
      valveStatus: newStatus,
      safetyState: (newStatus == ValveStatus.open && unit.safetyState == SystemSafetyState.scheduled)
          ? SystemSafetyState.normal
          : unit.safetyState,
      timerExpired: newStatus == ValveStatus.open ? false : unit.timerExpired,
      timerActive: newStatus == ValveStatus.closed ? false : unit.timerActive,
      timerPaused: newStatus == ValveStatus.closed ? false : unit.timerPaused,
      manualOverrideClosed: newStatus == ValveStatus.closed,
      lastLatency: '$latency (Manual)',
      lastUpdated: DateTime.now(),
    );

    if (newStatus == ValveStatus.closed) {
      showToast('Katup Gas Ditutup', 'Aliran gas regulator berhasil dimatikan secara manual.', type: 'info');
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

    // Sinkronisasi Perintah Nyata ke Firebase Realtime Database
    if (_firebaseDb != null && unit.id != 'U-07') {
      final actionStr = (newStatus == ValveStatus.closed) ? 'CLOSE_MANUAL' : 'OPEN_MANUAL';
      _firebaseDb!.ref('devices/${unit.id}/commands').update({
        'valve_action': actionStr,
        'command_timestamp': ServerValue.timestamp,
      }).catchError((e) {
        debugPrint('Firebase command dispatch error: $e');
      });
    }

    notifyListeners();
    return true;
  }

  /// Bisukan Sirine Buzzer Darurat
  void muteBuzzer() {
    final unit = currentUnit;
    _units[_selectedUnitIndex] = unit.copyWith(isBuzzerMuted: true);

    if (_firebaseDb != null && unit.id != 'U-07') {
      _firebaseDb!.ref('devices/${unit.id}/commands').update({
        'buzzer_mute': true,
        'command_timestamp': ServerValue.timestamp,
      }).catchError((e) {
        debugPrint('Firebase mute buzzer error: $e');
      });
    }

    showToast('Buzzer Dibisukan', 'Alarm lokal dapur telah dibisukan. Segera periksa sumber gas.', type: 'warning');
    notifyListeners();
  }

  /// Reset Sistem Setelah Kondisi Darurat Tertangani
  void resetSystemAfterEmergency() {
    final unit = currentUnit;
    _units[_selectedUnitIndex] = unit.copyWith(
      gasPpm: 86.0,
      temperature: 28.0,
      safetyState: SystemSafetyState.normal,
      valveStatus: ValveStatus.open,
      isBuzzerActive: false,
      isBuzzerMuted: false,
      lastUpdated: DateTime.now(),
    );

    if (_firebaseDb != null && unit.id != 'U-07') {
      _firebaseDb!.ref('devices/${unit.id}/commands').update({
        'valve_action': 'OPEN_RESTORE',
        'system_reset': true,
        'buzzer_mute': false,
        'command_timestamp': ServerValue.timestamp,
      }).catchError((e) {
        debugPrint('Firebase reset command error: $e');
      });
    }

    showToast('Sistem Direset Normal', 'Kondisi dapur telah dinormalkan dan katup dibuka kembali.', type: 'success');
    _addLog(
      IncidentType.normal,
      'Sistem Direset ke Normal',
      'Operator mereset sistem setelah verifikasi ventilasi dapur aman.',
      'TERBUKA',
    );
    notifyListeners();
  }

  /// Skenario Uji Mandiri Keamanan Dapur (Mode Simulasi Pengguna)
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
          'Darurat Kebocoran Gas',
          'Gas pekat 680 PPM! Solenoid valve otomatis diputus (<0.2s) & alarm sirine aktif.',
          type: 'danger',
        );
        _addLog(
          IncidentType.danger,
          'DARURAT — Kebocoran Gas Kritis',
          'Gas pekat 680 PPM terdeteksi! Solenoid valve otomatis menutup aliran gas & buzzer aktif.',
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
          'Darurat Overheat / Api',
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
        showToast('Mode Toko Tutup', 'Katup gas otomatis dikunci di luar jam operasional dapur UMKM.', type: 'warning');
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

  /// ------------------------------------------------------------------------
  /// SMART TIMER MASAK (SINKRON DUA ARAH DENGAN ROTARY ENCODER KY-040 ESP32)
  /// ------------------------------------------------------------------------

  /// Mulai Timer Masak Hitung Mundur (detik) & Buka Katup Solenoid
  void startCookingTimer(int durationSeconds) {
    final unit = currentUnit;
    if (unit.isGasEmergency || unit.isTempEmergency) {
      showToast(
        'Timer Ditolak: Kondisi Bahaya!',
        'Tidak dapat memulai timer masak saat sensor mendeteksi kebocoran gas atau suhu kritis.',
        type: 'danger',
      );
      return;
    }

    final clampedSec = durationSeconds.clamp(15, 10800);
    _units[_selectedUnitIndex] = unit.copyWith(
      timerActive: true,
      timerPaused: false,
      timerRemainingSec: clampedSec,
      timerTargetSec: clampedSec,
      timerExpired: false,
      manualOverrideClosed: false,
      valveStatus: ValveStatus.open,
      safetyState: unit.safetyState == SystemSafetyState.scheduled
          ? SystemSafetyState.normal
          : unit.safetyState,
      lastLatency: '0.21s (Timer Start)',
      lastUpdated: DateTime.now(),
    );

    if (_firebaseDb != null && unit.id != 'U-07') {
      _firebaseDb!.ref('devices/${unit.id}/commands').update({
        'timer_action': 'START',
        'timer_duration_sec': clampedSec,
        'command_timestamp': ServerValue.timestamp,
      }).catchError((e) {
        debugPrint('Firebase start timer error: $e');
      });
    }

    final m = clampedSec ~/ 60;
    final s = clampedSec % 60;
    final label = m > 0 ? (s > 0 ? '$m mnt $s dtk' : '$m menit') : '$s detik';
    showToast(
      'Timer Masak Dimulai ($label)',
      'Katup solenoid dibuka. Kompor akan dimatikan otomatis saat waktu mencapai 00:00.',
      type: 'success',
    );
    _addLog(
      IncidentType.schedule,
      'Timer Masak Dimulai ($label)',
      'Hitung mundur aktif selama $label (sinkron layar OLED & knop Rotary KY-040).',
      'TERBUKA',
    );
    notifyListeners();
  }

  /// Jeda (Pause) atau Lanjutkan (Resume) Timer Masak yang Sedang Berjalan
  void pauseOrResumeCookingTimer() {
    final unit = currentUnit;
    if (!unit.timerActive && unit.timerRemainingSec <= 0) return;

    final willPause = !unit.timerPaused;
    _units[_selectedUnitIndex] = unit.copyWith(
      timerActive: true,
      timerPaused: willPause,
      lastUpdated: DateTime.now(),
    );

    if (_firebaseDb != null && unit.id != 'U-07') {
      _firebaseDb!.ref('devices/${unit.id}/commands').update({
        'timer_action': willPause ? 'PAUSE' : 'RESUME',
        'timer_duration_sec': unit.timerRemainingSec,
        'command_timestamp': ServerValue.timestamp,
      }).catchError((e) {
        debugPrint('Firebase pause/resume timer error: $e');
      });
    }

    showToast(
      willPause ? 'Timer Masak Dijeda' : 'Timer Masak Dilanjutkan',
      willPause
          ? 'Hitung mundur dijeda sementara pada ${unit.formattedTimer}.'
          : 'Hitung mundur dilanjutkan dari ${unit.formattedTimer}.',
      type: 'info',
    );
    notifyListeners();
  }

  /// Batalkan & Reset Timer Masak ke 00:00
  void cancelCookingTimer() {
    final unit = currentUnit;
    _units[_selectedUnitIndex] = unit.copyWith(
      timerActive: false,
      timerPaused: false,
      timerRemainingSec: 0,
      timerTargetSec: 0,
      timerExpired: false,
      lastUpdated: DateTime.now(),
    );

    if (_firebaseDb != null && unit.id != 'U-07') {
      _firebaseDb!.ref('devices/${unit.id}/commands').update({
        'timer_action': 'CANCEL',
        'timer_duration_sec': 0,
        'command_timestamp': ServerValue.timestamp,
      }).catchError((e) {
        debugPrint('Firebase cancel timer error: $e');
      });
    }

    showToast('Timer Dibatalkan', 'Timer masak telah direset kembali ke 00:00.', type: 'info');
    notifyListeners();
  }

  /// Tambah / Kurangi Durasi Timer Secara Langsung (+/- detik)
  void adjustCookingTimerSeconds(int deltaSeconds) {
    final unit = currentUnit;
    final newSec = (unit.timerRemainingSec + deltaSeconds).clamp(0, 10800);
    final newTarget = (!unit.timerActive || newSec > unit.timerTargetSec)
        ? newSec
        : unit.timerTargetSec;

    _units[_selectedUnitIndex] = unit.copyWith(
      timerRemainingSec: newSec,
      timerTargetSec: newTarget,
      timerActive: newSec == 0 ? false : unit.timerActive,
      timerPaused: newSec == 0 ? false : unit.timerPaused,
      timerExpired: false,
      lastUpdated: DateTime.now(),
    );

    if (_firebaseDb != null && unit.id != 'U-07') {
      _firebaseDb!.ref('devices/${unit.id}/commands').update({
        'timer_action': 'SET_DURATION',
        'timer_duration_sec': newSec,
        'command_timestamp': ServerValue.timestamp,
      }).catchError((e) {
        debugPrint('Firebase adjust timer error: $e');
      });
    }

    notifyListeners();
  }

  /// Hitung bitmask hari aktif (Bit 0=Minggu, Bit 1=Senin .. Bit 6=Sabtu)
  int _computeActiveDaysMask(List<String> days) {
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
        // Kompatibilitas mundur jika kode 'S' lama digunakan
        mask |= (1 << 1) | (1 << 2) | (1 << 6);
      }
    }
    return mask == 0 ? 0x7F : mask;
  }

  /// Evaluasi apakah jam saat ini berada dalam jadwal buka toko (untuk simulasi/demo langsung)
  bool _isCurrentTimeWithinSchedule(String openTime, String closeTime) {
    try {
      final now = DateTime.now();
      final openParts = openTime.split(':');
      final closeParts = closeTime.split(':');
      final curMin = now.hour * 60 + now.minute;
      final openMin = int.parse(openParts[0]) * 60 + int.parse(openParts[1]);
      final closeMin = int.parse(closeParts[0]) * 60 + int.parse(closeParts[1]);
      if (closeMin > openMin) {
        return curMin >= openMin && curMin < closeMin;
      } else {
        return curMin >= openMin || curMin < closeMin;
      }
    } catch (_) {
      return true;
    }
  }

  /// Simpan Pengaturan Jam Operasional Baru
  void saveOperatingHours(String openTime, String closeTime, List<String> activeDays, {bool enabled = true}) {
    final unit = currentUnit;
    final isOpenNow = !enabled || _isCurrentTimeWithinSchedule(openTime, closeTime);

    SystemSafetyState nextSafety = unit.safetyState;
    ValveStatus nextValve = unit.valveStatus;
    if (!unit.isGasEmergency && !unit.isTempEmergency && !unit.timerActive) {
      if (enabled && !isOpenNow) {
        nextSafety = SystemSafetyState.scheduled;
        nextValve = ValveStatus.closed;
      } else if (unit.safetyState == SystemSafetyState.scheduled && isOpenNow) {
        nextSafety = SystemSafetyState.normal;
        nextValve = ValveStatus.open;
      }
    }

    _units[_selectedUnitIndex] = unit.copyWith(
      openTime: openTime,
      closeTime: closeTime,
      activeDays: activeDays,
      scheduleEnabled: enabled,
      safetyState: nextSafety,
      valveStatus: nextValve,
      lastUpdated: DateTime.now(),
    );

    // Perbarui jadwal utama unit (tanpa menumpuk duplikat tanpa batas)
    final existingIdx = _schedules.indexWhere((s) => s.id == 'unit-${unit.id}' || s.id == '1');
    final updatedSchedule = ScheduleModel(
      id: 'unit-${unit.id}',
      name: 'Jadwal Operasional ${unit.name}',
      openTime: openTime,
      closeTime: closeTime,
      activeDays: activeDays,
      isActive: enabled,
    );
    if (existingIdx >= 0) {
      _schedules[existingIdx] = updatedSchedule;
    } else {
      _schedules.insert(0, updatedSchedule);
    }

    // Kirim sinkronisasi jadwal & jam HP ke Firebase Realtime Database (disimpan ke Flash NVS & RTC ESP32)
    if (_firebaseDb != null && unit.id != 'U-07') {
      final nowSec = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      final daysMask = _computeActiveDaysMask(activeDays);
      _firebaseDb!.ref('devices/${unit.id}/settings/schedule').set({
        'enabled': enabled,
        'open_time': openTime,
        'close_time': closeTime,
        'active_days': activeDays,
        'active_days_mask': daysMask,
        'sync_rtc_epoch': nowSec,
        'updated_at': ServerValue.timestamp,
      }).catchError((e) {
        debugPrint('Firebase schedule sync error: $e');
      });
    }

    showToast(
      enabled ? 'Jadwal Operasional Aktif' : 'Jadwal Dinonaktifkan',
      enabled
          ? 'Sinkronisasi jam operasional $openTime - $closeTime berhasil disimpan ke RTC.'
          : 'Penguncian otomatis jam operasional telah dinonaktifkan.',
      type: 'success',
    );
    notifyListeners();
  }

  /// Aktifkan / Nonaktifkan Penguncian Jadwal Operasional
  void toggleScheduleEnabled(bool enabled) {
    final unit = currentUnit;
    saveOperatingHours(unit.openTime, unit.closeTime, unit.activeDays, enabled: enabled);
  }

  void deleteSchedule(String id) {
    _schedules.removeWhere((item) => item.id == id);
    final unit = currentUnit;
    if (_schedules.isEmpty) {
      _units[_selectedUnitIndex] = unit.copyWith(
        scheduleEnabled: false,
        safetyState: unit.safetyState == SystemSafetyState.scheduled
            ? SystemSafetyState.normal
            : unit.safetyState,
      );
      if (_firebaseDb != null && unit.id != 'U-07') {
        _firebaseDb!.ref('devices/${unit.id}/settings/schedule').update({
          'enabled': false,
          'updated_at': ServerValue.timestamp,
        }).catchError((e) {
          debugPrint('Firebase disable schedule error: $e');
        });
      }
    }
    showToast('Jadwal Dihapus', 'Jadwal berhasil dihapus dan disinkronkan.', type: 'info');
    notifyListeners();
  }

  /// Uji Sambungan & Respon Sistem Proteksi
  Future<void> runSelfDiagnostic() async {
    if (!hasDevices) {
      showToast('Belum Ada Perangkat', 'Silakan hubungkan unit alat SIGAS terlebih dahulu.', type: 'warning');
      return;
    }

    _isDiagnosticRunning = true;
    _isDiagnosticSuccess = false;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 1400));

    final unit = currentUnit;
    _isDiagnosticRunning = false;

    // Evaluasi apakah perangkat benar-benar tersambung dan mengirim data
    final bool isReceivingData = unit.isConnected && (unit.gasPpm > 0 || unit.temperature > 0);

    if (isReceivingData) {
      _isDiagnosticSuccess = true;
      showToast(
        'Sistem Proteksi Aktif',
        'Unit ${unit.name} (${unit.id}) terhubung ke Cloud. Sensor gas & katup siap siaga.',
        type: 'success',
      );
    } else {
      _isDiagnosticSuccess = false;
      showToast(
        'Menunggu Data Sensor',
        'Unit ${unit.id} terdaftar, namun belum menerima sinyal sensor. Pastikan alat menyala dan terhubung Wi-Fi.',
        type: 'warning',
      );
    }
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
