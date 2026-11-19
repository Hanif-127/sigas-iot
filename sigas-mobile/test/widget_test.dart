import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sigas_mobile/constants/app_config.dart';
import 'package:sigas_mobile/models/incident_log.dart';
import 'package:sigas_mobile/models/kitchen_unit.dart';
import 'package:sigas_mobile/services/auth_service.dart';
import 'package:sigas_mobile/services/language_service.dart';
import 'package:sigas_mobile/services/sigas_service.dart';
import 'package:sigas_mobile/ui/screens/edit_business_profile_dialog.dart';
import 'package:sigas_mobile/ui/screens/history_tab.dart';
import 'package:sigas_mobile/ui/screens/home_tab.dart';
import 'package:sigas_mobile/ui/screens/qr_scanner_screen.dart';
import 'package:sigas_mobile/ui/screens/schedule_tab.dart';
import 'package:sigas_mobile/ui/widgets/sensor_metrics_row.dart';

void main() {
  group('SIGAS Unit & Business Logic Tests', () {
    test('AppConfig constants validation', () {
      expect(AppConfig.gasWarningPpm, 200.0);
      expect(AppConfig.gasEmergencyPpm, 400.0);
      expect(AppConfig.targetValveSpeedSec, 0.2);
      expect(AppConfig.persistenceCheckSec, 2);
    });

    test('KitchenUnit model state evaluation & day bitmask roundtrip', () {
      final unit = KitchenUnit(
        id: 'U-01',
        name: 'Warung Rames',
        category: 'Kompor Wok',
        gasPpm: 450.0,
        temperature: 28.5,
        humidity: 65.0,
        valveStatus: ValveStatus.closed,
        safetyState: SystemSafetyState.emergency,
        isBuzzerActive: true,
        lastUpdated: DateTime.now(),
      );

      expect(unit.isGasEmergency, true);
      expect(unit.isValveOpen, false);
      expect(unit.isBuzzerActive, true);

      const days = ['Sen', 'Rab', 'Jum', 'Min'];
      final mask = KitchenUnit.bitmaskFromDays(days);
      expect(KitchenUnit.daysFromBitmask(mask), ['Sen', 'Rab', 'Jum', 'Min']);
    });

    test('KitchenUnit.fromJson parses ESP32 V3.0 telemetry and schedule payload', () {
      final unit = KitchenUnit.fromJson({
        'info': {'device_name': 'SIGAS Unit U-01'},
        'telemetry': {
          'gas_ppm': 22.4,
          'temperature': 31.2,
          'humidity': 61.0,
          'sensor_r0': 20.7,
          'mq6_mv': 231.0,
          'mq6_valid': true,
          'dht_valid': false,
          'rtc_valid': true,
          'valve_state': 'CLOSED',
          'safety_state': 'SCHEDULE_LOCKED',
          'is_online': true,
          'timer_active': false,
          'timer_remaining_sec': 0,
        },
        'settings': {
          'schedule': {
            'open_time': '08:00',
            'close_time': '22:00',
            'enabled': true,
            'active_days_mask': 0x7F,
          },
        },
      }, id: 'U-01');

      expect(unit.gasPpm, 22.4);
      expect(unit.sensorR0, 20.7);
      expect(unit.dhtValid, false);
      expect(unit.rtcValid, true);
      expect(unit.valveStatus, ValveStatus.closed);
      expect(unit.safetyState, SystemSafetyState.scheduled);
      expect(unit.openTime, '08:00');
      expect(unit.closeTime, '22:00');
      expect(unit.activeDays.length, 7);
    });

    test('IncidentLog model creation', () {
      final log = IncidentLog(
        id: 'test-1',
        unitId: 'U-01',
        unitName: 'Warung Rames',
        type: IncidentType.danger,
        title: 'DARURAT — Kebocoran Gas',
        description: 'Solenoid valve otomatis diputus (<0.2s).',
        timeStr: '12:00',
        timestamp: DateTime.now(),
        valveStatus: 'TERKUNCI TUTUP',
      );

      expect(log.type, IncidentType.danger);
      expect(log.valveStatus, 'TERKUNCI TUTUP');
    });

    test('SigasService attachUser separates real accounts from guest demo', () {
      final service = SigasService(enableFirebase: false);
      addTearDown(service.dispose);

      // Guest mode populates 3 demo units & demo logs
      service.attachUser(null, isGuest: true);
      expect(service.hasDevices, true);
      expect(service.allUnits.length, 3);
      expect(service.incidentLogs.isNotEmpty, true);
      expect(service.gasHistory.isNotEmpty, true);

      // Switching to real user clears all demo data & starts clean
      service.attachUser('real-uid-1', isGuest: false);
      expect(service.hasDevices, false);
      expect(service.incidentLogs.isEmpty, true);
      expect(service.schedules.isEmpty, true);
      expect(service.gasHistory.isEmpty, true);
    });

    test('SigasService interlock blocks valve open during emergency & timer presets sync cleanly', () {
      final service = SigasService(enableFirebase: false);
      addTearDown(service.dispose);

      service.attachUser(null, isGuest: true);

      // Trigger gas emergency -> valve closes and interlock prevents opening
      service.applyScenario('danger_gas');
      expect(service.currentUnit.safetyState, SystemSafetyState.emergency);
      expect(service.currentUnit.isValveOpen, false);
      expect(service.toggleValveManual(), false);

      // Reset to normal & verify preset draft + timer lifecycle
      service.resetSystemAfterEmergency();
      expect(service.currentUnit.isValveOpen, true);

      service.setCookingTimerDraftSeconds(1800);
      expect(service.currentUnit.timerRemainingSec, 1800);
      expect(service.currentUnit.timerActive, false);

      service.startCookingTimer(service.currentUnit.timerRemainingSec);
      expect(service.currentUnit.timerActive, true);
      expect(service.currentUnit.formattedTimer, '30:00');

      service.pauseOrResumeCookingTimer();
      expect(service.currentUnit.timerPaused, true);

      service.cancelCookingTimer();
      expect(service.currentUnit.timerActive, false);
      expect(service.currentUnit.timerRemainingSec, 0);
    });

    test('Telemetry freshness check detects stale cached RTDB timestamps', () {
      final now = DateTime(2026, 11, 17, 17, 0, 0);
      final freshTs = now.subtract(const Duration(seconds: 6)).millisecondsSinceEpoch;
      final staleTs = now.subtract(const Duration(seconds: 45)).millisecondsSinceEpoch;

      expect(SigasService.isTelemetryTimestampFresh(freshTs, now: now), true);
      expect(SigasService.isTelemetryTimestampFresh(staleTs, now: now), false);
      expect(SigasService.isTelemetryTimestampFresh(null, now: now), false);
    });

    test('Guest mode isolates cloud sync and acknowledgeTimerExpired keeps valve closed', () {
      final service = SigasService(enableFirebase: false);
      addTearDown(service.dispose);

      service.attachUser(null, isGuest: true);
      expect(service.canSyncUnitToCloud(service.currentUnit), false);

      service.acknowledgeTimerExpired();
      expect(service.currentUnit.isValveOpen, false);
      expect(service.currentUnit.manualOverrideClosed, true);
      expect(service.currentUnit.timerExpired, false);
      expect(service.currentUnit.timerActive, false);
    });

    test('QrScannerScreen parses JSON, delimited, URL, and bare device QR payloads', () {
      final jsonQr = QrScannerScreen.parseQrPayload('{"device_id":"u01","pin":"123456"}');
      expect(jsonQr.deviceId, 'U-01');
      expect(jsonQr.pin, '123456');

      final delimitedQr = QrScannerScreen.parseQrPayload('SIGAS:U01:123456');
      expect(delimitedQr.deviceId, 'U-01');
      expect(delimitedQr.pin, '123456');

      final urlQr = QrScannerScreen.parseQrPayload('https://sigas.app/pair?id=u1&pin=654321');
      expect(urlQr.deviceId, 'U-01');
      expect(urlQr.pin, '654321');

      final idOnlyQr = QrScannerScreen.parseQrPayload('u01');
      expect(idOnlyQr.deviceId, 'U-01');
      expect(idOnlyQr.pin, null);
    });
  });

  group('SIGAS Widget UI Tests', () {
    testWidgets('SensorMetricsRow shows Belum Ada Sensor when dhtValid is false', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SensorMetricsRow(
              temperature: 0.0,
              humidity: 0.0,
              isConnected: true,
              dhtValid: false,
            ),
          ),
        ),
      );

      expect(find.text('--'), findsNWidgets(2));
      expect(find.text('Belum Ada Sensor'), findsNWidgets(2));
    });

    testWidgets('HomeTab displays accurate warning and scheduled banners', (tester) async {
      final service = SigasService(enableFirebase: false);
      service.attachUser(null, isGuest: true);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AnimatedBuilder(
              animation: service,
              builder: (_, _) => HomeTab(service: service),
            ),
          ),
        ),
      );

      expect(find.text('Status Dapur: Aman & Terkendali'), findsOneWidget);

      service.applyScenario('warning');
      await tester.pump();
      expect(find.text('Waspada Rembesan Gas / Panas!'), findsOneWidget);

      service.applyScenario('schedule_lock');
      await tester.pump();
      expect(find.textContaining('Terkunci Jadwal'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      service.dispose();
    });

    test('AuthService persists guest session across restart and clears on signOut', () async {
      SharedPreferences.setMockInitialValues({});

      final auth1 = AuthService(enableFirebase: false);
      await auth1.initialize();
      expect(auth1.isAuthReady, true);
      expect(auth1.isAuthenticated, false);

      auth1.signInAsGuest();
      expect(auth1.isAuthenticated, true);
      expect(auth1.isGuest, true);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      auth1.dispose();

      // Simulasikan app dibuka ulang setelah swipe-away
      final auth2 = AuthService(enableFirebase: false);
      await auth2.initialize();
      expect(auth2.isAuthReady, true);
      expect(auth2.isAuthenticated, true);
      expect(auth2.isGuest, true);

      // Logout eksplisit membersihkan sesi auto-login
      await auth2.signOut();
      expect(auth2.isAuthenticated, false);
      auth2.dispose();

      final auth3 = AuthService(enableFirebase: false);
      await auth3.initialize();
      expect(auth3.isAuthReady, true);
      expect(auth3.isAuthenticated, false);
      auth3.dispose();
    });

    test('SigasService creates schedule setting log and open/close sub-history logs', () {
      final service = SigasService(enableFirebase: false);
      addTearDown(service.dispose);
      service.attachUser(null, isGuest: true);

      final now = DateTime.now();
      // Pilih jendela 1 menit yg pasti di luar jam sekarang agar langsung menutup katup
      final outsideOpen = '${((now.hour + 2) % 24).toString().padLeft(2, '0')}:00';
      final outsideClose = '${((now.hour + 3) % 24).toString().padLeft(2, '0')}:00';
      service.saveOperatingHours(outsideOpen, outsideClose, const ['Sen', 'Sel'], enabled: true);

      final closeAction = service.incidentLogs.first;
      final settingLog = service.incidentLogs[1];
      expect(settingLog.isScheduleSetting, true);
      expect(closeAction.isScheduleCloseAction, true);
      expect(closeAction.parentLogId, settingLog.id);

      // Nonaktifkan jadwal saat terkunci -> memicu sub-histori Toko Buka (Katup Dibuka)
      service.saveOperatingHours(outsideOpen, outsideClose, const ['Sen', 'Sel'], enabled: false);
      final openAction = service.incidentLogs.first;
      final disableSettingLog = service.incidentLogs[1];
      expect(disableSettingLog.isScheduleSetting, true);
      expect(openAction.isScheduleOpenAction, true);
      expect(openAction.parentLogId, disableSettingLog.id);
    });

    testWidgets('EditBusinessProfileDialog allows custom category when Lainnya is selected', (tester) async {
      SharedPreferences.setMockInitialValues({});
      LanguageService.instance.setEnglish(false);

      final auth = AuthService(enableFirebase: false);
      auth.signInAsGuest();
      addTearDown(auth.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (_) => EditBusinessProfileDialog(authService: auth),
                ),
                child: const Text('Buka Dialog'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Buka Dialog'));
      await tester.pumpAndSettle();

      // Buka dropdown Kategori Usaha dan pilih 'Lainnya'
      await tester.tap(find.text('Warung Nasi / Warteg'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lainnya').last);
      await tester.pumpAndSettle();

      final customHint = find.byWidgetPredicate(
        (w) => w is TextField && (w.decoration?.hintText?.contains('Ketik jenis usaha') ?? false),
      );
      expect(customHint, findsOneWidget);

      await tester.enterText(customHint, 'Toko Kue Basah');
      await tester.pump();

      await tester.ensureVisible(find.text('Simpan Profil Usaha'));
      await tester.tap(find.text('Simpan Profil Usaha'));
      await tester.pumpAndSettle();

      expect(auth.userProfile?.businessCategory, 'Toko Kue Basah');

      // Buka kembali dialog dan pastikan nilai kustom tetap terbaca di field manual
      await tester.tap(find.text('Buka Dialog'));
      await tester.pumpAndSettle();
      expect(find.text('Toko Kue Basah'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('ScheduleTab & HistoryTab use user-friendly non-technical copy and render schedule sub-history', (tester) async {
      LanguageService.instance.setEnglish(false);
      final service = SigasService(enableFirebase: false);
      service.attachUser(null, isGuest: true);

      // 1. Verifikasi tab Jadwal bebas istilah teknis
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ScheduleTab(service: service),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final allScheduleTexts = tester
          .widgetList<Text>(find.byType(Text))
          .map((t) => t.data ?? '')
          .join('\n');
      expect(allScheduleTexts.contains('KY-040'), false);
      expect(allScheduleTexts.contains('DS3231'), false);
      expect(allScheduleTexts.contains('RTC'), false);
      expect(allScheduleTexts.contains('Solenoid'), false);
      expect(allScheduleTexts.contains('solenoid'), false);

      // 2. Verifikasi tab Riwayat menampilkan Pengaturan Jadwal + Sub-Histori Aksi Buka/Tutup
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AnimatedBuilder(
              animation: Listenable.merge([service, LanguageService.instance]),
              builder: (_, _) => HistoryTab(service: service),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Pengaturan Jadwal Operasional'), findsOneWidget);
      expect(find.textContaining('sub-histori aksi'), findsWidgets);
      expect(find.textContaining('Toko Buka'), findsWidgets);
      expect(find.textContaining('Toko Tutup'), findsWidgets);

      // 3. Verifikasi pencarian Bahasa Inggris bekerja pada log terjemahan
      LanguageService.instance.setEnglish(true);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'Store Open');
      await tester.pumpAndSettle();
      expect(find.textContaining('Store Open'), findsWidgets);
      LanguageService.instance.setEnglish(false);

      await tester.pumpWidget(const SizedBox.shrink());
      service.dispose();
    });
  });
}
