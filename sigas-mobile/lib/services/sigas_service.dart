import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_config.dart';
import '../models/kitchen_unit.dart';
import '../models/incident_log.dart';
import '../models/schedule_model.dart';
import '../utils/pin_security.dart';
import 'language_service.dart';
import 'notification_service.dart';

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

class _PendingValveCommand {
  final ValveStatus targetStatus;
  final DateTime sentAt;
  final int commandSeq;

  const _PendingValveCommand({
    required this.targetStatus,
    required this.sentAt,
    required this.commandSeq,
  });
}

class _PendingTimerCommand {
  final bool targetActive;
  final bool targetPaused;
  final int? expectedSeconds;
  final bool isDurationAdjust;
  final DateTime sentAt;
  final int commandSeq;

  const _PendingTimerCommand({
    required this.targetActive,
    required this.targetPaused,
    this.expectedSeconds,
    this.isDurationAdjust = false,
    required this.sentAt,
    required this.commandSeq,
  });
}

/// Hasil inspeksi status kepemilikan & akses unit di Firebase RTDB
class UnitCloudAccessStatus {
  final String? cloudOwnerUid;
  final String? cloudOwnerEmail;
  final String? currentUid;
  final bool allowStaffPairing;
  final List<Map<String, dynamic>> members;
  final bool hasOwnerMismatch;
  final bool hasNoOwner;
  final String? errorMessage;

  const UnitCloudAccessStatus({
    this.cloudOwnerUid,
    this.cloudOwnerEmail,
    this.currentUid,
    this.allowStaffPairing = false,
    this.members = const [],
    this.hasOwnerMismatch = false,
    this.hasNoOwner = false,
    this.errorMessage,
  });
}

/// Service Utama SIGAS: Logika Hirarki 3 Lapis, Sinkronisasi Telemetri, & Multi-Unit
class SigasService extends ChangeNotifier {
  static const String _prefCachedDevicesPrefix = 'sigas_cached_devices_';
  static const String _prefPendingDevicesPrefix = 'sigas_pending_devices_';
  static const String _prefSelectedUnitPrefix = 'sigas_selected_unit_';
  static const String _prefGasHistoryPrefix = 'sigas_gas_history_';
  static const int maxGasHistoryPoints = 120;

  // Daftar unit perangkat milik pengguna (Kosong saat akun baru, terisi jika mode tamu atau sudah pairing)
  List<KitchenUnit> _units = [];
  bool _isGuestMode = false;
  String? _activeUserId;
  String? _userDevicesInitStartedForUid;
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
    if (_activeUserId == uid &&
        _isGuestMode == isGuest &&
        (_units.isNotEmpty || (!isGuest && uid != null && _userDevicesInitStartedForUid == uid) || (!isGuest && uid == null))) {
      return;
    }
    _activeUserId = uid;
    _isGuestMode = isGuest;
    _userDevicesInitStartedForUid = (!isGuest && uid != null) ? uid : null;

    _userDevicesSubscription?.cancel();
    _userDevicesSubscription = null;
    _clearActiveDeviceStreams(clearData: true);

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
      // Akun Manusia Asli: Muat cache perangkat lokal lebih dulu agar tidak hilang saat offline/cold-start, lalu sinkron Firebase
      _units = [];
      _schedules.clear();
      _incidentLogs.clear();
      _selectedUnitIndex = 0;
      notifyListeners();
      unawaited(_initUserDevicesFlow(uid));
    } else {
      _units = [];
      _schedules.clear();
      _incidentLogs.clear();
      _selectedUnitIndex = 0;
      _syncNotificationSubscriptions();
      notifyListeners();
    }
  }

  void _syncNotificationSubscriptions() {
    if (!_enableNotifications) return;
    unawaited(
      NotificationService.instance.syncUserDeviceSubscriptions(
        uid: _activeUserId,
        unitIds: _units.map((u) => u.id).toList(),
        isGuest: _isGuestMode,
        firebaseDb: _firebaseDb,
      ),
    );
  }

  Future<void> _initUserDevicesFlow(String uid) async {
    await _restoreCachedUnitsForUser(uid);
    if (_disposed || _activeUserId != uid || _isGuestMode) return;
    _listenToUserDevices(uid);
    unawaited(_syncPendingUnitsToCloud(uid));
  }

  Future<void> _restoreCachedUnitsForUser(String uid) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_disposed || _activeUserId != uid || _isGuestMode) return;
      final raw = prefs.getString('$_prefCachedDevicesPrefix$uid');
      if (raw == null || raw.isEmpty) return;

      final decoded = jsonDecode(raw);
      if (decoded is! List || decoded.isEmpty) return;

      final restored = <KitchenUnit>[];
      for (final item in decoded) {
        if (item is Map) {
          final id = item['id']?.toString().trim() ?? '';
          if (id.isEmpty) continue;
          final isDemoU07 = (id == 'U-07');
          final rawDays = (item['active_days'] as List<dynamic>?)
                  ?.map((e) => e.toString())
                  .toList() ??
              const ['Sen', 'Sel', 'Rab', 'Kam', 'Jum'];
          restored.add(KitchenUnit(
            id: id,
            name: item['name']?.toString() ?? 'Unit $id',
            category: item['category']?.toString() ?? 'Tabung LPG • Dapur Kios',
            gasPpm: isDemoU07 ? 82.0 : 0.0,
            temperature: isDemoU07 ? 28.5 : 0.0,
            humidity: isDemoU07 ? 62.0 : 0.0,
            mq6Valid: isDemoU07,
            dhtValid: isDemoU07,
            rtcValid: isDemoU07,
            valveStatus: ValveStatus.open,
            safetyState: SystemSafetyState.normal,
            openTime: item['open_time']?.toString() ?? '06:00',
            closeTime: item['close_time']?.toString() ?? '21:00',
            activeDays: rawDays,
            scheduleEnabled: (item['schedule_enabled'] as bool?) ?? true,
            isConnected: isDemoU07,
            lastUpdated: DateTime.now(),
            pairingPin: item['pin_hash']?.toString() ??
                (item['pin'] != null
                    ? PinSecurity.hashPin(id, item['pin'].toString())
                    : PinSecurity.hashPin(id, '123456')),
            iconKey: item['icon_key']?.toString() ?? 'stove',
            userRole: item['user_role']?.toString() ?? 'OWNER',
          ));
        }
      }

      if (restored.isNotEmpty && _units.isEmpty && _activeUserId == uid && !_isGuestMode) {
        _units = restored;
        final savedSelectedId = prefs.getString('$_prefSelectedUnitPrefix$uid');
        if (savedSelectedId != null) {
          final idx = _units.indexWhere((u) => u.id == savedSelectedId);
          if (idx >= 0) _selectedUnitIndex = idx;
        }
        notifyListeners();
        _listenToCurrentUnitTelemetry();
      }
    } catch (e) {
      debugPrint('Error restoring cached user devices: $e');
    }
  }

  Future<void> _saveCachedUnitsForUser(String uid) async {
    if (_isGuestMode) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final payload = _units
          .map((u) => {
                'id': u.id,
                'name': u.name,
                'category': u.category,
                'pin_hash': u.pairingPin.length == 64
                    ? u.pairingPin
                    : PinSecurity.hashPin(u.id, u.pairingPin),
                'user_role': u.userRole,
                'icon_key': u.iconKey,
                'open_time': u.openTime,
                'close_time': u.closeTime,
                'active_days': u.activeDays,
                'schedule_enabled': u.scheduleEnabled,
              })
          .toList();
      await prefs.setString('$_prefCachedDevicesPrefix$uid', jsonEncode(payload));
      if (_units.isNotEmpty) {
        await prefs.setString('$_prefSelectedUnitPrefix$uid', currentUnit.id);
      } else {
        await prefs.remove('$_prefSelectedUnitPrefix$uid');
      }
    } catch (e) {
      debugPrint('Error saving cached user devices: $e');
    }
  }

  Future<Set<String>> _getPendingSyncDeviceIds(String uid) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return (prefs.getStringList('$_prefPendingDevicesPrefix$uid') ?? const <String>[]).toSet();
    } catch (_) {
      return <String>{};
    }
  }

  Future<void> _markDevicePendingSync(String uid, String unitId, {required bool pending}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = '$_prefPendingDevicesPrefix$uid';
      final set = (prefs.getStringList(key) ?? const <String>[]).toSet();
      if (pending) {
        set.add(unitId);
      } else {
        set.remove(unitId);
      }
      await prefs.setStringList(key, set.toList());
    } catch (e) {
      debugPrint('Error updating pending device sync set: $e');
    }
  }

  Future<bool> _pushDeviceRegistrationToCloud(String uid, KitchenUnit unit) async {
    if (_firebaseDb == null) return false;
    try {
      final pinHash = unit.pairingPin.length == 64
          ? unit.pairingPin
          : PinSecurity.hashPin(unit.id, unit.pairingPin);
      await _firebaseDb!.ref('users/$uid/devices/${unit.id}').set({
        'id': unit.id,
        'name': unit.name,
        'category': unit.category,
        'pin_hash': pinHash,
        'user_role': unit.userRole,
        'icon_key': unit.iconKey,
        'paired_at': ServerValue.timestamp,
      });
      await _markDevicePendingSync(uid, unit.id, pending: false);
      return true;
    } catch (e) {
      debugPrint('Cloud device registration sync deferred for ${unit.id}: $e');
      await _markDevicePendingSync(uid, unit.id, pending: true);
      return false;
    }
  }

  Future<void> _syncPendingUnitsToCloud(String uid) async {
    if (_firebaseDb == null) return;
    final pendingIds = await _getPendingSyncDeviceIds(uid);
    if (pendingIds.isEmpty) return;
    for (final unit in _units) {
      if (pendingIds.contains(unit.id)) {
        await _pushDeviceRegistrationToCloud(uid, unit);
      }
    }
  }

  /// Sinkronisasi daftar perangkat yang dimiliki oleh akun pengguna dari Firebase
  void _listenToUserDevices(String uid) {
    if (_firebaseDb == null) return;
    _userDevicesSubscription?.cancel();
    final devicesRef = _firebaseDb!.ref('users/$uid/devices');
    try {
      devicesRef.keepSynced(true);
    } catch (_) {}

    _userDevicesSubscription = devicesRef.onValue.listen((event) async {
      if (_disposed || _activeUserId != uid || _isGuestMode) return;
      final snap = event.snapshot;
      final pendingIds = await _getPendingSyncDeviceIds(uid);
      if (_disposed || _activeUserId != uid || _isGuestMode) return;

      if (snap.exists && snap.value != null && snap.value is Map) {
        final previousSelectedId = _units.isNotEmpty ? currentUnit.id : null;
        final devicesMap = snap.value as Map;
        final List<KitchenUnit> loadedUnits = [];
        final Set<String> seenIds = {};

        devicesMap.forEach((key, val) {
          if (val is Map) {
            final id = val['id']?.toString() ?? key.toString();
            final name = val['name']?.toString() ?? 'Unit $id';
            final cat = val['category']?.toString() ?? 'Tabung LPG • Dapur Kios';
            final storedHash = val['pin_hash']?.toString() ??
                (val['pin'] != null
                    ? PinSecurity.hashPin(id, val['pin'].toString())
                    : PinSecurity.hashPin(id, '123456'));
            final userRole = val['user_role']?.toString() ?? 'OWNER';
            final iconKey = val['icon_key']?.toString() ?? 'stove';
            seenIds.add(id);

            // Pertahankan data telemetri & jadwal lokal jika unit sudah ada di memori
            final existingIndex = _units.indexWhere((u) => u.id == id);
            if (existingIndex >= 0) {
              loadedUnits.add(_units[existingIndex].copyWith(
                name: name,
                category: cat,
                pairingPin: storedHash,
                userRole: userRole,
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
                pairingPin: storedHash,
                userRole: userRole,
                iconKey: iconKey,
              ));
            }
          }
        });

        // Pertahankan perangkat lokal yang masih menunggu sinkronisasi ke cloud
        for (final localUnit in _units) {
          if (pendingIds.contains(localUnit.id) && !seenIds.contains(localUnit.id)) {
            loadedUnits.add(localUnit);
            unawaited(_pushDeviceRegistrationToCloud(uid, localUnit));
          }
        }

        _units = loadedUnits;
        if (previousSelectedId != null) {
          final preservedIdx = _units.indexWhere((u) => u.id == previousSelectedId);
          _selectedUnitIndex = preservedIdx >= 0 ? preservedIdx : 0;
        } else if (_selectedUnitIndex >= _units.length) {
          _selectedUnitIndex = 0;
        }
        await _saveCachedUnitsForUser(uid);
        _syncNotificationSubscriptions();
        for (final unit in _units) {
          if (canSyncUnitToCloud(unit)) {
            unawaited(_ensureCloudUnitMembership(uid, unit));
          }
        }
        notifyListeners();
        if (_units.isNotEmpty) {
          _listenToCurrentUnitTelemetry();
        }
      } else {
        // Jangan hapus daftar perangkat lokal jika masih offline atau masih ada pending pair
        if (pendingIds.isNotEmpty) {
          unawaited(_syncPendingUnitsToCloud(uid));
          return;
        }
        bool serverConnected = false;
        try {
          final connSnap = await _firebaseDb!
              .ref('.info/connected')
              .get()
              .timeout(const Duration(seconds: 2));
          serverConnected = connSnap.value == true;
        } catch (_) {}

        if (!serverConnected) {
          return;
        }

        // Pastikan ulang ke server sebelum menyimpulkan akun memang kosong
        try {
          final verifySnap = await devicesRef.get().timeout(const Duration(seconds: 3));
          if (verifySnap.exists && verifySnap.value != null) {
            return;
          }
        } catch (_) {
          return;
        }

        if (_disposed || _activeUserId != uid || _isGuestMode) return;
        _units = [];
        _selectedUnitIndex = 0;
        _clearActiveDeviceStreams(clearData: true);
        await _saveCachedUnitsForUser(uid);
        _syncNotificationSubscriptions();
        for (final unit in _units) {
          if (canSyncUnitToCloud(unit)) {
            unawaited(_ensureCloudUnitMembership(uid, unit));
          }
        }
        notifyListeners();
      }
    }, onError: (err) {
      debugPrint('Error listening to user devices: $err');
    });
  }

  /// Parsing terpusat untuk status keselamatan unit dari payload telemetry Firebase
  static SystemSafetyState parseSafetyState(String? raw) {
    final normalized = (raw ?? 'NORMAL').trim().toUpperCase();
    switch (normalized) {
      case 'WARNING':
        return SystemSafetyState.warning;
      case 'DANGER':
      case 'EMERGENCY':
        return SystemSafetyState.emergency;
      case 'SCHEDULED':
      case 'SCHEDULE_LOCKED':
        return SystemSafetyState.scheduled;
      default:
        return SystemSafetyState.normal;
    }
  }

  void _clearActiveDeviceStreams({bool clearData = false}) {
    _telemetrySubscription?.cancel();
    _telemetrySubscription = null;
    _scheduleSubscription?.cancel();
    _scheduleSubscription = null;
    _logsSubscription?.cancel();
    _logsSubscription = null;
    _authSubscription?.cancel();
    _authSubscription = null;
    _isFirebaseLive = false;
    if (clearData) {
      _incidentLogs.clear();
      _schedules.clear();
      _unitGasHistories.clear();
      _unitGasHistoryStartTimes.clear();
      _loadedGasHistoryUnits.clear();
      _cloudGasHistoryLoadedUnits.clear();
      _gasHistoryLastPrefsSaveAt.clear();
      _gasHistoryLastCloudSaveAt.clear();
      _gasHistoryLastCloudSavedPpm.clear();
      _unitLastHeartbeatAt.clear();
      _unitLastPacketSignature.clear();
      _unitHasLiveTelemetry.clear();
      _activeScheduleLogId.clear();
      _pendingValveCommands.clear();
      _pendingTimerCommands.clear();
      _verifiedCloudMemberships.clear();
      _membershipEnsurers.clear();
      _unitOwnershipMismatch.clear();
    }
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
    if (!PinSecurity.isValidPinFormat(cleanPin)) {
      return 'PIN keamanan harus tepat 6 digit angka.';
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
        pairingPin: PinSecurity.hashPin('U-07', '127127'),
        lastUpdated: DateTime.now(),
        isConnected: true,
        openTime: '06:00',
        closeTime: '22:00',
        iconKey: chosenIcon,
        isBuzzerMuted: false,
        userRole: 'OWNER',
      );

      if (existingIndex >= 0) {
        _units[existingIndex] = demoUnit;
        _selectedUnitIndex = existingIndex;
      } else {
        _units.add(demoUnit);
        _selectedUnitIndex = _units.length - 1;
      }

      // Simpan ke cache lokal HP lebih dulu + sinkronisasi ke Firebase agar tidak hilang saat swipe-away
      if (!_isGuestMode && _activeUserId != null) {
        final uid = _activeUserId!;
        await _markDevicePendingSync(uid, 'U-07', pending: true);
        await _saveCachedUnitsForUser(uid);
        await _pushDeviceRegistrationToCloud(uid, demoUnit);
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
        final matches = unit.pairingPin.length == 64
            ? PinSecurity.verifyPin(
                unitId: cleanId,
                inputPin: cleanPin,
                storedPinHash: unit.pairingPin,
              )
            : unit.pairingPin == cleanPin;
        if (matches) {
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

      // Validasi PIN Keamanan resmi unit dari Cloud (prioritaskan auth/pin_hash SHA-256, fallback auth/pin)
      final storedPinHash = devSnap.child('auth/pin_hash').value?.toString().trim();
      final legacyPlainPin = devSnap.child('auth/pin').value?.toString().trim();
      if (!PinSecurity.verifyPin(
        unitId: cleanId,
        inputPin: cleanPin,
        storedPinHash: storedPinHash,
        legacyPlainPin: legacyPlainPin,
      )) {
        return 'PIN Keamanan salah! Periksa stiker di bawah unit fisik.';
      }

      // Evaluasi kepemilikan & hak akses (PEMILIK vs KARYAWAN)
      final uid = _activeUserId;
      final existingOwnerUid = devSnap.child('auth/owner_uid').value?.toString().trim() ?? '';
      final allowStaffPairing = (devSnap.child('auth/allow_staff_pairing').value as bool?) ?? false;
      final existingMemberRole = (uid != null)
          ? devSnap.child('auth/members/$uid/role').value?.toString().trim().toUpperCase()
          : null;

      String resolvedRole = 'OWNER';
      if (uid != null && existingOwnerUid.isNotEmpty && existingOwnerUid != uid) {
        if (existingMemberRole == 'OWNER') {
          resolvedRole = 'OWNER';
        } else if (existingMemberRole == 'STAFF' || allowStaffPairing) {
          resolvedRole = 'STAFF';
        } else {
          return 'Unit "$cleanId" sudah diklaim oleh Pemilik lain. Minta Pemilik mengaktifkan "Izinkan Akses Karyawan" di menu Keamanan Unit.';
        }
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

      // Tentukan Nama, Kategori & Ikon Perangkat: Staf mengikuti metadata Pemilik di node /info jika tersedia
      final infoSnap = devSnap.child('info');
      final cloudInfoName = infoSnap.child('name').value?.toString().trim() ?? '';
      final cloudInfoCat = infoSnap.child('category').value?.toString().trim() ?? '';
      final cloudInfoIcon = infoSnap.child('icon_key').value?.toString().trim() ?? '';

      final unitNumber = _units.length + 1;
      final defaultName = (customName != null && customName.trim().isNotEmpty)
          ? customName.trim()
          : 'Kompor #$unitNumber ($cleanId)';
      final finalName = (resolvedRole == 'STAFF' && cloudInfoName.isNotEmpty)
          ? cloudInfoName
          : defaultName;
      final finalCategory = (resolvedRole == 'STAFF' && cloudInfoCat.isNotEmpty)
          ? cloudInfoCat
          : 'Tabung LPG • Dapur Utama';
      final finalIcon = (resolvedRole == 'STAFF' && cloudInfoIcon.isNotEmpty)
          ? cloudInfoIcon
          : chosenIcon;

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
      final String rawSafety = telemetrySnap.child('safety_state').value?.toString() ??
          telemetrySnap.child('safety_level').value?.toString() ??
          'NORMAL';
      final SystemSafetyState initialSafety = parseSafetyState(rawSafety);

      final schedSnap = devSnap.child('settings/schedule');
      final String openTime = schedSnap.child('open_time').value?.toString() ?? '06:00';
      final String closeTime = schedSnap.child('close_time').value?.toString() ?? '21:00';
      final bool schedEnabled = (schedSnap.child('enabled').value as bool?) ?? true;
      final int? daysMask = (schedSnap.child('active_days_mask').value as num?)?.toInt();
      final List<String> activeDays = daysMask != null
          ? KitchenUnit.daysFromBitmask(daysMask)
          : const ['Sen', 'Sel', 'Rab', 'Kam', 'Jum'];

      _unitLastHeartbeatAt[cleanId] = DateTime.now();

      final hashedPin = PinSecurity.hashPin(cleanId, cleanPin);

      // Masukkan unit yang terhubung ke state aplikasi dan simpan ke cache lokal segera
      final newUnit = KitchenUnit(
        id: cleanId,
        name: finalName,
        category: finalCategory,
        gasPpm: gasPpm,
        temperature: temp,
        humidity: hum,
        sensorR0: sensorR0,
        mq6Mv: mq6Mv,
        mq6Valid: mq6Valid,
        dhtValid: dhtValid,
        rtcValid: rtcValid,
        valveStatus: vStatus,
        safetyState: initialSafety,
        openTime: openTime,
        closeTime: closeTime,
        activeDays: activeDays,
        scheduleEnabled: schedEnabled,
        isConnected: true,
        lastUpdated: DateTime.now(),
        pairingPin: hashedPin,
        iconKey: finalIcon,
        userRole: resolvedRole,
      );

      final existingIndex = _units.indexWhere((u) => u.id == cleanId);
      if (existingIndex >= 0) {
        _units[existingIndex] = newUnit;
        _selectedUnitIndex = existingIndex;
      } else {
        _units.add(newUnit);
        _selectedUnitIndex = _units.length - 1;
      }

      // 3. Simpan perangkat yang dipairing ke cache lokal HP & akun pengguna di Firebase
      if (_activeUserId != null && !_isGuestMode) {
        final activeUid = _activeUserId!;
        await _markDevicePendingSync(activeUid, cleanId, pending: true);
        await _saveCachedUnitsForUser(activeUid);
        await _pushDeviceRegistrationToCloud(activeUid, newUnit);

        // Catat kepemilikan / peran anggota unit langsung ke sub-node spesifik
        // agar tidak memicu permission-denied pada node induk /auth.
        try {
          if (resolvedRole == 'OWNER' && existingOwnerUid.isEmpty) {
            await _firebaseDb!.ref('devices/$cleanId/auth/owner_uid').set(activeUid);
          }
          await _firebaseDb!.ref('devices/$cleanId/auth/members/$activeUid').set({
            'role': resolvedRole,
            'email': _safeCurrentUserEmail(),
            'name': _safeCurrentUserDisplayName(),
            'granted_at': ServerValue.timestamp,
          });
          if (resolvedRole == 'OWNER' && (storedPinHash == null || storedPinHash.isEmpty)) {
            await _firebaseDb!.ref('devices/$cleanId/auth/pin_hash').set(hashedPin);
          }
          if (resolvedRole == 'OWNER') {
            unawaited(
              _firebaseDb!.ref('devices/$cleanId/info').update({
                'name': finalName,
                'category': finalCategory,
                'icon_key': finalIcon,
              }).catchError((_) {}),
            );
          }
          _verifiedCloudMemberships.add(cleanId);
        } catch (e) {
          debugPrint('Error updating device ownership/members: $e');
        }

        // Sinkronisasi jam HP & zona waktu lokal ke ESP32 (WIB/WITA/WIT/Internasional)
        final now = DateTime.now();
        final currentEpoch = now.millisecondsSinceEpoch ~/ 1000;
        final tzOffsetSec = now.timeZoneOffset.inSeconds;
        unawaited(
          _firebaseDb!.ref('devices/$cleanId/settings/schedule').update({
            'tz_offset_sec': tzOffsetSec,
            'tz_name': now.timeZoneName,
            'sync_rtc_epoch': currentEpoch,
          }).catchError((_) {}),
        );
      }

      if (schedEnabled) {
        final schedModel = ScheduleModel(
          id: 'unit-$cleanId',
          name: 'Jadwal Operasional $finalName',
          openTime: openTime,
          closeTime: closeTime,
          activeDays: activeDays,
          isActive: schedEnabled,
        );
        final sIdx = _schedules.indexWhere((s) => s.id == 'unit-$cleanId');
        if (sIdx >= 0) {
          _schedules[sIdx] = schedModel;
        } else {
          _schedules.insert(0, schedModel);
        }
      }

      showToast(
        'Perangkat Terhubung',
        'Unit $finalName berhasil diverifikasi online dan dipasangkan ke akun Anda.',
        type: 'success',
      );
      _syncNotificationSubscriptions();
      notifyListeners();
      _listenToCurrentUnitTelemetry();
      return null;
    } catch (e) {
      debugPrint('Error pairing device: $e');
      return 'Gagal memverifikasi alat: $e';
    }
  }

  /// Update info perangkat (nama, kategori, ikon) — khusus Pemilik unit
  Future<void> updateUnitInfo(
    int index, {
    required String name,
    String? category,
    String? iconKey,
  }) async {
    if (index < 0 || index >= _units.length) return;
    final unit = _units[index];
    if (!_isGuestMode && unit.isStaff) {
      showToast(
        'Akses Dibatasi',
        'Hanya Pemilik unit yang dapat mengubah nama dan ikon perangkat.',
        type: 'warning',
      );
      return;
    }
    final updatedUnit = unit.copyWith(
      name: name.trim().isNotEmpty ? name.trim() : unit.name,
      category: category ?? unit.category,
      iconKey: iconKey ?? unit.iconKey,
    );
    _units[index] = updatedUnit;

    if (_activeUserId != null && !_isGuestMode) {
      await _saveCachedUnitsForUser(_activeUserId!);
    }

    if (_firebaseDb != null && _activeUserId != null && !_isGuestMode) {
      try {
        await _firebaseDb!.ref('users/$_activeUserId/devices/${unit.id}').update({
          'name': updatedUnit.name,
          'category': updatedUnit.category,
          'icon_key': updatedUnit.iconKey,
        });
        if (unit.id != 'U-07') {
          await _firebaseDb!.ref('devices/${unit.id}/info').update({
            'name': updatedUnit.name,
            'category': updatedUnit.category,
            'icon_key': updatedUnit.iconKey,
          });
        }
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
  Future<void> unpairUnit(int index, {bool silent = false}) async {
    if (index < 0 || index >= _units.length) return;
    final previousActiveId = currentUnit.id;
    final unit = _units[index];
    final unitName = unit.name;

    if (_firebaseDb != null && _activeUserId != null) {
      try {
        await _firebaseDb!.ref('users/$_activeUserId/devices/${unit.id}').remove();
        await _firebaseDb!.ref('users/$_activeUserId/gas_history/${unit.id}').remove();
        await _firebaseDb!.ref('devices/${unit.id}/auth/members/$_activeUserId').remove();
        if (unit.isOwner) {
          final ownerSnap = await _firebaseDb!.ref('devices/${unit.id}/auth/owner_uid').get();
          if (ownerSnap.value?.toString().trim() == _activeUserId) {
            await _firebaseDb!.ref('devices/${unit.id}/auth').update({
              'owner_uid': null,
              'allow_staff_pairing': false,
            });
          }
        }
      } catch (e) {
        debugPrint('Error removing device in Firebase: $e');
      }
    }

    _units.removeAt(index);
    _unitGasHistories.remove(unit.id);
    _unitGasHistoryStartTimes.remove(unit.id);
    _loadedGasHistoryUnits.remove(unit.id);
    _cloudGasHistoryLoadedUnits.remove(unit.id);
    _gasHistoryLastPrefsSaveAt.remove(unit.id);
    _gasHistoryLastCloudSaveAt.remove(unit.id);
    _gasHistoryLastCloudSavedPpm.remove(unit.id);
    _unitLastHeartbeatAt.remove(unit.id);
    _unitLastPacketSignature.remove(unit.id);
    _unitHasLiveTelemetry.remove(unit.id);
    _activeScheduleLogId.remove(unit.id);
    _pendingValveCommands.remove(unit.id);
    _pendingTimerCommands.remove(unit.id);
    _verifiedCloudMemberships.remove(unit.id);
    _schedules.removeWhere((s) => s.id == 'unit-${unit.id}');

    if (_units.isEmpty) {
      _selectedUnitIndex = 0;
      _clearActiveDeviceStreams(clearData: true);
    } else {
      if (_selectedUnitIndex >= _units.length) {
        _selectedUnitIndex = max(0, _units.length - 1);
      }
      if (unit.id == previousActiveId || currentUnit.id != previousActiveId) {
        _listenToCurrentUnitTelemetry();
      }
    }

    if (_activeUserId != null && !_isGuestMode) {
      await _markDevicePendingSync(_activeUserId!, unit.id, pending: false);
      await _saveCachedUnitsForUser(_activeUserId!);
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('$_prefGasHistoryPrefix${_activeUserId!}_${unit.id}');
      } catch (_) {}
      if (_enableNotifications) {
        unawaited(
          NotificationService.instance.unregisterDeviceSubscription(
            uid: _activeUserId,
            unitId: unit.id,
            firebaseDb: _firebaseDb,
          ),
        );
      }
    }

    if (!silent) {
      showToast(
        'Perangkat Dihapus',
        'Unit "$unitName" telah diputuskan dari akun Anda.',
        type: 'info',
      );
    }
    _syncNotificationSubscriptions();
    notifyListeners();
  }

  /// Bersihkan seluruh tautan perangkat, keanggotaan unit, notifikasi, dan cache lokal
  /// milik pengguna tepat sebelum akun Firebase Authentication dihapus permanen.
  Future<void> cleanupUserDataBeforeAccountDelete(String uid) async {
    if (uid.trim().isEmpty) return;

    final unitIds = <String>{
      for (final u in _units)
        if (u.id != '-' && u.id != 'U-07') u.id,
    };
    final ownerUnitIds = <String>{
      for (final u in _units)
        if (u.id != '-' && u.id != 'U-07' && u.isOwner) u.id,
    };

    if (_firebaseDb != null) {
      try {
        final userDevicesSnap = await _firebaseDb!
            .ref('users/$uid/devices')
            .get()
            .timeout(const Duration(seconds: 3));
        if (userDevicesSnap.exists && userDevicesSnap.value is Map) {
          final devMap = userDevicesSnap.value as Map;
          for (final entry in devMap.entries) {
            final devId = entry.key.toString().trim();
            if (devId.isEmpty || devId == '-' || devId == 'U-07') continue;
            unitIds.add(devId);
            if (entry.value is Map &&
                (entry.value['user_role']?.toString().toUpperCase() == 'OWNER')) {
              ownerUnitIds.add(devId);
            }
          }
        }
      } catch (_) {}

      for (final unitId in unitIds) {
        if (_enableNotifications) {
          try {
            await NotificationService.instance.unregisterDeviceSubscription(
              uid: uid,
              unitId: unitId,
              firebaseDb: _firebaseDb,
            );
          } catch (_) {}
        }
        try {
          await _firebaseDb!.ref('devices/$unitId/auth/members/$uid').remove();
        } catch (_) {}
        if (ownerUnitIds.contains(unitId)) {
          try {
            final ownerSnap = await _firebaseDb!
                .ref('devices/$unitId/auth/owner_uid')
                .get()
                .timeout(const Duration(seconds: 3));
            if (ownerSnap.value?.toString().trim() == uid) {
              await _firebaseDb!.ref('devices/$unitId/auth').update({
                'owner_uid': null,
                'allow_staff_pairing': false,
              });
            }
          } catch (_) {}
        }
      }
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('$_prefCachedDevicesPrefix$uid');
      await prefs.remove('$_prefPendingDevicesPrefix$uid');
      await prefs.remove('$_prefSelectedUnitPrefix$uid');
      final historyPrefix = '$_prefGasHistoryPrefix${uid}_';
      for (final key in prefs.getKeys().toList()) {
        if (key.startsWith(historyPrefix)) {
          await prefs.remove(key);
        }
      }
    } catch (_) {}

    _userDevicesSubscription?.cancel();
    _userDevicesSubscription = null;
    _userDevicesInitStartedForUid = null;
    _activeUserId = null;
    _units = [];
    _selectedUnitIndex = 0;
    _clearActiveDeviceStreams(clearData: true);
    notifyListeners();
  }

  String _safeCurrentUserEmail() {
    try {
      return FirebaseAuth.instance.currentUser?.email ?? '';
    } catch (_) {
      return '';
    }
  }

  String _safeCurrentUserDisplayName() {
    try {
      return FirebaseAuth.instance.currentUser?.displayName ?? '';
    } catch (_) {
      return '';
    }
  }

  /// Evaluasi aturan akses kepemilikan unit secara deterministik (Pemilik vs Karyawan)
  static ({bool allowed, String role, String? errorMessage}) evaluateUnitAccess({
    required String? requesterUid,
    required String? existingOwnerUid,
    required bool allowStaffPairing,
    String? existingMemberRole,
    required String unitId,
  }) {
    final owner = existingOwnerUid?.trim() ?? '';
    final uid = requesterUid?.trim() ?? '';
    final memberRole = existingMemberRole?.trim().toUpperCase() ?? '';
    if (owner.isEmpty || owner == uid || memberRole == 'OWNER') {
      return (allowed: true, role: 'OWNER', errorMessage: null);
    }
    if (memberRole == 'STAFF' || allowStaffPairing) {
      return (allowed: true, role: 'STAFF', errorMessage: null);
    }
    return (
      allowed: false,
      role: 'STAFF',
      errorMessage:
          'Unit "$unitId" sudah diklaim oleh Pemilik lain. Minta Pemilik mengaktifkan "Izinkan Akses Karyawan" di menu Keamanan Unit.',
    );
  }

  /// Evaluasi aturan transfer kepemilikan unit secara deterministik
  static ({bool allowed, String? errorMessage}) evaluateOwnershipTransfer({
    required String? currentUid,
    required String? cloudOwnerUid,
    required String targetUid,
    required bool targetIsMember,
  }) {
    final uid = currentUid?.trim() ?? '';
    final owner = cloudOwnerUid?.trim() ?? '';
    final target = targetUid.trim();
    if (uid.isEmpty || (owner.isNotEmpty && owner != uid)) {
      return (
        allowed: false,
        errorMessage: 'Hanya Pemilik terdaftar di Cloud yang dapat memindahkan kepemilikan unit.',
      );
    }
    if (target.isEmpty || target == uid) {
      return (
        allowed: false,
        errorMessage: 'Pilih akun karyawan lain untuk dijadikan Pemilik baru.',
      );
    }
    if (!targetIsMember) {
      return (
        allowed: false,
        errorMessage: 'Akun tujuan harus sudah terdaftar sebagai anggota unit ini.',
      );
    }
    return (allowed: true, errorMessage: null);
  }

  String? get activeUserId => _activeUserId;

  bool hasOwnershipMismatch(String unitId) => _unitOwnershipMismatch[unitId] ?? false;

  /// Inspeksi status akses Cloud aktual pada `devices/<unitId>/auth` dan sinkronkan role lokal.
  Future<UnitCloudAccessStatus> inspectUnitCloudAccess(int unitIndex) async {
    if (unitIndex < 0 || unitIndex >= _units.length) {
      return const UnitCloudAccessStatus(errorMessage: 'Unit tidak ditemukan.');
    }
    final unit = _units[unitIndex];
    if (_firebaseDb == null || _isGuestMode || unit.id == 'U-07') {
      return UnitCloudAccessStatus(
        cloudOwnerUid: _activeUserId,
        currentUid: _activeUserId,
        allowStaffPairing: false,
        members: const [],
      );
    }

    try {
      final snap = await _firebaseDb!
          .ref('devices/${unit.id}/auth')
          .get()
          .timeout(const Duration(seconds: 4));
      final ownerUid = snap.child('owner_uid').value?.toString().trim() ?? '';
      final allowStaff = (snap.child('allow_staff_pairing').value as bool?) ?? false;
      final members = _parseMembersFromSnapshot(snap.child('members'));
      String? ownerEmail;
      for (final m in members) {
        if (m['uid'] == ownerUid && (m['email'] as String).isNotEmpty) {
          ownerEmail = m['email'] as String;
          break;
        }
      }

      final uid = _activeUserId ?? '';
      String? syncedRole;
      bool mismatch = false;
      if (ownerUid.isNotEmpty) {
        if (ownerUid == uid) {
          syncedRole = 'OWNER';
        } else {
          final selfMember = members.where((m) => m['uid'] == uid).toList();
          if (selfMember.isNotEmpty) {
            syncedRole = (selfMember.first['role'] as String).toUpperCase();
          } else if (unit.isOwner) {
            mismatch = true;
          }
        }
      }

      if (syncedRole != null && syncedRole != unit.userRole) {
        _units[unitIndex] = unit.copyWith(userRole: syncedRole);
        if (uid.isNotEmpty) {
          unawaited(_saveCachedUnitsForUser(uid));
          unawaited(
            _firebaseDb!.ref('users/$uid/devices/${unit.id}/user_role').set(syncedRole).catchError((_) {}),
          );
        }
        notifyListeners();
      }
      _unitOwnershipMismatch[unit.id] = mismatch;
      if (mismatch) notifyListeners();

      return UnitCloudAccessStatus(
        cloudOwnerUid: ownerUid.isEmpty ? null : ownerUid,
        cloudOwnerEmail: ownerEmail,
        currentUid: uid.isEmpty ? null : uid,
        allowStaffPairing: allowStaff,
        members: members,
        hasOwnerMismatch: mismatch,
        hasNoOwner: ownerUid.isEmpty,
      );
    } catch (e) {
      return UnitCloudAccessStatus(
        currentUid: _activeUserId,
        errorMessage: 'Gagal memeriksa akses Cloud: $e',
      );
    }
  }

  List<Map<String, dynamic>> _parseMembersFromSnapshot(DataSnapshot membersSnap) {
    if (!membersSnap.exists || membersSnap.value == null || membersSnap.value is! Map) {
      return const [];
    }
    final rawMap = membersSnap.value as Map;
    final list = <Map<String, dynamic>>[];
    rawMap.forEach((uidKey, val) {
      if (val is Map) {
        list.add({
          'uid': uidKey.toString(),
          'role': val['role']?.toString().toUpperCase() ?? 'STAFF',
          'email': val['email']?.toString() ?? '',
          'name': val['name']?.toString() ?? '',
        });
      }
    });
    list.sort((a, b) => (a['role'] == 'OWNER' ? 0 : 1).compareTo(b['role'] == 'OWNER' ? 0 : 1));
    return list;
  }

  /// Pindahkan kepemilikan unit (`OWNER`) kepada anggota Karyawan yang sudah terhubung
  Future<String?> transferUnitOwnership({
    required String unitId,
    required String targetUid,
  }) async {
    if (_firebaseDb == null || _isGuestMode || unitId == 'U-07') {
      return 'Transfer kepemilikan tidak tersedia di mode offline/tamu.';
    }
    final unitIdx = _units.indexWhere((u) => u.id == unitId);
    if (unitIdx < 0) return 'Unit tidak ditemukan.';
    final unit = _units[unitIdx];
    final currentUid = _activeUserId;
    if (currentUid == null || currentUid.isEmpty) {
      return 'Sesi pengguna tidak aktif.';
    }

    try {
      final authRef = _firebaseDb!.ref('devices/$unitId/auth');
      final authSnap = await authRef.get().timeout(const Duration(seconds: 4));
      final cloudOwner = authSnap.child('owner_uid').value?.toString().trim();
      final targetMemberExists = authSnap.child('members/$targetUid').exists;
      final eval = evaluateOwnershipTransfer(
        currentUid: currentUid,
        cloudOwnerUid: cloudOwner,
        targetUid: targetUid,
        targetIsMember: targetMemberExists,
      );
      if (!eval.allowed) {
        return eval.errorMessage;
      }

      // Perbarui role target & pemilik lama SEBELUM memindahkan owner_uid agar Rules mengizinkan ketiga penulisan
      await authRef.child('members/$targetUid/role').set('OWNER');
      if (authSnap.child('members/$currentUid').exists) {
        await authRef.child('members/$currentUid/role').set('STAFF');
      } else {
        await authRef.child('members/$currentUid').set({
          'role': 'STAFF',
          'email': _safeCurrentUserEmail(),
          'name': _safeCurrentUserDisplayName(),
          'granted_at': ServerValue.timestamp,
        });
      }
      await authRef.child('owner_uid').set(targetUid);

      _units[unitIdx] = unit.copyWith(userRole: 'STAFF');
      await _saveCachedUnitsForUser(currentUid);
      unawaited(
        _firebaseDb!.ref('users/$currentUid/devices/$unitId/user_role').set('STAFF').catchError((_) {}),
      );

      showToast(
        'Kepemilikan Dipindahkan',
        'Peran Pemilik unit $unitId telah dialihkan ke anggota terpilih. Anda kini berperan sebagai Karyawan.',
        type: 'info',
      );
      notifyListeners();
      return null;
    } catch (e) {
      final msg = e.toString();
      if (msg.contains('permission-denied')) {
        return 'Ditolak Firebase (permission-denied): UID login sekarang ($currentUid) tidak cocok dengan owner_uid pada unit $unitId.';
      }
      return 'Gagal memindahkan kepemilikan: $e';
    }
  }

  Future<bool> getAllowStaffPairing(String unitId) async {
    if (_firebaseDb == null || _isGuestMode || unitId == 'U-07') return false;
    try {
      final snap = await _firebaseDb!.ref('devices/$unitId/auth/allow_staff_pairing').get();
      return (snap.value as bool?) ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<String?> setAllowStaffPairing(int unitIndex, bool allowed) async {
    if (unitIndex < 0 || unitIndex >= _units.length) return 'Unit tidak ditemukan.';
    final unit = _units[unitIndex];
    if (!_isGuestMode && unit.isStaff) {
      return 'Hanya Pemilik unit yang dapat mengatur akses karyawan.';
    }
    if (_firebaseDb == null || _isGuestMode || unit.id == 'U-07') {
      return null;
    }
    try {
      await _firebaseDb!.ref('devices/${unit.id}/auth/allow_staff_pairing').set(allowed);
      showToast(
        allowed ? 'Akses Karyawan Diaktifkan' : 'Akses Karyawan Ditutup',
        allowed
            ? 'Karyawan sekarang dapat memindai/pairing unit ${unit.id} sebagai Staf.'
            : 'Pairing akun baru untuk unit ${unit.id} kini dikunci khusus Pemilik.',
        type: 'info',
      );
      return null;
    } catch (e) {
      final msg = e.toString();
      if (msg.contains('permission-denied')) {
        return 'Ditolak Firebase (permission-denied): Akun saat ini bukan owner_uid unit ${unit.id} di server atau Firebase Rules belum di-Publish.';
      }
      return 'Gagal mengubah izin staf: $e';
    }
  }

  Future<List<Map<String, dynamic>>> fetchUnitMembers(String unitId) async {
    if (_firebaseDb == null || _isGuestMode || unitId == 'U-07') return const [];
    try {
      final snap = await _firebaseDb!.ref('devices/$unitId/auth/members').get();
      return _parseMembersFromSnapshot(snap);
    } catch (_) {
      return const [];
    }
  }

  Future<String?> revokeUnitMember({
    required String unitId,
    required String targetUid,
  }) async {
    if (_firebaseDb == null || _isGuestMode) return 'Mode offline/tamu.';
    final unitIdx = _units.indexWhere((u) => u.id == unitId);
    if (unitIdx < 0 || _units[unitIdx].isStaff) {
      return 'Hanya Pemilik yang dapat mencabut akses anggota.';
    }
    if (targetUid == _activeUserId) {
      return 'Tidak dapat mencabut akun Pemilik sendiri.';
    }
    try {
      await _firebaseDb!.ref('devices/$unitId/auth/members/$targetUid').remove();
      showToast(
        'Akses Anggota Dicabut',
        'Akun karyawan berhasil dihapus dari unit $unitId.',
        type: 'info',
      );
      return null;
    } catch (e) {
      return 'Gagal mencabut akses: $e';
    }
  }


  // Telemetri Riwayat Gas Jangka Panjang per Unit (Lokal SharedPreferences + Firebase RTDB)
  final Map<String, List<double>> _unitGasHistories = {};
  final Map<String, DateTime> _unitGasHistoryStartTimes = {};
  final Set<String> _loadedGasHistoryUnits = {};
  final Set<String> _cloudGasHistoryLoadedUnits = {};
  final Map<String, DateTime> _gasHistoryLastPrefsSaveAt = {};
  final Map<String, DateTime> _gasHistoryLastCloudSaveAt = {};
  final Map<String, double> _gasHistoryLastCloudSavedPpm = {};
  static const List<double> _demoSeedHistory = [85, 86, 85, 87, 86, 85, 88, 86, 85, 86];

  List<double> get gasHistory {
    if (!hasDevices) return const [];
    final unit = currentUnit;
    final list = _unitGasHistories[unit.id];
    if (list != null) return List.unmodifiable(list);
    if (_isGuestMode || unit.id == 'U-07') {
      return List.unmodifiable(_demoSeedHistory);
    }
    return const [];
  }

  DateTime? get gasHistoryStartTime {
    if (!hasDevices) return null;
    return _unitGasHistoryStartTimes[currentUnit.id];
  }

  @visibleForTesting
  Future<void> loadGasHistoryForUnitForTest(String unitId) =>
      _loadPersistedGasHistoryForUnit(unitId);

  @visibleForTesting
  Future<void> flushGasHistoryForTest(String unitId) async {
    final uid = _activeUserId;
    if (uid == null || uid.isEmpty || _isGuestMode) return;
    await _persistGasHistoryToPrefs(uid, unitId);
  }

  Future<void> _loadPersistedGasHistoryForUnit(String unitId) async {
    final uid = _activeUserId;
    if (uid == null || uid.isEmpty || _isGuestMode || unitId == '-' || unitId == 'U-07') {
      return;
    }

    if (!_loadedGasHistoryUnits.contains(unitId)) {
      _loadedGasHistoryUnits.add(unitId);
      try {
        final prefs = await SharedPreferences.getInstance();
        if (_disposed || _activeUserId != uid || _isGuestMode) return;
        final raw = prefs.getString('$_prefGasHistoryPrefix${uid}_$unitId');
        if (raw != null && raw.isNotEmpty) {
          final parsed = _parseStoredGasHistory(jsonDecode(raw));
          if (parsed.points.isNotEmpty) {
            _mergeRestoredGasHistory(unitId, parsed.points, parsed.startedAt);
            notifyListeners();
          }
        }
      } catch (e) {
        debugPrint('Error loading cached gas history ($unitId): $e');
      }
    }

    if (_firebaseDb != null && !_cloudGasHistoryLoadedUnits.contains(unitId)) {
      _cloudGasHistoryLoadedUnits.add(unitId);
      try {
        final snap = await _firebaseDb!
            .ref('users/$uid/gas_history/$unitId')
            .get()
            .timeout(const Duration(seconds: 4));
        if (_disposed || _activeUserId != uid || _isGuestMode) return;
        if (snap.exists && snap.value != null) {
          final parsed = _parseStoredGasHistory(snap.value);
          if (parsed.points.isNotEmpty) {
            final localLen = _unitGasHistories[unitId]?.length ?? 0;
            if (localLen == 0 || parsed.points.length > localLen) {
              _mergeRestoredGasHistory(
                unitId,
                parsed.points,
                parsed.startedAt,
                preferRestoredBaseline: true,
              );
              unawaited(_persistGasHistoryToPrefs(uid, unitId));
              notifyListeners();
            }
          }
        }
      } catch (e) {
        debugPrint('Error fetching cloud gas history ($unitId): $e');
      }
    }
  }

  ({List<double> points, DateTime? startedAt}) _parseStoredGasHistory(dynamic raw) {
    if (raw is List) {
      final pts = raw
          .map((e) => (e as num?)?.toDouble())
          .whereType<double>()
          .map((v) => double.parse(v.toStringAsFixed(1)))
          .toList();
      if (pts.length > maxGasHistoryPoints) {
        pts.removeRange(0, pts.length - maxGasHistoryPoints);
      }
      return (points: pts, startedAt: null);
    }
    if (raw is Map) {
      final rawPts = raw['points'];
      final pts = rawPts is List
          ? rawPts
              .map((e) => (e as num?)?.toDouble())
              .whereType<double>()
              .map((v) => double.parse(v.toStringAsFixed(1)))
              .toList()
          : <double>[];
      if (pts.length > maxGasHistoryPoints) {
        pts.removeRange(0, pts.length - maxGasHistoryPoints);
      }
      final startedMs = (raw['started_at'] as num?)?.toInt();
      final startedAt = startedMs != null && startedMs > 0
          ? DateTime.fromMillisecondsSinceEpoch(startedMs)
          : null;
      return (points: pts, startedAt: startedAt);
    }
    return (points: <double>[], startedAt: null);
  }

  void _mergeRestoredGasHistory(
    String unitId,
    List<double> restored,
    DateTime? startedAt, {
    bool preferRestoredBaseline = false,
  }) {
    if (restored.isEmpty) return;
    final current = _unitGasHistories[unitId];
    final combined = <double>[];
    if (current == null || current.isEmpty) {
      combined.addAll(restored);
    } else if (preferRestoredBaseline) {
      combined.addAll(restored);
      // Pertahankan sampel terbaru in-memory yang belum masuk baseline jika seri berbeda
      if (current.length <= 5) {
        combined.addAll(current);
      }
    } else {
      combined.addAll(restored);
      combined.addAll(current);
    }
    if (combined.length > maxGasHistoryPoints) {
      combined.removeRange(0, combined.length - maxGasHistoryPoints);
    }
    _unitGasHistories[unitId] = combined;
    if (startedAt != null) {
      final existingStart = _unitGasHistoryStartTimes[unitId];
      if (existingStart == null || startedAt.isBefore(existingStart)) {
        _unitGasHistoryStartTimes[unitId] = startedAt;
      }
    } else {
      _unitGasHistoryStartTimes.putIfAbsent(unitId, () => DateTime.now());
    }
  }

  Future<void> _persistGasHistoryToPrefs(String uid, String unitId) async {
    final list = _unitGasHistories[unitId];
    if (list == null || list.isEmpty) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        '$_prefGasHistoryPrefix${uid}_$unitId',
        jsonEncode({
          'points': list,
          'started_at': (_unitGasHistoryStartTimes[unitId] ?? DateTime.now()).millisecondsSinceEpoch,
        }),
      );
    } catch (e) {
      debugPrint('Error persisting gas history ($unitId): $e');
    }
  }

  Future<void> _persistGasHistoryToCloud(String uid, String unitId, double latestPpm) async {
    if (_firebaseDb == null || _isGuestMode || uid.isEmpty || unitId == '-' || unitId == 'U-07') {
      return;
    }
    final list = _unitGasHistories[unitId];
    if (list == null || list.isEmpty) return;
    try {
      await _firebaseDb!.ref('users/$uid/gas_history/$unitId').set({
        'points': List<double>.from(list),
        'started_at': (_unitGasHistoryStartTimes[unitId] ?? DateTime.now()).millisecondsSinceEpoch,
        'updated_at': ServerValue.timestamp,
      });
      _gasHistoryLastCloudSaveAt[unitId] = DateTime.now();
      _gasHistoryLastCloudSavedPpm[unitId] = latestPpm;
    } catch (e) {
      debugPrint('Error syncing gas history to cloud ($unitId): $e');
    }
  }

  void _appendGasHistory(String unitId, double ppm) {
    final rounded = double.parse(ppm.toStringAsFixed(1));
    final list = _unitGasHistories.putIfAbsent(
      unitId,
      () => (_isGuestMode || unitId == 'U-07') ? List<double>.from(_demoSeedHistory) : <double>[],
    );
    _unitGasHistoryStartTimes.putIfAbsent(unitId, () => DateTime.now());
    list.add(rounded);
    while (list.length > maxGasHistoryPoints) {
      list.removeAt(0);
    }

    final uid = _activeUserId;
    if (uid != null && uid.isNotEmpty && !_isGuestMode && unitId != '-' && unitId != 'U-07') {
      final now = DateTime.now();
      final lastPrefsAt = _gasHistoryLastPrefsSaveAt[unitId];
      if (lastPrefsAt == null ||
          now.difference(lastPrefsAt) >= const Duration(seconds: 4) ||
          list.length <= 3 ||
          list.length % 10 == 0) {
        _gasHistoryLastPrefsSaveAt[unitId] = now;
        unawaited(_persistGasHistoryToPrefs(uid, unitId));
      }

      if (_firebaseDb != null) {
        final lastCloudAt = _gasHistoryLastCloudSaveAt[unitId];
        final lastCloudPpm = _gasHistoryLastCloudSavedPpm[unitId];
        final significantChange =
            lastCloudPpm == null || (rounded - lastCloudPpm).abs() >= 15.0;
        if (lastCloudAt == null ||
            significantChange ||
            now.difference(lastCloudAt) >= const Duration(seconds: 30)) {
          _gasHistoryLastCloudSaveAt[unitId] = now;
          _gasHistoryLastCloudSavedPpm[unitId] = rounded;
          unawaited(_persistGasHistoryToCloud(uid, unitId, rounded));
        }
      }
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
  StreamSubscription<DatabaseEvent>? _authSubscription;
  final Map<String, DateTime> _unitLastHeartbeatAt = {};
  final Map<String, String> _unitLastPacketSignature = {};
  final Set<String> _unitHasLiveTelemetry = {};
  final Map<String, DateTime> _lastAppValveActionAt = {};
  final Map<String, String> _activeScheduleLogId = {};
  final Map<String, _PendingValveCommand> _pendingValveCommands = {};
  final Map<String, _PendingTimerCommand> _pendingTimerCommands = {};
  final Set<String> _verifiedCloudMemberships = {};
  final Map<String, Future<bool>> _membershipEnsurers = {};
  final Map<String, bool> _unitOwnershipMismatch = {};
  static const Duration _pendingCommandHoldWindow = Duration(seconds: 6);
  int _commandSeq = 0;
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
  late final bool _enableNotifications;
  bool get isDiagnosticRunning => _isDiagnosticRunning;
  bool get isDiagnosticSuccess => _isDiagnosticSuccess;

  SigasService({bool enableFirebase = true, bool? enableNotifications}) {
    _enableNotifications = enableNotifications ?? enableFirebase;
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
    _authSubscription?.cancel();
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
        try {
          _firebaseDb!.setPersistenceEnabled(true);
          _firebaseDb!.setPersistenceCacheSizeBytes(10 * 1024 * 1024);
        } catch (e) {
          debugPrint('Firebase RTDB persistence note: $e');
        }
        _listenToCurrentUnitTelemetry();
      }
    } catch (e) {
      debugPrint('Firebase RTDB initialization error: $e');
    }
  }

  bool _hasRecentHardwareCloudLog(IncidentType type, {Duration window = const Duration(seconds: 8)}) {
    final now = DateTime.now();
    for (final log in _incidentLogs.take(5)) {
      if (log.id.startsWith('hw-') &&
          log.type == type &&
          now.difference(log.timestamp).abs() <= window) {
        return true;
      }
    }
    return false;
  }

  /// Pastikan kepemilikan / keanggotaan akun pada node `devices/<id>/auth` sudah terdaftar
  /// sehingga penulisan perintah kendali ke `devices/<id>/commands` diizinkan Firebase Rules.
  Future<bool> _ensureCloudUnitMembership(String uid, KitchenUnit unit) async {
    if (_firebaseDb == null || _isGuestMode || uid.isEmpty || unit.id == 'U-07' || unit.id == '-') {
      return false;
    }
    if (_verifiedCloudMemberships.contains(unit.id)) return true;

    final existing = _membershipEnsurers[unit.id];
    if (existing != null) return existing;

    final future = () async {
      try {
        final authRef = _firebaseDb!.ref('devices/${unit.id}/auth');
        final authSnap = await authRef.get().timeout(const Duration(seconds: 4));
        final ownerUid = authSnap.child('owner_uid').value?.toString().trim() ?? '';
        final memberSnap = authSnap.child('members/$uid');
        final allowStaff = (authSnap.child('allow_staff_pairing').value as bool?) ?? false;

        if (ownerUid.isEmpty) {
          if (unit.userRole.toUpperCase() == 'STAFF') return false;
          await authRef.update({
            'owner_uid': uid,
            'members/$uid': {
              'role': 'OWNER',
              'email': _safeCurrentUserEmail(),
              'name': _safeCurrentUserDisplayName(),
              'granted_at': ServerValue.timestamp,
            },
          });
          if (!authSnap.child('pin_hash').exists) {
            final hash = unit.pairingPin.length == 64
                ? unit.pairingPin
                : PinSecurity.hashPin(unit.id, unit.pairingPin);
            await authRef.child('pin_hash').set(hash);
          }
          _verifiedCloudMemberships.add(unit.id);
          return true;
        }

        if (ownerUid == uid) {
          if (!memberSnap.exists || memberSnap.child('role').value?.toString() != 'OWNER') {
            await authRef.child('members/$uid').set({
              'role': 'OWNER',
              'email': _safeCurrentUserEmail(),
              'name': _safeCurrentUserDisplayName(),
              'granted_at': ServerValue.timestamp,
            });
          }
          _unitOwnershipMismatch[unit.id] = false;
          _verifiedCloudMemberships.add(unit.id);
          return true;
        }

        if (memberSnap.exists) {
          _unitOwnershipMismatch[unit.id] = false;
          _verifiedCloudMemberships.add(unit.id);
          return true;
        }

        if (allowStaff) {
          await authRef.child('members/$uid').set({
            'role': 'STAFF',
            'email': _safeCurrentUserEmail(),
            'name': _safeCurrentUserDisplayName(),
            'granted_at': ServerValue.timestamp,
          });
          _unitOwnershipMismatch[unit.id] = false;
          _verifiedCloudMemberships.add(unit.id);
          return true;
        }

        _unitOwnershipMismatch[unit.id] = true;
        return false;
      } catch (e) {
        debugPrint('Error ensuring membership for ${unit.id}: $e');
        return false;
      } finally {
        _membershipEnsurers.remove(unit.id);
      }
    }();

    _membershipEnsurers[unit.id] = future;
    return future;
  }

  /// Kirim perintah ke `devices/<id>/commands` dengan pemulihan otomatis hak akses & rollback aman jika gagal.
  Future<void> _sendUnitCommand(
    KitchenUnit unit,
    Map<String, dynamic> payload, {
    required int commandSeq,
    VoidCallback? onFailureRevert,
  }) async {
    if (!canSyncUnitToCloud(unit)) return;
    final uid = _activeUserId;
    final cmdRef = _firebaseDb!.ref('devices/${unit.id}/commands');

    Future<void> attemptWrite() async {
      if (uid != null && !_verifiedCloudMemberships.contains(unit.id)) {
        await _ensureCloudUnitMembership(uid, unit);
      }
      await cmdRef.update(payload).timeout(const Duration(seconds: 6));
    }

    try {
      await attemptWrite();
      return;
    } catch (e) {
      Object lastErr = e;
      debugPrint('Firebase command dispatch attempt 1 failed (${unit.id}): $e');
      if (uid != null) {
        _verifiedCloudMemberships.remove(unit.id);
        final healed = await _ensureCloudUnitMembership(uid, unit);
        if (healed) {
          try {
            await cmdRef.update(payload).timeout(const Duration(seconds: 6));
            return;
          } catch (retryErr) {
            lastErr = retryErr;
            debugPrint('Firebase command retry failed (${unit.id}): $retryErr');
          }
        }
      }
      if (!_disposed) {
        onFailureRevert?.call();
        final isPermission = lastErr.toString().contains('permission-denied') ||
            (_unitOwnershipMismatch[unit.id] ?? false);
        showToast(
          'Gagal Mengirim Perintah',
          isPermission
              ? 'Akses kendali unit ${unit.id} ditolak Firebase (permission-denied). Cek Pemilik/UID di Kelola Perangkat -> Perisai atau pastikan Firebase Rules terbaru sudah di-Publish.'
              : 'Perintah ke unit ${unit.id} gagal terkirim. Pastikan alat menyala & koneksi internet stabil.',
          type: 'danger',
        );
        notifyListeners();
      }
    }
  }

  void _listenToCurrentUnitTelemetry() {
    _clearActiveDeviceStreams();
    if (_units.isEmpty) return;

    final unitId = currentUnit.id;
    if (unitId == '-' || unitId == 'U-07' || _isGuestMode) {
      _isFirebaseLive = false;
      notifyListeners();
      return;
    }

    if (_activeUserId != null && !_isGuestMode) {
      unawaited(_loadPersistedGasHistoryForUnit(unitId));
    }

    if (_firebaseDb == null) return;

    if (_activeUserId != null && !_verifiedCloudMemberships.contains(unitId)) {
      unawaited(_ensureCloudUnitMembership(_activeUserId!, currentUnit));
    }

    _listenToCurrentUnitAuth(unitId);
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
        _applyIncomingTelemetryData(unitId, data);
      } catch (e) {
        debugPrint('Error parsing telemetry from Firebase: $e');
      }
    }, onError: (err) {
      debugPrint('Telemetry stream error: $err');
      _isFirebaseLive = false;
    });
  }

  @visibleForTesting
  void setUnitsForTest(List<KitchenUnit> units, {int selectedIndex = 0}) {
    _units = List<KitchenUnit>.from(units);
    _selectedUnitIndex = units.isEmpty ? 0 : selectedIndex.clamp(0, units.length - 1);
    _pendingValveCommands.clear();
    _pendingTimerCommands.clear();
    notifyListeners();
  }

  @visibleForTesting
  void applyTelemetryPayloadForTest(String unitId, Map<String, dynamic> data) {
    _applyIncomingTelemetryData(unitId, data, skipFreshnessCheck: true);
  }

  void _applyIncomingTelemetryData(
    String unitId,
    Map<String, dynamic> data, {
    bool skipFreshnessCheck = false,
  }) {
    if (_units.isEmpty || currentUnit.id != unitId) return;

    final now = DateTime.now();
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
    if (skipFreshnessCheck) {
      _unitLastPacketSignature[unitId] = sig;
      if (isOnlineFlag) {
        _unitLastHeartbeatAt[unitId] = now;
      }
      actuallyOnline = isOnlineFlag;
    } else if (prevSig == null) {
      _unitLastPacketSignature[unitId] = sig;
      if (serverTsMs != null) {
        actuallyOnline = isOnlineFlag && isTelemetryTimestampFresh(serverTsMs, maxAge: const Duration(seconds: 25));
        if (actuallyOnline) {
          _unitLastHeartbeatAt[unitId] = now;
        }
      } else if (isOnlineFlag) {
        // Kompatibilitas firmware sebelum ada server_ts: beri tenggang 12s untuk heartbeat berikutnya
        _unitLastHeartbeatAt[unitId] = now;
      }
    } else if (prevSig != sig) {
      _unitLastPacketSignature[unitId] = sig;
      _unitLastHeartbeatAt[unitId] = now;
      actuallyOnline = isOnlineFlag;
    } else {
      final lastHb = _unitLastHeartbeatAt[unitId];
      actuallyOnline = isOnlineFlag &&
          lastHb != null &&
          now.difference(lastHb) <= const Duration(seconds: 12);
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

    final SystemSafetyState sState = parseSafetyState(safetyStr);

    final prevUnit = currentUnit;
    final bool wasInitialized = _unitHasLiveTelemetry.contains(unitId);
    _unitHasLiveTelemetry.add(unitId);

    // Rekonsiliasi status katup & timer terhadap perintah aplikasi yang baru dikirim (anti bounce & anti auto-cancel)
    ValveStatus resolvedValve = vStatus;
    SystemSafetyState resolvedSafety = sState;
    bool resolvedManualClosed = manualClosed;
    bool resolvedTimerActive = tActive;
    bool resolvedTimerPaused = tPaused;
    int resolvedTimerRemaining = tRemaining;
    int resolvedTimerTarget = tTarget;
    bool resolvedTimerExpired = tExpired;
    bool heldValve = false;
    bool heldTimer = false;

    if (sState == SystemSafetyState.emergency) {
      // Lapisan 1 Darurat K3 selalu mengalahkan optimistik state secara instan
      _pendingValveCommands.remove(unitId);
      _pendingTimerCommands.remove(unitId);
    } else {
      final pendingValve = _pendingValveCommands[unitId];
      if (pendingValve != null) {
        if (vStatus == pendingValve.targetStatus) {
          _pendingValveCommands.remove(unitId);
        } else if (now.difference(pendingValve.sentAt) < _pendingCommandHoldWindow) {
          heldValve = true;
          resolvedValve = prevUnit.valveStatus;
          resolvedSafety = prevUnit.safetyState;
          resolvedManualClosed = prevUnit.manualOverrideClosed;
        } else {
          _pendingValveCommands.remove(unitId);
        }
      }

      final pendingTimer = _pendingTimerCommands[unitId];
      if (pendingTimer != null) {
        final bool confirmed;
        if (pendingTimer.isDurationAdjust) {
          final targetExpected = pendingTimer.expectedSeconds ?? prevUnit.timerRemainingSec;
          confirmed = tActive == pendingTimer.targetActive &&
              (tRemaining - targetExpected).abs() <= 6;
        } else if (pendingTimer.targetActive) {
          confirmed = tActive &&
              tPaused == pendingTimer.targetPaused &&
              (tRemaining - prevUnit.timerRemainingSec).abs() <= 6;
        } else {
          confirmed = !tActive && !tPaused;
        }

        if (confirmed) {
          _pendingTimerCommands.remove(unitId);
        } else if (now.difference(pendingTimer.sentAt) < _pendingCommandHoldWindow) {
          heldTimer = true;
          resolvedTimerActive = prevUnit.timerActive;
          resolvedTimerPaused = prevUnit.timerPaused;
          resolvedTimerRemaining = prevUnit.timerRemainingSec;
          resolvedTimerTarget = prevUnit.timerTargetSec;
          resolvedTimerExpired = prevUnit.timerExpired;
        } else {
          _pendingTimerCommands.remove(unitId);
        }
      }

      // Redam lompatan mundur 1-2 detik akibat jeda jaringan saat timer aktif sinkron
      if (!heldTimer &&
          prevUnit.timerActive &&
          resolvedTimerActive &&
          !prevUnit.timerPaused &&
          !resolvedTimerPaused &&
          resolvedTimerRemaining > prevUnit.timerRemainingSec &&
          (resolvedTimerRemaining - prevUnit.timerRemainingSec) <= 2) {
        resolvedTimerRemaining = prevUnit.timerRemainingSec;
      }

      if (resolvedTimerTarget == 0 && resolvedTimerActive && prevUnit.timerTargetSec > 0) {
        resolvedTimerTarget = prevUnit.timerTargetSec;
      }
    }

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
      valveStatus: resolvedValve,
      safetyState: resolvedSafety,
      isBuzzerActive: buzzer,
      isBuzzerMuted: buzzerMuted,
      timerActive: resolvedTimerActive,
      timerPaused: resolvedTimerPaused,
      timerRemainingSec: resolvedTimerRemaining,
      timerTargetSec: resolvedTimerTarget,
      timerExpired: resolvedTimerExpired,
      manualOverrideClosed: resolvedManualClosed,
      isConnected: actuallyOnline,
      lastUpdated: now,
      lastLatency: actuallyOnline ? '0.18s (Firebase Live)' : 'Offline',
    );

    // Deteksi transisi kejadian nyata dari hardware ESP32
    if (actuallyOnline) {
      if (resolvedSafety == SystemSafetyState.emergency && prevUnit.safetyState != SystemSafetyState.emergency) {
        HapticFeedback.heavyImpact();
        showToast(
          'DARURAT — Proteksi Gas Aktif!',
          'Unit $unitId mendeteksi kondisi kritis (${gasPpm.round()} PPM / ${temp.toStringAsFixed(1)}°C). Katup diputus instan!',
          type: 'danger',
        );
        if (_enableNotifications) {
          unawaited(
            NotificationService.instance.showEmergencyAlarm(
              unitId: unitId,
              unitName: prevUnit.name,
              gasPpm: gasPpm,
              temperature: temp,
            ),
          );
        }
        if (wasInitialized && !_hasRecentHardwareCloudLog(IncidentType.danger)) {
          _addLog(
            IncidentType.danger,
            'DARURAT — Pemutusan Otomatis',
            'Sensor unit $unitId membaca ${gasPpm.round()} PPM, suhu ${temp.toStringAsFixed(1)}°C. Katup ditutup & sirine aktif.',
            'TERKUNCI TUTUP',
          );
        }
      } else if (wasInitialized &&
          resolvedSafety == SystemSafetyState.warning &&
          prevUnit.safetyState == SystemSafetyState.normal) {
        HapticFeedback.mediumImpact();
        showToast(
          'Waspada Rembesan / Suhu Tinggi',
          'Unit $unitId membaca ${gasPpm.round()} PPM (${temp.toStringAsFixed(1)}°C). Segera periksa selang & kompor.',
          type: 'warning',
        );
        if (_enableNotifications) {
          unawaited(
            NotificationService.instance.showWarningAlert(
              unitId: unitId,
              unitName: prevUnit.name,
              gasPpm: gasPpm,
              temperature: temp,
            ),
          );
        }
        if (!_hasRecentHardwareCloudLog(IncidentType.warning)) {
          _addLog(
            IncidentType.warning,
            'Waspada — Indikasi Rembesan',
            'Unit $unitId melewati ambang waspada (${gasPpm.round()} PPM / ${temp.toStringAsFixed(1)}°C).',
            resolvedValve == ValveStatus.open ? 'TERBUKA' : 'TUTUP',
          );
        }
      } else if (!heldValve &&
          wasInitialized &&
          resolvedSafety == SystemSafetyState.scheduled &&
          prevUnit.safetyState != SystemSafetyState.scheduled) {
        if (!_hasRecentHardwareCloudLog(IncidentType.schedule)) {
          _addLog(
            IncidentType.schedule,
            'Jadwal Bertindak — Toko Tutup (Katup Ditutup)',
            'Di luar jam operasional (${prevUnit.openTime}–${prevUnit.closeTime}). Sistem berhasil mengunci aliran gas secara otomatis.',
            resolvedValve == ValveStatus.closed ? 'TERKUNCI TUTUP' : 'TUTUP',
            scheduleRole: 'action_close',
            parentLogId: _resolveScheduleParentLogId(unitId),
          );
        }
      } else if (!heldValve &&
          wasInitialized &&
          prevUnit.safetyState == SystemSafetyState.scheduled &&
          resolvedSafety == SystemSafetyState.normal &&
          resolvedValve == ValveStatus.open &&
          !resolvedTimerActive) {
        final lastAppCmd = _lastAppValveActionAt[unitId];
        final fromAppRecently =
            lastAppCmd != null && now.difference(lastAppCmd) < const Duration(seconds: 4);
        if (!fromAppRecently && !_hasRecentHardwareCloudLog(IncidentType.schedule)) {
          _addLog(
            IncidentType.schedule,
            'Jadwal Bertindak — Toko Buka (Katup Dibuka)',
            'Memasuki jam operasional (${prevUnit.openTime}–${prevUnit.closeTime}). Sistem berhasil membuka kembali aliran gas secara otomatis.',
            'TERBUKA',
            scheduleRole: 'action_open',
            parentLogId: _resolveScheduleParentLogId(unitId),
          );
        }
      } else if (!heldTimer && wasInitialized && resolvedTimerExpired && !prevUnit.timerExpired) {
        HapticFeedback.mediumImpact();
        showToast(
          'Timer Masak Selesai (00:00)',
          'Waktu masak habis! Aliran gas kompor telah ditutup secara otomatis.',
          type: 'warning',
        );
        if (_enableNotifications) {
          unawaited(
            NotificationService.instance.showTimerFinishedAlert(
              unitId: unitId,
              unitName: prevUnit.name,
            ),
          );
        }
        if (!_hasRecentHardwareCloudLog(IncidentType.timer)) {
          _addLog(
            IncidentType.timer,
            'Timer Masak Selesai — Auto Cut-Off',
            'Hitung mundur timer masak mencapai 00:00. Aliran gas otomatis ditutup & alarm penanda berbunyi.',
            'TERKUNCI TUTUP',
          );
        }
      } else if (!heldValve &&
          wasInitialized &&
          prevUnit.valveStatus != resolvedValve &&
          resolvedSafety == prevUnit.safetyState) {
        final lastAppCmd = _lastAppValveActionAt[unitId];
        final fromAppRecently = lastAppCmd != null && now.difference(lastAppCmd) < const Duration(seconds: 4);
        if (!fromAppRecently && !_hasRecentHardwareCloudLog(IncidentType.manual)) {
          _addLog(
            IncidentType.manual,
            resolvedValve == ValveStatus.open ? 'Katup Dibuka dari Perangkat' : 'Katup Ditutup dari Perangkat',
            'Perubahan posisi katup diterima langsung dari tombol/kontrol fisik ESP32 ($unitId).',
            resolvedValve == ValveStatus.open ? 'TERBUKA' : 'TUTUP',
          );
        }
      }
    }

    _appendGasHistory(unitId, gasPpm);
    notifyListeners();
  }

  /// Dengarkan perubahan `owner_uid` & `members` unit secara real-time untuk sinkron role (Owner/Staff)
  /// dan deteksi dini ketidaksesuaian UID kepemilikan Cloud.
  void _listenToCurrentUnitAuth(String unitId) {
    _authSubscription?.cancel();
    if (_firebaseDb == null || _activeUserId == null || _isGuestMode || unitId == 'U-07') return;
    final uid = _activeUserId!;

    _authSubscription = _firebaseDb!.ref('devices/$unitId/auth').onValue.listen((event) {
      if (_disposed || _units.isEmpty || currentUnit.id != unitId || _activeUserId != uid) return;
      if (!event.snapshot.exists || event.snapshot.value == null) return;

      final ownerUid = event.snapshot.child('owner_uid').value?.toString().trim() ?? '';
      final memberSnap = event.snapshot.child('members/$uid');
      final memberRole = memberSnap.child('role').value?.toString().trim().toUpperCase() ?? '';
      final allowStaffPairing = (event.snapshot.child('allow_staff_pairing').value as bool?) ?? false;
      final unitIdx = _units.indexWhere((u) => u.id == unitId);
      if (unitIdx < 0) return;

      final current = _units[unitIdx];
      String? resolvedRole;
      bool mismatch = false;

      if (ownerUid == uid) {
        resolvedRole = 'OWNER';
        _verifiedCloudMemberships.add(unitId);
      } else if (memberSnap.exists && (memberRole == 'STAFF' || memberRole == 'OWNER')) {
        resolvedRole = memberRole == 'OWNER' && ownerUid.isNotEmpty && ownerUid != uid
            ? 'STAFF'
            : memberRole;
        _verifiedCloudMemberships.add(unitId);
      } else if (ownerUid.isNotEmpty && ownerUid != uid) {
        if (allowStaffPairing) {
          // Pemilik mengizinkan akses karyawan -> pertahankan role Staf dan sinkronkan ke members jika belum tercatat
          resolvedRole = 'STAFF';
          if (!memberSnap.exists) {
            unawaited(_ensureCloudUnitMembership(uid, current));
          } else {
            _verifiedCloudMemberships.add(unitId);
          }
        } else if (_verifiedCloudMemberships.contains(unitId) && !memberSnap.exists) {
          // Akses karyawan sebelumnya aktif terverifikasi di Cloud, tetapi sekarang dicabut oleh Pemilik
          _verifiedCloudMemberships.remove(unitId);
          unawaited(unpairUnit(unitIdx, silent: true));
          showToast(
            'Akses Unit Dicabut',
            'Pemilik telah mencabut akses akun Anda pada unit $unitId.',
            type: 'warning',
          );
          return;
        } else if (!current.isStaff) {
          mismatch = true;
        }
      }

      bool changed = (_unitOwnershipMismatch[unitId] ?? false) != mismatch;
      _unitOwnershipMismatch[unitId] = mismatch;

      if (resolvedRole != null && resolvedRole != current.userRole) {
        _units[unitIdx] = current.copyWith(userRole: resolvedRole);
        unawaited(_saveCachedUnitsForUser(uid));
        unawaited(
          _firebaseDb!.ref('users/$uid/devices/$unitId/user_role').set(resolvedRole).catchError((_) {}),
        );
        changed = true;
      }
      if (changed) notifyListeners();
    }, onError: (_) {});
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
        if (_enableNotifications) {
          unawaited(
            NotificationService.instance.showTimerFinishedAlert(
              unitId: unit.id,
              unitName: unit.name,
            ),
          );
        }
        _addLog(
          IncidentType.timer,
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
      if (_activeUserId != null && !_isGuestMode) {
        unawaited(_saveCachedUnitsForUser(_activeUserId!));
      }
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

  void _rollbackUnitIfCommandCurrent(
    KitchenUnit snapshot,
    int cmdSeq, {
    bool revertValve = false,
    bool revertTimer = false,
  }) {
    final idx = _units.indexWhere((u) => u.id == snapshot.id);
    if (idx < 0) return;

    var updated = _units[idx];
    bool changed = false;

    if (revertValve && _pendingValveCommands[snapshot.id]?.commandSeq == cmdSeq) {
      _pendingValveCommands.remove(snapshot.id);
      updated = updated.copyWith(
        valveStatus: snapshot.valveStatus,
        safetyState: snapshot.safetyState,
        manualOverrideClosed: snapshot.manualOverrideClosed,
        timerExpired: snapshot.timerExpired,
      );
      changed = true;
    }

    if (revertTimer && _pendingTimerCommands[snapshot.id]?.commandSeq == cmdSeq) {
      _pendingTimerCommands.remove(snapshot.id);
      updated = updated.copyWith(
        timerActive: snapshot.timerActive,
        timerPaused: snapshot.timerPaused,
        timerRemainingSec: snapshot.timerRemainingSec,
        timerTargetSec: snapshot.timerTargetSec,
        timerExpired: snapshot.timerExpired,
      );
      changed = true;
    }

    if (changed) {
      _units[idx] = updated;
    }
  }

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
    final now = DateTime.now();
    final seq = ++_commandSeq;
    _lastAppValveActionAt[unit.id] = now;
    _pendingValveCommands[unit.id] = _PendingValveCommand(
      targetStatus: newStatus,
      sentAt: now,
      commandSeq: seq,
    );
    final bool stoppedTimer = newStatus == ValveStatus.closed && (unit.timerActive || unit.timerPaused);
    if (stoppedTimer) {
      _pendingTimerCommands[unit.id] = _PendingTimerCommand(
        targetActive: false,
        targetPaused: false,
        sentAt: now,
        commandSeq: seq,
      );
    }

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
      lastUpdated: now,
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
      unawaited(
        _sendUnitCommand(
          unit,
          {
            'valve_action': actionStr,
            'command_timestamp': ServerValue.timestamp,
          },
          commandSeq: seq,
          onFailureRevert: () => _rollbackUnitIfCommandCurrent(
            unit,
            seq,
            revertValve: true,
            revertTimer: stoppedTimer,
          ),
        ),
      );
    }

    notifyListeners();
    return true;
  }

  /// Bisukan Sirine Buzzer Darurat
  void muteBuzzer() {
    if (_units.isEmpty) return;
    final unit = currentUnit;
    final seq = ++_commandSeq;
    _units[_selectedUnitIndex] = unit.copyWith(isBuzzerMuted: true);

    if (canSyncUnitToCloud(unit)) {
      unawaited(
        _sendUnitCommand(
          unit,
          {
            'buzzer_mute': true,
            'command_timestamp': ServerValue.timestamp,
          },
          commandSeq: seq,
          onFailureRevert: () {
            final idx = _units.indexWhere((u) => u.id == unit.id);
            if (idx >= 0) _units[idx] = _units[idx].copyWith(isBuzzerMuted: unit.isBuzzerMuted);
          },
        ),
      );
    }

    showToast('Buzzer Dibisukan', 'Alarm lokal dapur telah dibisukan. Segera periksa sumber gas.', type: 'warning');
    notifyListeners();
  }

  /// Reset Sistem Setelah Kondisi Darurat Tertangani
  void resetSystemAfterEmergency() {
    if (_units.isEmpty) return;
    final unit = currentUnit;
    final bool isDemo = _isGuestMode || unit.id == 'U-07';
    final now = DateTime.now();
    final seq = ++_commandSeq;
    _lastAppValveActionAt[unit.id] = now;

    if (isDemo) {
      _units[_selectedUnitIndex] = unit.copyWith(
        gasPpm: 86.0,
        temperature: 28.0,
        safetyState: SystemSafetyState.normal,
        valveStatus: ValveStatus.open,
        isBuzzerActive: false,
        isBuzzerMuted: false,
        lastUpdated: now,
      );
      showToast('Sistem Direset Normal', 'Kondisi dapur telah dinormalkan dan katup dibuka kembali.', type: 'success');
    } else {
      _pendingValveCommands[unit.id] = _PendingValveCommand(
        targetStatus: ValveStatus.open,
        sentAt: now,
        commandSeq: seq,
      );
      // Pada unit fisik nyata, pertahankan angka sensor riil dan kirim perintah ke ESP32
      _units[_selectedUnitIndex] = unit.copyWith(
        isBuzzerMuted: false,
        lastUpdated: now,
      );
      showToast(
        'Perintah Reset Dikirim',
        'Memulihkan status darurat ESP32 (${unit.id}). Pastikan sumber gas sudah aman & berventilasi.',
        type: 'info',
      );
    }

    if (canSyncUnitToCloud(unit)) {
      unawaited(
        _sendUnitCommand(
          unit,
          {
            'valve_action': 'OPEN_RESTORE',
            'system_reset': true,
            'buzzer_mute': false,
            'command_timestamp': ServerValue.timestamp,
          },
          commandSeq: seq,
          onFailureRevert: () => _rollbackUnitIfCommandCurrent(unit, seq, revertValve: true),
        ),
      );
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
        if (_enableNotifications) {
          unawaited(
            NotificationService.instance.showWarningAlert(
              unitId: unit.id,
              unitName: unit.name,
              gasPpm: 275.0,
              temperature: 32.5,
            ),
          );
        }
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
        if (_enableNotifications) {
          unawaited(
            NotificationService.instance.showEmergencyAlarm(
              unitId: unit.id,
              unitName: unit.name,
              gasPpm: 680.0,
              temperature: 34.0,
            ),
          );
        }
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
        if (_enableNotifications) {
          unawaited(
            NotificationService.instance.showEmergencyAlarm(
              unitId: unit.id,
              unitName: unit.name,
              gasPpm: 120.0,
              temperature: 68.0,
            ),
          );
        }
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
    if (_units.isEmpty) return;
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
    final now = DateTime.now();
    final seq = ++_commandSeq;
    _lastAppValveActionAt[unit.id] = now;
    _pendingValveCommands[unit.id] = _PendingValveCommand(
      targetStatus: ValveStatus.open,
      sentAt: now,
      commandSeq: seq,
    );
    _pendingTimerCommands[unit.id] = _PendingTimerCommand(
      targetActive: true,
      targetPaused: false,
      expectedSeconds: clampedSec,
      sentAt: now,
      commandSeq: seq,
    );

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
      lastUpdated: now,
    );

    if (canSyncUnitToCloud(unit)) {
      unawaited(
        _sendUnitCommand(
          unit,
          {
            'timer_action': 'START',
            'timer_duration_sec': clampedSec,
            'command_timestamp': ServerValue.timestamp,
          },
          commandSeq: seq,
          onFailureRevert: () => _rollbackUnitIfCommandCurrent(
            unit,
            seq,
            revertValve: true,
            revertTimer: true,
          ),
        ),
      );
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
      IncidentType.timer,
      'Timer Masak Dimulai ($label)',
      'Hitung mundur aktif selama $label (tersinkron dengan panel & pengatur waktu di unit SIGAS).',
      'TERBUKA',
    );
    notifyListeners();
  }

  /// Jeda (Pause) atau Lanjutkan (Resume) Timer Masak yang Sedang Berjalan
  void pauseOrResumeCookingTimer() {
    if (_units.isEmpty) return;
    final unit = currentUnit;
    if (!unit.timerActive && unit.timerRemainingSec <= 0) return;

    final willPause = !unit.timerPaused;
    final now = DateTime.now();
    final seq = ++_commandSeq;
    _pendingTimerCommands[unit.id] = _PendingTimerCommand(
      targetActive: true,
      targetPaused: willPause,
      sentAt: now,
      commandSeq: seq,
    );

    _units[_selectedUnitIndex] = unit.copyWith(
      timerActive: true,
      timerPaused: willPause,
      lastUpdated: now,
    );

    if (canSyncUnitToCloud(unit)) {
      unawaited(
        _sendUnitCommand(
          unit,
          {
            'timer_action': willPause ? 'PAUSE' : 'RESUME',
            'timer_duration_sec': unit.timerRemainingSec,
            'command_timestamp': ServerValue.timestamp,
          },
          commandSeq: seq,
          onFailureRevert: () => _rollbackUnitIfCommandCurrent(unit, seq, revertTimer: true),
        ),
      );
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
    if (_units.isEmpty) return;
    final unit = currentUnit;
    final now = DateTime.now();
    final seq = ++_commandSeq;
    _pendingTimerCommands[unit.id] = _PendingTimerCommand(
      targetActive: false,
      targetPaused: false,
      expectedSeconds: 0,
      sentAt: now,
      commandSeq: seq,
    );

    _units[_selectedUnitIndex] = unit.copyWith(
      timerActive: false,
      timerPaused: false,
      timerRemainingSec: 0,
      timerTargetSec: 0,
      timerExpired: false,
      lastUpdated: now,
    );

    if (canSyncUnitToCloud(unit)) {
      unawaited(
        _sendUnitCommand(
          unit,
          {
            'timer_action': 'CANCEL',
            'timer_duration_sec': 0,
            'command_timestamp': ServerValue.timestamp,
          },
          commandSeq: seq,
          onFailureRevert: () => _rollbackUnitIfCommandCurrent(unit, seq, revertTimer: true),
        ),
      );
    }

    showToast('Timer Dibatalkan', 'Timer masak telah direset kembali ke 00:00.', type: 'info');
    notifyListeners();
  }

  /// Tutup notifikasi timer selesai sambil menjaga katup gas tetap tertutup aman
  void acknowledgeTimerExpired() {
    if (_units.isEmpty) return;
    final unit = currentUnit;
    final now = DateTime.now();
    final seq = ++_commandSeq;
    _lastAppValveActionAt[unit.id] = now;
    _pendingValveCommands[unit.id] = _PendingValveCommand(
      targetStatus: ValveStatus.closed,
      sentAt: now,
      commandSeq: seq,
    );
    _pendingTimerCommands[unit.id] = _PendingTimerCommand(
      targetActive: false,
      targetPaused: false,
      expectedSeconds: 0,
      sentAt: now,
      commandSeq: seq,
    );

    _units[_selectedUnitIndex] = unit.copyWith(
      timerActive: false,
      timerPaused: false,
      timerRemainingSec: 0,
      timerTargetSec: 0,
      timerExpired: false,
      valveStatus: ValveStatus.closed,
      manualOverrideClosed: true,
      lastUpdated: now,
    );

    if (canSyncUnitToCloud(unit)) {
      unawaited(
        _sendUnitCommand(
          unit,
          {
            'timer_action': 'ACK_EXPIRED',
            'timer_duration_sec': 0,
            'command_timestamp': ServerValue.timestamp,
          },
          commandSeq: seq,
          onFailureRevert: () => _rollbackUnitIfCommandCurrent(
            unit,
            seq,
            revertValve: true,
            revertTimer: true,
          ),
        ),
      );
    }

    notifyListeners();
  }

  /// Tambah / Kurangi Durasi Timer Secara Langsung (+/- detik)
  void adjustCookingTimerSeconds(int deltaSeconds) {
    if (_units.isEmpty) return;
    final unit = currentUnit;
    final newSec = (unit.timerRemainingSec + deltaSeconds).clamp(0, 10800);
    final newTarget = (!unit.timerActive || newSec > unit.timerTargetSec)
        ? newSec
        : unit.timerTargetSec;
    final nextActive = newSec == 0 ? false : unit.timerActive;
    final nextPaused = newSec == 0 ? false : unit.timerPaused;
    final now = DateTime.now();
    final seq = ++_commandSeq;
    _pendingTimerCommands[unit.id] = _PendingTimerCommand(
      targetActive: nextActive,
      targetPaused: nextPaused,
      expectedSeconds: newSec,
      isDurationAdjust: true,
      sentAt: now,
      commandSeq: seq,
    );

    _units[_selectedUnitIndex] = unit.copyWith(
      timerRemainingSec: newSec,
      timerTargetSec: newTarget,
      timerActive: nextActive,
      timerPaused: nextPaused,
      timerExpired: false,
      lastUpdated: now,
    );

    if (canSyncUnitToCloud(unit)) {
      unawaited(
        _sendUnitCommand(
          unit,
          {
            'timer_action': 'SET_DURATION',
            'timer_duration_sec': newSec,
            'command_timestamp': ServerValue.timestamp,
          },
          commandSeq: seq,
          onFailureRevert: () => _rollbackUnitIfCommandCurrent(unit, seq, revertTimer: true),
        ),
      );
    }

    notifyListeners();
  }

  /// Setel durasi prasetel timer saat siaga & sinkronkan ke ESP32 bila terhubung
  void setCookingTimerDraftSeconds(int durationSeconds) {
    if (_units.isEmpty) return;
    final unit = currentUnit;
    final clampedSec = durationSeconds.clamp(15, 10800);
    final now = DateTime.now();
    final seq = ++_commandSeq;
    _pendingTimerCommands[unit.id] = _PendingTimerCommand(
      targetActive: unit.timerActive,
      targetPaused: unit.timerPaused,
      expectedSeconds: clampedSec,
      isDurationAdjust: true,
      sentAt: now,
      commandSeq: seq,
    );

    _units[_selectedUnitIndex] = unit.copyWith(
      timerRemainingSec: clampedSec,
      timerTargetSec: unit.timerActive ? max(unit.timerTargetSec, clampedSec) : clampedSec,
      timerExpired: false,
      lastUpdated: now,
    );

    if (canSyncUnitToCloud(unit) && unit.isConnected) {
      unawaited(
        _sendUnitCommand(
          unit,
          {
            'timer_action': 'SET_DURATION',
            'timer_duration_sec': clampedSec,
            'command_timestamp': ServerValue.timestamp,
          },
          commandSeq: seq,
          onFailureRevert: () => _rollbackUnitIfCommandCurrent(unit, seq, revertTimer: true),
        ),
      );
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
        if (_activeUserId != null && !_verifiedCloudMemberships.contains(unit.id)) {
          await _ensureCloudUnitMembership(_activeUserId!, unit);
        }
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
    if (!_isGuestMode && unit.isStaff) {
      showToast(
        'Akses Ditolak (Karyawan)',
        'Hanya Pemilik unit yang dapat mengubah jadwal operasional.',
        type: 'warning',
      );
      return;
    }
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

    // Kirim sinkronisasi jadwal & jam HP + zona waktu ke Firebase RTDB (disimpan ke Flash NVS & jadwal perangkat)
    if (canSyncUnitToCloud(unit)) {
      final now = DateTime.now();
      final nowSec = now.millisecondsSinceEpoch ~/ 1000;
      final daysMask = KitchenUnit.bitmaskFromDays(activeDays);
      unawaited(
        _firebaseDb!.ref('devices/${unit.id}/settings/schedule').set({
          'enabled': enabled,
          'open_time': openTime,
          'close_time': closeTime,
          'active_days': activeDays,
          'active_days_mask': daysMask,
          'tz_offset_sec': now.timeZoneOffset.inSeconds,
          'tz_name': now.timeZoneName,
          'setting_log_id': settingLogId,
          'sync_rtc_epoch': nowSec,
          'updated_at': ServerValue.timestamp,
        }).then((_) {
          if (!_disposed) {
            showToast(
              enabled ? 'Jadwal Operasional Aktif' : 'Jadwal Dinonaktifkan',
              enabled
                  ? 'Jadwal jam operasional $openTime - $closeTime berhasil disimpan & disinkronkan.'
                  : 'Penguncian otomatis jam operasional telah dinonaktifkan.',
              type: 'success',
            );
          }
        }).catchError((e) {
          debugPrint('Firebase schedule sync error: $e');
          if (!_disposed) {
            final isPermission = e.toString().contains('permission-denied');
            showToast(
              'Gagal Sinkronisasi Jadwal ke Cloud',
              isPermission
                  ? 'Perubahan jadwal ${unit.id} ditolak Firebase (permission-denied). Periksa kepemilikan UID di Kelola Perangkat -> Perisai atau pastikan Firebase Rules sudah di-Publish.'
                  : 'Gagal mengirim jadwal ke alat ${unit.id}: $e',
              type: 'danger',
            );
          }
        }),
      );
    } else {
      showToast(
        enabled ? 'Jadwal Operasional Aktif' : 'Jadwal Dinonaktifkan',
        enabled
            ? 'Jadwal jam operasional $openTime - $closeTime berhasil disimpan & diaktifkan.'
            : 'Penguncian otomatis jam operasional telah dinonaktifkan.',
        type: 'success',
      );
    }

    if (_activeUserId != null && !_isGuestMode) {
      unawaited(_saveCachedUnitsForUser(_activeUserId!));
    }

    notifyListeners();
  }

  /// Aktifkan / Nonaktifkan Penguncian Jadwal Operasional
  void toggleScheduleEnabled(bool enabled) {
    final unit = currentUnit;
    saveOperatingHours(unit.openTime, unit.closeTime, unit.activeDays, enabled: enabled);
  }

  void deleteSchedule(String id) {
    final unit = currentUnit;
    if (!_isGuestMode && unit.isStaff) {
      showToast(
        'Akses Ditolak (Karyawan)',
        'Hanya Pemilik unit yang dapat menghapus jadwal operasional.',
        type: 'warning',
      );
      return;
    }
    _schedules.removeWhere((item) => item.id == id);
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
        unawaited(
          _firebaseDb!.ref('devices/${unit.id}/settings/schedule').update({
            'enabled': false,
            'updated_at': ServerValue.timestamp,
          }).catchError((e) {
            debugPrint('Firebase disable schedule error: $e');
            if (!_disposed) {
              showToast(
                'Gagal Menonaktifkan Jadwal di Cloud',
                'Ditolak server atau jaringan bermasalah ($e).',
                type: 'danger',
              );
            }
          }),
        );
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
      final time = LanguageService.formatLogTimestampForLanguage(log.timeStr, isEnglish: isEnglish);
      final desc = isEnglish
          ? LanguageService.translateDaysForLanguage(
              log.type == IncidentType.schedule
                  ? LanguageService.formatScheduleClocksInTextForLanguage(log.description, isEnglish: true)
                  : log.description,
              isEnglish: true,
            )
          : log.description;
      final valve = isEnglish
          ? (log.valveStatus.toUpperCase().contains('TERBUKA') ? 'OPEN' : 'CLOSED')
          : log.valveStatus;
      buffer.writeln(
        '"${log.id}","$time","${log.unitName}","${log.categoryLabel}","${log.title}","$desc","$valve"',
      );
    }
    return buffer.toString();
  }
}
