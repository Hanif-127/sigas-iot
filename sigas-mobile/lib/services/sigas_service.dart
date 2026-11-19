import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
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
    if (_activeUserId == uid && _isGuestMode == isGuest && (_units.isNotEmpty || (!isGuest && uid != null))) {
      return;
    }
    _activeUserId = uid;
    _isGuestMode = isGuest;

    _userDevicesSubscription?.cancel();
    _telemetrySubscription?.cancel();
    _scheduleSubscription?.cancel();
    _logsSubscription?.cancel();
    _unitGasHistories.clear();
    _unitLastHeartbeatAt.clear();
    _unitLastPacketSignature.clear();
    _activeScheduleLogId.clear();

    if (_isGuestMode) {
      // Mode Tamu: Siapkan 3 unit, jadwal, & riwayat awal
      _units = [
        KitchenUnit(
          id: 'U-01',
          name: 'Warung Rames',
          category: 'Tabung LPG 3 kg • Dapur Masak Utama',
          gasPpm: 86.0,
          temperature: 28.0,
          humidity: 62.0,
          sensorR0: 17.4,
          mq6Mv: 310.0,
          valveStatus: ValveStatus.open,
          safetyState: SystemSafetyState.normal,
          isConnected: true,
          openTime: '06:00',
          closeTime: '21:00',
          activeDays: const ['Sen', 'Sel', 'Rab', 'Kam', 'Jum'],
          lastUpdated: DateTime.now(),
          lastLatency: '0.32s',
          pairingPin: '123456',
          iconKey: 'store',
        ),
        KitchenUnit(
          id: 'U-02',
          name: 'Warung Ayam Goreng',
          category: 'Tabung LPG 3 kg • Rak Bawah Gerobak',
          gasPpm: 110.0,
          temperature: 29.5,
          humidity: 58.0,
          sensorR0: 15.8,
          mq6Mv: 345.0,
          valveStatus: ValveStatus.open,
          safetyState: SystemSafetyState.normal,
          isConnected: true,
          openTime: '16:30',
          closeTime: '22:00',
          activeDays: const ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'],
          lastUpdated: DateTime.now(),
          lastLatency: '0.28s',
          pairingPin: '234567',
          iconKey: 'wok',
        ),
        KitchenUnit(
          id: 'U-03',
          name: 'Kios Mie & Bakso',
          category: 'Tabung LPG 3 kg • Kolong Meja Kompor',
          gasPpm: 92.0,
          temperature: 31.0,
          humidity: 65.0,
          sensorR0: 18.2,
          mq6Mv: 320.0,
          valveStatus: ValveStatus.open,
          safetyState: SystemSafetyState.normal,
          isConnected: true,
          openTime: '07:00',
          closeTime: '20:00',
          activeDays: const ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab'],
          lastUpdated: DateTime.now(),
          lastLatency: '0.35s',
          pairingPin: '345678',
          iconKey: 'stove',
        ),
      ];
      _schedules
        ..clear()
        ..addAll(const [
          ScheduleModel(
            id: '1',
            name: 'Hari Kerja (Senin - Jumat)',
            openTime: '06:00',
            closeTime: '21:00',
            activeDays: ['Sen', 'Sel', 'Rab', 'Kam', 'Jum'],
            isActive: true,
          ),
          ScheduleModel(
            id: '2',
            name: 'Akhir Pekan (Sabtu - Minggu)',
            openTime: '08:00',
            closeTime: '22:00',
            activeDays: ['Sab', 'Min'],
            isActive: true,
          ),
        ]);
      _incidentLogs
        ..clear()
        ..addAll(_buildDemoIncidentLogs());
      _selectedUnitIndex = 0;
      notifyListeners();
      _listenToCurrentUnitTelemetry();
    } else if (uid != null) {
      // Akun Manusia Asli: Mulai bersih tanpa data dummy, dengarkan perangkat & log nyata Firebase
      _units = [];
      _schedules.clear();
      _incidentLogs.clear();
      _selectedUnitIndex = 0;
      notifyListeners();
      _listenToUserDevices(uid);
    } else {
      _units = [];
      _schedules.clear();
      _incidentLogs.clear();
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
                mq6Valid: isDemoU07,
                dhtValid: isDemoU07,
                rtcValid: isDemoU07,
                valveStatus: ValveStatus.open,
                safetyState: SystemSafetyState.normal,
                isConnected: isDemoU07,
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

    // 0. KHUSUS UNIT U-07 (PIN: 127127)
    // Berfungsi langsung di akun apa pun tanpa memerlukan perangkat keras ESP32 fisik
    if (cleanId == 'U-07') {
      if (cleanPin != '127127') {
        return 'PIN Keamanan salah! PIN resmi untuk Unit U-07 adalah: 127127';
      }

      final existingIndex = _units.indexWhere((u) => u.id == 'U-07');
      final finalName = (customName != null && customName.trim().isNotEmpty)
          ? customName.trim()
          : 'Kompor U-07';

      final demoUnit = KitchenUnit(
        id: 'U-07',
        name: finalName,
        category: 'Tabung LPG • Dapur Utama',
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
            'category': 'Tabung LPG • Dapur Utama',
            'pin': '127127',
            'icon_key': chosenIcon,
            'paired_at': DateTime.now().toIso8601String(),
          });
        } catch (_) {}
      }

      showToast(
        'Perangkat Terhubung! 🎉',
        'Unit U-07 berhasil dipasangkan. Anda dapat memantau dan mengendalikan katup langsung di aplikasi.',
        type: 'success',
      );
      notifyListeners();
      return null;
    }

    // 1. Cek Mode Tamu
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
      return 'Unit ID "$cleanId" tidak terdaftar di sistem.';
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

      // Validasi status online perangkat fisik (periksa kesegaran server_ts agar tidak tertipu cache lama)
      final telemetrySnap = devSnap.child('telemetry');
      final bool isOnline = telemetrySnap.child('is_online').value == true;
      final int? serverTsMs = (telemetrySnap.child('server_ts').value as num?)?.toInt();

      if (!isOnline || serverTsMs == null) {
        return 'Alat "$cleanId" sedang mati atau belum mengirim heartbeat terbaru. Pastikan alat menyala dan tersambung Wi-Fi.';
      }
      if (!isTelemetryTimestampFresh(serverTsMs, maxAge: const Duration(seconds: 60))) {
        final agoMin = max(1, DateTime.now().difference(DateTime.fromMillisecondsSinceEpoch(serverTsMs)).inMinutes);
        return 'Alat "$cleanId" terakhir aktif sekitar $agoMin menit lalu (sedang offline). Nyalakan alat terlebih dahulu.';
      }

      // Tentukan Nama Perangkat yang ramah konsumen
      final unitNumber = _units.length + 1;
      final finalName = (customName != null && customName.trim().isNotEmpty)
          ? customName.trim()
          : 'Kompor #$unitNumber ($cleanId)';

      // Ambil nilai sensor & jadwal aktual dari cloud
      final double gasPpm = (telemetrySnap.child('gas_ppm').value as num?)?.toDouble() ?? 0.0;
      final double temp = (telemetrySnap.child('temperature').value as num?)?.toDouble() ?? 0.0;
      final double hum = (telemetrySnap.child('humidity').value as num?)?.toDouble() ?? 0.0;
      final double sensorR0 = (telemetrySnap.child('sensor_r0').value as num?)?.toDouble() ?? 0.0;
      final double mq6Mv = (telemetrySnap.child('mq6_mv').value as num?)?.toDouble() ?? 0.0;
      final bool mq6Valid = (telemetrySnap.child('mq6_valid').value as bool?) ?? true;
      final bool dhtValid = (telemetrySnap.child('dht_valid').value as bool?) ?? (temp > 0.0);
      final bool rtcValid = (telemetrySnap.child('rtc_valid').value as bool?) ?? true;
      final String valveStr = telemetrySnap.child('valve_state').value?.toString() ?? 'OPEN';
      final ValveStatus vStatus = (valveStr.toUpperCase() == 'CLOSED') ? ValveStatus.closed : ValveStatus.open;

      final schedSnap = devSnap.child('settings/schedule');
      final String openTime = schedSnap.child('open_time').value?.toString() ?? '06:00';
      final String closeTime = schedSnap.child('close_time').value?.toString() ?? '21:00';
      final bool schedEnabled = (schedSnap.child('enabled').value as bool?) ?? true;
      final int? daysMask = (schedSnap.child('active_days_mask').value as num?)?.toInt();
      final List<String> activeDays = daysMask != null
          ? KitchenUnit.daysFromBitmask(daysMask)
          : const ['Sen', 'Sel', 'Rab', 'Kam', 'Jum'];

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

      _unitLastHeartbeatAt[cleanId] = DateTime.now();

      // Masukkan unit yang terhubung ke state aplikasi
      final newUnit = KitchenUnit(
        id: cleanId,
        name: finalName,
        category: 'Tabung LPG • Dapur Utama',
        gasPpm: gasPpm,
        temperature: temp,
        humidity: hum,
        sensorR0: sensorR0,
        mq6Mv: mq6Mv,
        mq6Valid: mq6Valid,
        dhtValid: dhtValid,
        rtcValid: rtcValid,
        valveStatus: vStatus,
        safetyState: SystemSafetyState.normal,
        openTime: openTime,
        closeTime: closeTime,
        activeDays: activeDays,
        scheduleEnabled: schedEnabled,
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


  // Telemetri Riwayat Gas per Unit (Chart Stream)
  final Map<String, List<double>> _unitGasHistories = {};
  static const List<double> _demoSeedHistory = [85, 86, 85, 87, 86, 85, 88, 86, 85, 86];
  List<double> get gasHistory {
    final unit = currentUnit;
    final list = _unitGasHistories[unit.id];
    if (list != null) return List.unmodifiable(list);
    if (_isGuestMode || unit.id == 'U-07') {
      return List.unmodifiable(_demoSeedHistory);
    }
    return const [];
  }

  void _appendGasHistory(String unitId, double ppm) {
    final list = _unitGasHistories.putIfAbsent(
      unitId,
      () => (_isGuestMode || unitId == 'U-07') ? List<double>.from(_demoSeedHistory) : <double>[],
    );
    list.add(ppm);
    if (list.length > 20) {
      list.removeAt(0);
    }
  }

  // Jadwal Operasional Toko
  final List<ScheduleModel> _schedules = [];
  List<ScheduleModel> get schedules => List.unmodifiable(_schedules);

  // Riwayat Catatan Kejadian (Incident Logs)
  final List<IncidentLog> _incidentLogs = [];
  List<IncidentLog> get incidentLogs => List.unmodifiable(_incidentLogs);

  static List<IncidentLog> _buildDemoIncidentLogs() {
    return [
      IncidentLog(
        id: 'log-1',
        unitId: 'U-01',
        unitName: 'Warung Rames',
        type: IncidentType.normal,
        title: 'Kondisi Membaik',
        description: 'U-01 Gas turun ke rentang normal (86 PPM). Katup siap digunakan.',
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
        description: 'U-01 Terdeteksi 1.479 PPM di atas ambang batas. Aliran gas otomatis diputus (<0.2s) & sirine aktif.',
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
        id: 'log-sched-open-1',
        unitId: 'U-01',
        unitName: 'Warung Rames',
        type: IncidentType.schedule,
        title: 'Jadwal Bertindak — Toko Buka (Katup Dibuka)',
        description: 'Memasuki jam operasional (06:00–21:00). Sistem berhasil membuka kembali aliran gas secara otomatis.',
        timeStr: '06:00 - Hari ini',
        timestamp: DateTime.now().subtract(const Duration(hours: 5)),
        valveStatus: 'TERBUKA',
        scheduleRole: 'action_open',
        parentLogId: 'log-sched-setting-1',
      ),
      IncidentLog(
        id: 'log-sched-close-1',
        unitId: 'U-01',
        unitName: 'Warung Rames',
        type: IncidentType.schedule,
        title: 'Jadwal Bertindak — Toko Tutup (Katup Ditutup)',
        description: 'Di luar jam operasional (06:00–21:00). Sistem berhasil mengunci aliran gas secara otomatis.',
        timeStr: '21:00 - Kemarin',
        timestamp: DateTime.now().subtract(const Duration(hours: 16)),
        valveStatus: 'TERKUNCI TUTUP',
        scheduleRole: 'action_close',
        parentLogId: 'log-sched-setting-1',
      ),
      IncidentLog(
        id: 'log-sched-setting-1',
        unitId: 'U-01',
        unitName: 'Warung Rames',
        type: IncidentType.schedule,
        title: 'Pengaturan Jadwal Operasional',
        description: 'Jadwal dapur diatur: Buka 06:00 • Tutup 21:00 (Sen, Sel, Rab, Kam, Jum).',
        timeStr: '20:45 - Kemarin',
        timestamp: DateTime.now().subtract(const Duration(hours: 17)),
        valveStatus: 'TERBUKA',
        scheduleRole: 'setting',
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
  }

  // Status Simulasi & Realtime Tick
  Timer? _tickerTimer;
  Timer? _cookingTimerTicker;
  bool _naturalDriftEnabled = true;
  bool get naturalDriftEnabled => _naturalDriftEnabled;

  // Firebase Realtime Database & Heartbeat Tracking
  FirebaseDatabase? _firebaseDb;
  StreamSubscription<DatabaseEvent>? _telemetrySubscription;
  StreamSubscription<DatabaseEvent>? _scheduleSubscription;
  StreamSubscription<DatabaseEvent>? _logsSubscription;
  final Map<String, DateTime> _unitLastHeartbeatAt = {};
  final Map<String, String> _unitLastPacketSignature = {};
  final Set<String> _unitHasLiveTelemetry = {};
  final Map<String, DateTime> _lastAppValveActionAt = {};
  final Map<String, String> _activeScheduleLogId = {};
  int _logSeq = 0;
  bool _isFirebaseLive = false;
  bool get isFirebaseLive => _isFirebaseLive;

  // Active Toast
  ToastMessage? _activeToast;
  ToastMessage? get activeToast => _activeToast;
  Timer? _toastTimer;

  // Diagnostic State
  bool _isDiagnosticRunning = false;
  bool _isDiagnosticSuccess = false;
  Timer? _diagnosticResetTimer;
  bool _disposed = false;
  bool get isDiagnosticRunning => _isDiagnosticRunning;
  bool get isDiagnosticSuccess => _isDiagnosticSuccess;

  SigasService({bool enableFirebase = true}) {
    if (enableFirebase) {
      _initFirebase();
    }
    _startTelemetryTicker();
    _startCookingTimerTicker();
  }

  @override
  void notifyListeners() {
    if (!_disposed) {
      super.notifyListeners();
    }
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _userDevicesSubscription?.cancel();
    _telemetrySubscription?.cancel();
    _scheduleSubscription?.cancel();
    _logsSubscription?.cancel();
    _tickerTimer?.cancel();
    _cookingTimerTicker?.cancel();
    _toastTimer?.cancel();
    _diagnosticResetTimer?.cancel();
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
    _scheduleSubscription?.cancel();
    _logsSubscription?.cancel();
    if (_firebaseDb == null || _units.isEmpty) return;

    final unitId = currentUnit.id;
    if (unitId == '-' || unitId == 'U-07' || _isGuestMode) {
      _isFirebaseLive = false;
      notifyListeners();
      return;
    }

    _listenToCurrentUnitSchedule(unitId);
    _listenToCurrentUnitLogs(unitId);

    final ref = _firebaseDb!.ref('devices/$unitId/telemetry');

    _telemetrySubscription = ref.onValue.listen((event) {
      if (!event.snapshot.exists || event.snapshot.value == null) return;
      if (_units.isEmpty || currentUnit.id != unitId) return;
      try {
        final rawMap = event.snapshot.value;
        if (rawMap is! Map) return;

        final data = Map<String, dynamic>.from(rawMap);
        final double gasPpm = (data['gas_ppm'] as num?)?.toDouble() ?? 0.0;
        final double temp = (data['temperature'] as num?)?.toDouble() ?? 0.0;
        final double hum = (data['humidity'] as num?)?.toDouble() ?? 0.0;
        final double sensorR0 = (data['sensor_r0'] as num?)?.toDouble() ?? currentUnit.sensorR0;
        final double mq6Mv = (data['mq6_mv'] as num?)?.toDouble() ?? currentUnit.mq6Mv;
        final bool mq6Valid = (data['mq6_valid'] as bool?) ?? true;
        final bool dhtValid = (data['dht_valid'] as bool?) ?? (temp > 0.0);
        final bool rtcValid = (data['rtc_valid'] as bool?) ?? true;

        final String valveStr = (data['valve_state'] as String?) ??
            (data['valve_physical_state'] as String?) ??
            'OPEN';
        final String safetyStr = ((data['safety_state'] as String?) ??
                (data['safety_level'] as String?) ??
                'NORMAL')
            .toUpperCase();
        final bool isOnlineFlag = (data['is_online'] as bool?) ?? false;
        final int? serverTsMs = (data['server_ts'] as num?)?.toInt();
        final int? lastSeenTick = (data['last_seen'] as num?)?.toInt();
        final String sig = '${serverTsMs ?? ''}_${lastSeenTick ?? ''}_${gasPpm.toStringAsFixed(1)}';

        // Cek kesegaran paket: jangan anggap online jika hanya cache lama di Firebase
        bool actuallyOnline = isOnlineFlag;
        final prevSig = _unitLastPacketSignature[unitId];
        if (prevSig == null) {
          _unitLastPacketSignature[unitId] = sig;
          if (serverTsMs != null) {
            actuallyOnline = isOnlineFlag && isTelemetryTimestampFresh(serverTsMs, maxAge: const Duration(seconds: 25));
            if (actuallyOnline) {
              _unitLastHeartbeatAt[unitId] = DateTime.now();
            }
          } else if (isOnlineFlag) {
            // Kompatibilitas firmware sebelum ada server_ts: beri tenggang 12s untuk heartbeat berikutnya
            _unitLastHeartbeatAt[unitId] = DateTime.now();
          }
        } else if (prevSig != sig) {
          _unitLastPacketSignature[unitId] = sig;
          _unitLastHeartbeatAt[unitId] = DateTime.now();
          actuallyOnline = isOnlineFlag;
        } else {
          final lastHb = _unitLastHeartbeatAt[unitId];
          actuallyOnline = isOnlineFlag &&
              lastHb != null &&
              DateTime.now().difference(lastHb) <= const Duration(seconds: 12);
        }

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

        final prevUnit = currentUnit;
        final bool wasInitialized = _unitHasLiveTelemetry.contains(unitId);
        _unitHasLiveTelemetry.add(unitId);

        _isFirebaseLive = actuallyOnline;
        _units[_selectedUnitIndex] = prevUnit.copyWith(
          gasPpm: gasPpm,
          temperature: temp,
          humidity: hum,
          sensorR0: sensorR0,
          mq6Mv: mq6Mv,
          mq6Valid: mq6Valid,
          dhtValid: dhtValid,
          rtcValid: rtcValid,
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
          isConnected: actuallyOnline,
          lastUpdated: DateTime.now(),
          lastLatency: actuallyOnline ? '0.18s (Firebase Live)' : 'Offline',
        );

        // Deteksi transisi kejadian nyata dari hardware ESP32
        if (actuallyOnline) {
          if (sState == SystemSafetyState.emergency && prevUnit.safetyState != SystemSafetyState.emergency) {
            HapticFeedback.heavyImpact();
            showToast(
              'DARURAT — Proteksi Gas Aktif!',
              'Unit $unitId mendeteksi kondisi kritis (${gasPpm.round()} PPM / ${temp.toStringAsFixed(1)}°C). Katup diputus instan!',
              type: 'danger',
            );
            if (wasInitialized) {
              _addLog(
                IncidentType.danger,
                'DARURAT — Pemutusan Otomatis',
                'Sensor unit $unitId membaca ${gasPpm.round()} PPM, suhu ${temp.toStringAsFixed(1)}°C. Katup ditutup & sirine aktif.',
                'TERKUNCI TUTUP',
              );
            }
          } else if (wasInitialized &&
              sState == SystemSafetyState.warning &&
              prevUnit.safetyState == SystemSafetyState.normal) {
            HapticFeedback.mediumImpact();
            showToast(
              'Waspada Rembesan / Suhu Tinggi',
              'Unit $unitId membaca ${gasPpm.round()} PPM (${temp.toStringAsFixed(1)}°C). Segera periksa selang & kompor.',
              type: 'warning',
            );
            _addLog(
              IncidentType.warning,
              'Waspada — Indikasi Rembesan',
              'Unit $unitId melewati ambang waspada (${gasPpm.round()} PPM / ${temp.toStringAsFixed(1)}°C).',
              vStatus == ValveStatus.open ? 'TERBUKA' : 'TUTUP',
            );
          } else if (wasInitialized &&
              sState == SystemSafetyState.scheduled &&
              prevUnit.safetyState != SystemSafetyState.scheduled) {
            _addLog(
              IncidentType.schedule,
              'Jadwal Bertindak — Toko Tutup (Katup Ditutup)',
              'Di luar jam operasional (${prevUnit.openTime}–${prevUnit.closeTime}). Sistem berhasil mengunci aliran gas secara otomatis.',
              vStatus == ValveStatus.closed ? 'TERKUNCI TUTUP' : 'TUTUP',
              scheduleRole: 'action_close',
              parentLogId: _resolveScheduleParentLogId(unitId),
            );
          } else if (wasInitialized &&
              prevUnit.safetyState == SystemSafetyState.scheduled &&
              sState == SystemSafetyState.normal &&
              vStatus == ValveStatus.open &&
              !tActive) {
            final lastAppCmd = _lastAppValveActionAt[unitId];
            final fromAppRecently =
                lastAppCmd != null && DateTime.now().difference(lastAppCmd) < const Duration(seconds: 4);
            if (!fromAppRecently) {
              _addLog(
                IncidentType.schedule,
                'Jadwal Bertindak — Toko Buka (Katup Dibuka)',
                'Memasuki jam operasional (${prevUnit.openTime}–${prevUnit.closeTime}). Sistem berhasil membuka kembali aliran gas secara otomatis.',
                'TERBUKA',
                scheduleRole: 'action_open',
                parentLogId: _resolveScheduleParentLogId(unitId),
              );
            }
          } else if (wasInitialized && tExpired && !prevUnit.timerExpired) {
            HapticFeedback.mediumImpact();
            showToast(
              'Timer Masak Selesai (00:00)',
              'Waktu masak habis! Aliran gas kompor telah ditutup secara otomatis.',
              type: 'warning',
            );
            _addLog(
              IncidentType.schedule,
              'Timer Masak Selesai — Auto Cut-Off',
              'Hitung mundur timer masak mencapai 00:00. Aliran gas otomatis ditutup & alarm penanda berbunyi.',
              'TERKUNCI TUTUP',
            );
          } else if (wasInitialized && prevUnit.valveStatus != vStatus && sState == prevUnit.safetyState) {
            final lastAppCmd = _lastAppValveActionAt[unitId];
            final fromAppRecently = lastAppCmd != null && DateTime.now().difference(lastAppCmd) < const Duration(seconds: 4);
            if (!fromAppRecently) {
              _addLog(
                IncidentType.manual,
                vStatus == ValveStatus.open ? 'Katup Dibuka dari Perangkat' : 'Katup Ditutup dari Perangkat',
                'Perubahan posisi katup diterima langsung dari tombol/kontrol fisik ESP32 ($unitId).',
                vStatus == ValveStatus.open ? 'TERBUKA' : 'TUTUP',
              );
            }
          }
        }

        _appendGasHistory(unitId, gasPpm);
        notifyListeners();
      } catch (e) {
        debugPrint('Error parsing telemetry from Firebase: $e');
      }
    }, onError: (err) {
      debugPrint('Telemetry stream error: $err');
      _isFirebaseLive = false;
    });
  }

  /// Sinkronisasi 2 arah jadwal operasional dari node /settings/schedule ESP32
  void _listenToCurrentUnitSchedule(String unitId) {
    _scheduleSubscription?.cancel();
    if (_firebaseDb == null) return;

    _scheduleSubscription = _firebaseDb!.ref('devices/$unitId/settings/schedule').onValue.listen((event) {
      if (!event.snapshot.exists || event.snapshot.value == null) return;
      if (_units.isEmpty || currentUnit.id != unitId) return;
      try {
        final raw = event.snapshot.value;
        if (raw is! Map) return;
        final data = Map<String, dynamic>.from(raw);
        final openTime = data['open_time']?.toString() ?? currentUnit.openTime;
        final closeTime = data['close_time']?.toString() ?? currentUnit.closeTime;
        final enabled = (data['enabled'] as bool?) ?? currentUnit.scheduleEnabled;
        final daysMask = (data['active_days_mask'] as num?)?.toInt();
        final rawDays = (data['active_days'] as List<dynamic>?)?.map((e) => e.toString()).toList();
        final activeDays = daysMask != null
            ? KitchenUnit.daysFromBitmask(daysMask)
            : (rawDays != null && rawDays.isNotEmpty
                ? KitchenUnit.daysFromBitmask(KitchenUnit.bitmaskFromDays(rawDays))
                : currentUnit.activeDays);

        _units[_selectedUnitIndex] = currentUnit.copyWith(
          openTime: openTime,
          closeTime: closeTime,
          scheduleEnabled: enabled,
          activeDays: activeDays,
        );

        if (!enabled) {
          _schedules.removeWhere((s) => s.id == 'unit-$unitId');
        } else {
          final sched = ScheduleModel(
            id: 'unit-$unitId',
            name: 'Jadwal Operasional ${currentUnit.name}',
            openTime: openTime,
            closeTime: closeTime,
            activeDays: activeDays,
            isActive: enabled,
          );
          final idx = _schedules.indexWhere((s) => s.id == 'unit-$unitId');
          if (idx >= 0) {
            _schedules[idx] = sched;
          } else {
            _schedules.insert(0, sched);
          }
        }
        notifyListeners();
      } catch (e) {
        debugPrint('Error parsing schedule from Firebase: $e');
      }
    });
  }

  /// Sinkronisasi riwayat kejadian nyata per unit dari Firebase RTDB
  void _listenToCurrentUnitLogs(String unitId) {
    _logsSubscription?.cancel();
    if (_firebaseDb == null) return;

    _logsSubscription = _firebaseDb!.ref('devices/$unitId/logs').limitToLast(50).onValue.listen((event) {
      if (_units.isEmpty || currentUnit.id != unitId) return;
      if (!event.snapshot.exists || event.snapshot.value == null) {
        _incidentLogs.clear();
        notifyListeners();
        return;
      }
      try {
        final raw = event.snapshot.value;
        if (raw is! Map) return;
        final loaded = <IncidentLog>[];
        raw.forEach((key, val) {
          if (val is Map) {
            final map = Map<String, dynamic>.from(val);
            map['id'] ??= key.toString();
            loaded.add(IncidentLog.fromJson(map));
          }
        });
        loaded.sort((a, b) => b.timestamp.compareTo(a.timestamp));
        _incidentLogs
          ..clear()
          ..addAll(loaded.take(50));
        notifyListeners();
      } catch (e) {
        debugPrint('Error parsing incident logs from Firebase: $e');
      }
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
          'Aliran gas kompor otomatis ditutup untuk keamanan.',
          type: 'warning',
        );
        _addLog(
          IncidentType.schedule,
          'Timer Masak Selesai — Auto Cut-Off',
          'Waktu masak telah habis (00:00). Aliran gas otomatis ditutup oleh sistem.',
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

  /// Timer detak per 2 detik: watchdog offline real-time ESP32 + simulasi demo halus per 4 detik
  void _startTelemetryTicker() {
    int tickCount = 0;
    _tickerTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      if (_units.isEmpty) return;
      tickCount++;
      final unit = currentUnit;
      final isDemoUnit = _isGuestMode || unit.id == 'U-07';

      // 1. Watchdog Offline Nyata untuk ESP32 Fisik (jika > 12 detik tidak ada heartbeat baru)
      if (!isDemoUnit) {
        final lastHb = _unitLastHeartbeatAt[unit.id];
        if (unit.isConnected &&
            (lastHb == null || DateTime.now().difference(lastHb) > const Duration(seconds: 12))) {
          _isFirebaseLive = false;
          _units[_selectedUnitIndex] = unit.copyWith(
            isConnected: false,
            lastLatency: 'Offline (Timeout)',
          );
          notifyListeners();
        }
        return;
      }

      if (_isFirebaseLive || tickCount % 2 != 0) return;

      if (_naturalDriftEnabled && unit.safetyState == SystemSafetyState.normal) {
        _driftStepCount++;
        final rand = Random();
        final gasNoise = (rand.nextDouble() - 0.5) * 0.5;
        final newGas = (unit.gasPpm + gasNoise).clamp(79.0, 84.5);

        const baseTemp = 28.5;
        final tempOffset = _tempOffsets[_driftStepCount % _tempOffsets.length];
        final newTemp = baseTemp + tempOffset;

        const baseHum = 62.0;
        final humOffset = _humOffsets[_driftStepCount % _humOffsets.length];
        final newHum = baseHum + humOffset;

        _units[_selectedUnitIndex] = unit.copyWith(
          gasPpm: double.parse(newGas.toStringAsFixed(1)),
          temperature: double.parse(newTemp.toStringAsFixed(1)),
          humidity: double.parse(newHum.toStringAsFixed(1)),
          lastUpdated: DateTime.now(),
        );
      }

      _appendGasHistory(unit.id, currentUnit.gasPpm);
      notifyListeners();
    });
  }

  /// Tampilkan Pesan Toast Notifikasi
  void showToast(String title, String message, {String type = 'info'}) {
    _toastTimer?.cancel();
    _activeToast = ToastMessage(title: title, message: message, type: type);
    notifyListeners();

    _toastTimer = Timer(const Duration(seconds: 4), () {
      if (_activeToast?.title == title) {
        _activeToast = null;
        notifyListeners();
      }
    });
  }

  void dismissToast() {
    _toastTimer?.cancel();
    _activeToast = null;
    notifyListeners();
  }

  /// ------------------------------------------------------------------------
  /// LOGIKA HIRARKI KEAMANAN 3 LAPIS
  /// ------------------------------------------------------------------------

  /// Pastikan hanya unit fisik milik pengguna (bukan Guest Mode / Demo) yang menulis ke Firebase RTDB
  bool canSyncUnitToCloud(KitchenUnit unit) =>
      _firebaseDb != null && !_isGuestMode && unit.id != 'U-07' && unit.id != '-';

  /// Buka / Tutup Katup Gas secara Manual dari HP
  bool toggleValveManual() {
    if (_units.isEmpty) return false;
    final unit = currentUnit;

    // Safety Interlock: Katup dilarang keras dibuka jika status darurat / bahaya gas / panas aktif!
    if (!unit.isValveOpen &&
        (unit.safetyState == SystemSafetyState.emergency || unit.isGasEmergency || unit.isTempEmergency)) {
      showToast(
        'Aksi Ditolak: Interlock Keamanan!',
        'Katup gas tidak dapat dibuka karena sensor mendeteksi kebocoran gas atau api.',
        type: 'danger',
      );
      return false;
    }

    final newStatus = unit.isValveOpen ? ValveStatus.closed : ValveStatus.open;
    final latency = '${(0.25 + Random().nextDouble() * 0.12).toStringAsFixed(2)}s';
    _lastAppValveActionAt[unit.id] = DateTime.now();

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
    if (canSyncUnitToCloud(unit)) {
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
    if (_units.isEmpty) return;
    final unit = currentUnit;
    _units[_selectedUnitIndex] = unit.copyWith(isBuzzerMuted: true);

    if (canSyncUnitToCloud(unit)) {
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
    if (_units.isEmpty) return;
    final unit = currentUnit;
    final bool isDemo = _isGuestMode || unit.id == 'U-07';
    _lastAppValveActionAt[unit.id] = DateTime.now();

    if (isDemo) {
      _units[_selectedUnitIndex] = unit.copyWith(
        gasPpm: 86.0,
        temperature: 28.0,
        safetyState: SystemSafetyState.normal,
        valveStatus: ValveStatus.open,
        isBuzzerActive: false,
        isBuzzerMuted: false,
        lastUpdated: DateTime.now(),
      );
      showToast('Sistem Direset Normal', 'Kondisi dapur telah dinormalkan dan katup dibuka kembali.', type: 'success');
    } else {
      // Pada unit fisik nyata, pertahankan angka sensor riil dan kirim perintah ke ESP32
      _units[_selectedUnitIndex] = unit.copyWith(
        isBuzzerMuted: false,
        lastUpdated: DateTime.now(),
      );
      showToast(
        'Perintah Reset Dikirim',
        'Memulihkan status darurat ESP32 (${unit.id}). Pastikan sumber gas sudah aman & berventilasi.',
        type: 'info',
      );
    }

    if (canSyncUnitToCloud(unit)) {
      _firebaseDb!.ref('devices/${unit.id}/commands').update({
        'valve_action': 'OPEN_RESTORE',
        'system_reset': true,
        'buzzer_mute': false,
        'command_timestamp': ServerValue.timestamp,
      }).catchError((e) {
        debugPrint('Firebase reset command error: $e');
      });
    }

    _addLog(
      IncidentType.normal,
      'Sistem Direset Operator',
      'Operator meminta pemulihan status normal setelah verifikasi ventilasi dapur aman.',
      isDemo ? 'TERBUKA' : (unit.isValveOpen ? 'TERBUKA' : 'TUTUP'),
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
          'Gas pekat 680 PPM! Aliran gas otomatis diputus (<0.2s) & alarm sirine aktif.',
          type: 'danger',
        );
        _addLog(
          IncidentType.danger,
          'DARURAT — Kebocoran Gas Kritis',
          'Gas pekat 680 PPM terdeteksi! Aliran gas otomatis ditutup & buzzer aktif.',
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
        showToast('Mode Toko Tutup', 'Aliran gas otomatis dikunci di luar jam operasional dapur UMKM.', type: 'warning');
        _addLog(
          IncidentType.schedule,
          'Jadwal Bertindak — Toko Tutup (Katup Ditutup)',
          'Di luar jam operasional (${unit.openTime}–${unit.closeTime}). Sistem berhasil mengunci aliran gas secara otomatis.',
          'TERKUNCI TUTUP',
          scheduleRole: 'action_close',
          parentLogId: _resolveScheduleParentLogId(unit.id),
        );
        break;
    }
    notifyListeners();
  }

  String? _resolveScheduleParentLogId(String unitId) {
    final cached = _activeScheduleLogId[unitId];
    if (cached != null) return cached;
    for (final log in _incidentLogs) {
      if (log.unitId == unitId && log.isScheduleSetting) {
        _activeScheduleLogId[unitId] = log.id;
        return log.id;
      }
    }
    return null;
  }

  /// Tambah Log Baru (dan simpan ke Firebase untuk perangkat fisik nyata)
  String _addLog(
    IncidentType type,
    String title,
    String desc,
    String valve, {
    String? scheduleRole,
    String? parentLogId,
  }) {
    final now = DateTime.now();
    _logSeq++;
    final timeStr = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')} - Hari ini';
    final logId = 'log-${now.millisecondsSinceEpoch}-$_logSeq';
    final log = IncidentLog(
      id: logId,
      unitId: currentUnit.id,
      unitName: currentUnit.name,
      type: type,
      title: title,
      description: desc,
      timeStr: timeStr,
      timestamp: now,
      valveStatus: valve,
      scheduleRole: scheduleRole,
      parentLogId: parentLogId,
    );
    _incidentLogs.insert(0, log);
    if (_incidentLogs.length > 50) {
      _incidentLogs.removeLast();
    }

    if (_firebaseDb != null && !_isGuestMode && currentUnit.id != '-' && currentUnit.id != 'U-07') {
      _firebaseDb!.ref('devices/${currentUnit.id}/logs/${log.id}').set(log.toJson()).catchError((e) {
        debugPrint('Firebase save incident log error: $e');
      });
    }
    return logId;
  }

  /// ------------------------------------------------------------------------
  /// SMART TIMER MASAK (SINKRON DUA ARAH APLIKASI & PERANGKAT SIGAS)
  /// ------------------------------------------------------------------------

  /// Mulai Timer Masak Hitung Mundur (detik) & Buka Katup Gas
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

    if (canSyncUnitToCloud(unit)) {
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
      'Aliran gas dibuka. Kompor akan dimatikan otomatis saat waktu mencapai 00:00.',
      type: 'success',
    );
    _addLog(
      IncidentType.schedule,
      'Timer Masak Dimulai ($label)',
      'Hitung mundur aktif selama $label (tersinkron dengan panel & pengatur waktu di unit SIGAS).',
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

    if (canSyncUnitToCloud(unit)) {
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

    if (canSyncUnitToCloud(unit)) {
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

  /// Tutup notifikasi timer selesai sambil menjaga katup gas tetap tertutup aman
  void acknowledgeTimerExpired() {
    if (_units.isEmpty) return;
    final unit = currentUnit;
    _lastAppValveActionAt[unit.id] = DateTime.now();

    _units[_selectedUnitIndex] = unit.copyWith(
      timerActive: false,
      timerPaused: false,
      timerRemainingSec: 0,
      timerTargetSec: 0,
      timerExpired: false,
      valveStatus: ValveStatus.closed,
      manualOverrideClosed: true,
      lastUpdated: DateTime.now(),
    );

    if (canSyncUnitToCloud(unit)) {
      _firebaseDb!.ref('devices/${unit.id}/commands').update({
        'timer_action': 'ACK_EXPIRED',
        'timer_duration_sec': 0,
        'command_timestamp': ServerValue.timestamp,
      }).catchError((e) {
        debugPrint('Firebase ack expired timer error: $e');
      });
    }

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

    if (canSyncUnitToCloud(unit)) {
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

  /// Setel durasi prasetel timer saat siaga & sinkronkan ke ESP32 bila terhubung
  void setCookingTimerDraftSeconds(int durationSeconds) {
    final unit = currentUnit;
    final clampedSec = durationSeconds.clamp(15, 10800);
    if (_units.isEmpty) return;

    _units[_selectedUnitIndex] = unit.copyWith(
      timerRemainingSec: clampedSec,
      timerTargetSec: unit.timerActive ? max(unit.timerTargetSec, clampedSec) : clampedSec,
      timerExpired: false,
      lastUpdated: DateTime.now(),
    );

    if (canSyncUnitToCloud(unit) && unit.isConnected) {
      _firebaseDb!.ref('devices/${unit.id}/commands').update({
        'timer_action': 'SET_DURATION',
        'timer_duration_sec': clampedSec,
        'command_timestamp': ServerValue.timestamp,
      }).catchError((e) {
        debugPrint('Firebase set timer preset error: $e');
      });
    }

    notifyListeners();
  }

  /// Kirim perintah kalibrasi udara bersih MQ-6 ke ESP32
  Future<void> calibrateMq6Sensor() async {
    if (!hasDevices) return;
    final unit = currentUnit;
    if (_isGuestMode || unit.id == 'U-07') {
      showToast(
        'Simulasi Kalibrasi MQ-6',
        'Baseline udara bersih unit ${unit.id} disegarkan ke R0 optimal.',
        type: 'success',
      );
      return;
    }

    if (!unit.isConnected) {
      showToast(
        'Perangkat Offline',
        'Pastikan alat ${unit.id} menyala dan terhubung Wi-Fi sebelum mengirim perintah kalibrasi.',
        type: 'warning',
      );
      return;
    }

    if (_firebaseDb != null) {
      try {
        await _firebaseDb!.ref('devices/${unit.id}/commands').update({
          'calibrate_mq6': true,
          'command_timestamp': ServerValue.timestamp,
        });
        showToast(
          'Kalibrasi MQ-6 Dikirim',
          'ESP32 sedang menstabilkan pemanas sensor di udara bersih (sekitar 5–15 detik).',
          type: 'info',
        );
        _addLog(
          IncidentType.normal,
          'Kalibrasi Sensor MQ-6',
          'Perintah kalibrasi ulang baseline R0 udara bersih dikirim dari aplikasi.',
          unit.isValveOpen ? 'TERBUKA' : 'TUTUP',
        );
      } catch (e) {
        showToast('Gagal Mengirim Perintah', '$e', type: 'danger');
      }
    }
  }

  /// Evaluasi apakah timestamp paket telemetri masih segar (bukan cache lama alat offline)
  static bool isTelemetryTimestampFresh(
    int? serverTsMs, {
    Duration maxAge = const Duration(seconds: 30),
    DateTime? now,
  }) {
    if (serverTsMs == null || serverTsMs <= 0) return false;
    final current = now ?? DateTime.now();
    final packetTime = DateTime.fromMillisecondsSinceEpoch(serverTsMs);
    final diff = current.difference(packetTime);
    return diff <= maxAge;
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

  /// Simpan Pengaturan Jam Operasional Baru & Catat Sub-Histori Aksi Jadwal
  void saveOperatingHours(String openTime, String closeTime, List<String> activeDays, {bool enabled = true}) {
    final unit = currentUnit;
    final bool liveHardware = canSyncUnitToCloud(unit) && unit.isConnected;
    final isOpenNow = !enabled || _isCurrentTimeWithinSchedule(openTime, closeTime);

    SystemSafetyState nextSafety = unit.safetyState;
    ValveStatus nextValve = unit.valveStatus;
    if (!liveHardware && !unit.isGasEmergency && !unit.isTempEmergency && !unit.timerActive) {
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

    // Catat histori pengaturan jadwal, lalu sub-histori aksi buka/tutup jika langsung dieksekusi (offline/demo)
    final daysSummary = activeDays.length == 7
        ? 'Setiap Hari'
        : (activeDays.isEmpty ? 'Tanpa hari dipilih' : activeDays.join(', '));
    final String settingLogId;
    if (enabled) {
      settingLogId = _addLog(
        IncidentType.schedule,
        'Pengaturan Jadwal Operasional',
        'Jadwal dapur diatur: Buka $openTime • Tutup $closeTime ($daysSummary).',
        nextValve == ValveStatus.open ? 'TERBUKA' : 'TERKUNCI TUTUP',
        scheduleRole: 'setting',
      );
      _activeScheduleLogId[unit.id] = settingLogId;
    } else {
      settingLogId = _addLog(
        IncidentType.schedule,
        'Pengaturan Jadwal Dinonaktifkan',
        'Penguncian otomatis jam operasional toko dinonaktifkan.',
        nextValve == ValveStatus.open ? 'TERBUKA' : 'TERKUNCI TUTUP',
        scheduleRole: 'setting',
      );
      _activeScheduleLogId[unit.id] = settingLogId;
    }

    if (!liveHardware && (nextSafety != unit.safetyState || nextValve != unit.valveStatus)) {
      if (nextSafety == SystemSafetyState.scheduled && nextValve == ValveStatus.closed) {
        _addLog(
          IncidentType.schedule,
          'Jadwal Bertindak — Toko Tutup (Katup Ditutup)',
          'Di luar jam operasional ($openTime–$closeTime). Sistem berhasil mengunci aliran gas secara otomatis.',
          'TERKUNCI TUTUP',
          scheduleRole: 'action_close',
          parentLogId: settingLogId,
        );
      } else if (unit.safetyState == SystemSafetyState.scheduled &&
          nextSafety == SystemSafetyState.normal &&
          nextValve == ValveStatus.open) {
        _addLog(
          IncidentType.schedule,
          'Jadwal Bertindak — Toko Buka (Katup Dibuka)',
          'Memasuki jam operasional ($openTime–$closeTime). Sistem berhasil membuka kembali aliran gas secara otomatis.',
          'TERBUKA',
          scheduleRole: 'action_open',
          parentLogId: settingLogId,
        );
      }
    }

    // Kirim sinkronisasi jadwal & jam HP ke Firebase Realtime Database (disimpan ke Flash NVS & jadwal perangkat)
    if (canSyncUnitToCloud(unit)) {
      final nowSec = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      final daysMask = KitchenUnit.bitmaskFromDays(activeDays);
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
          ? 'Jadwal jam operasional $openTime - $closeTime berhasil disimpan & diaktifkan.'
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
    final bool liveHardware = canSyncUnitToCloud(unit) && unit.isConnected;
    final bool wasScheduleLocked = unit.safetyState == SystemSafetyState.scheduled;
    final ValveStatus nextValve = (!liveHardware && wasScheduleLocked) ? ValveStatus.open : unit.valveStatus;
    final SystemSafetyState nextSafety = (!liveHardware && wasScheduleLocked)
        ? SystemSafetyState.normal
        : unit.safetyState;

    if (_schedules.isEmpty) {
      _units[_selectedUnitIndex] = unit.copyWith(
        scheduleEnabled: false,
        safetyState: nextSafety,
        valveStatus: nextValve,
      );
      if (canSyncUnitToCloud(unit)) {
        _firebaseDb!.ref('devices/${unit.id}/settings/schedule').update({
          'enabled': false,
          'updated_at': ServerValue.timestamp,
        }).catchError((e) {
          debugPrint('Firebase disable schedule error: $e');
        });
      }
    }

    final settingLogId = _addLog(
      IncidentType.schedule,
      'Jadwal Operasional Dihapus',
      'Pengaturan jadwal buka & tutup dapur dihapus dari sistem.',
      nextValve == ValveStatus.open ? 'TERBUKA' : 'TERKUNCI TUTUP',
      scheduleRole: 'setting',
    );
    _activeScheduleLogId[unit.id] = settingLogId;

    if (!liveHardware && wasScheduleLocked && nextValve == ValveStatus.open) {
      _addLog(
        IncidentType.schedule,
        'Jadwal Bertindak — Toko Buka (Katup Dibuka)',
        'Jadwal penguncian dihapus. Sistem berhasil membuka kembali aliran gas secara otomatis.',
        'TERBUKA',
        scheduleRole: 'action_open',
        parentLogId: settingLogId,
      );
    }

    showToast('Jadwal Dihapus', 'Jadwal berhasil dihapus dan disinkronkan.', type: 'info');
    notifyListeners();
  }

  /// Uji Sambungan, Respon Sistem & Kalibrasi Otomatis
  Future<void> runSelfDiagnostic() async {
    if (!hasDevices) {
      showToast('Belum Ada Perangkat', 'Silakan hubungkan unit alat SIGAS terlebih dahulu.', type: 'warning');
      return;
    }

    _isDiagnosticRunning = true;
    _isDiagnosticSuccess = false;
    notifyListeners();

    final unit = currentUnit;
    final bool shouldCalibrateCloud = canSyncUnitToCloud(unit) && unit.isConnected;

    // Otomatis kirim perintah kalibrasi baseline sensor udara bersih ke ESP32
    if (shouldCalibrateCloud) {
      try {
        await _firebaseDb!.ref('devices/${unit.id}/commands').update({
          'calibrate_mq6': true,
          'command_timestamp': ServerValue.timestamp,
        });
      } catch (e) {
        debugPrint('Firebase auto calibrate error: $e');
      }
      // ESP32 butuh ~5–8 detik untuk stabilisasi heater MQ-6 sambil mengirim heartbeat berkala
      await Future.delayed(const Duration(seconds: 7));
    } else {
      await Future.delayed(const Duration(milliseconds: 1400));
    }

    _isDiagnosticRunning = false;

    final latestUnit = currentUnit;
    // Evaluasi apakah perangkat terbaru benar-benar tersambung dan mengirim data sensor valid
    final bool isReceivingData = latestUnit.id == unit.id &&
        latestUnit.isConnected &&
        (latestUnit.mq6Valid || latestUnit.gasPpm > 0 || latestUnit.temperature > 0);

    if (isReceivingData) {
      _isDiagnosticSuccess = true;
      final sensorNote = !latestUnit.dhtValid
          ? 'MQ-6 terkalibrasi, namun sensor suhu DHT22 belum terdeteksi.'
          : 'Unit ${latestUnit.name} (${latestUnit.id}) aktif, terhubung ke Cloud, dan sensor telah diselaraskan.';
      showToast(
        'Sistem Siaga & Terkalibrasi',
        sensorNote,
        type: 'success',
      );
      _addLog(
        IncidentType.normal,
        'Uji Respon & Kalibrasi Otomatis',
        'Sistem proteksi dan baseline sensor berhasil diverifikasi & disinkronkan.',
        latestUnit.isValveOpen ? 'TERBUKA' : 'TUTUP',
      );
    } else {
      _isDiagnosticSuccess = false;
      showToast(
        'Perangkat Offline / Menunggu Sinyal',
        'Unit ${unit.id} tidak merespons heartbeat terbaru. Pastikan alat menyala dan terhubung Wi-Fi.',
        type: 'warning',
      );
    }
    notifyListeners();

    // Auto reset diagnostic badge after 4 seconds
    _diagnosticResetTimer?.cancel();
    _diagnosticResetTimer = Timer(const Duration(seconds: 4), () {
      _isDiagnosticSuccess = false;
      notifyListeners();
    });
  }

  /// Ekspor Riwayat Kejadian ke Format CSV
  String generateCsvReport({bool isEnglish = false}) {
    final buffer = StringBuffer();
    if (isEnglish) {
      buffer.writeln('Incident ID,Time,Unit,Category,Incident Title,Action / Description,Valve Status');
    } else {
      buffer.writeln('ID Kejadian,Waktu,Unit,Kategori,Judul Insiden,Tindakan / Keterangan,Status Katup');
    }
    for (final log in _incidentLogs) {
      final time = isEnglish
          ? log.timeStr.replaceAll('Hari ini', 'Today').replaceAll('Kemarin', 'Yesterday')
          : log.timeStr;
      final valve = isEnglish
          ? (log.valveStatus.toUpperCase().contains('TERBUKA') ? 'OPEN' : 'CLOSED')
          : log.valveStatus;
      buffer.writeln(
        '"${log.id}","$time","${log.unitName}","${log.categoryLabel}","${log.title}","${log.description}","$valve"',
      );
    }
    return buffer.toString();
  }
}
