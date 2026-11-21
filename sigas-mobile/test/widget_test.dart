import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sigas_mobile/constants/app_colors.dart';
import 'package:sigas_mobile/constants/app_config.dart';
import 'package:sigas_mobile/models/incident_log.dart';
import 'package:sigas_mobile/models/kitchen_unit.dart';
import 'package:sigas_mobile/models/user_profile.dart';
import 'package:sigas_mobile/services/auth_service.dart';
import 'package:sigas_mobile/services/language_service.dart';
import 'package:sigas_mobile/services/notification_service.dart';
import 'package:sigas_mobile/services/sigas_service.dart';
import 'package:sigas_mobile/ui/screens/complete_profile_screen.dart';
import 'package:sigas_mobile/ui/screens/edit_business_profile_dialog.dart';
import 'package:sigas_mobile/ui/screens/history_tab.dart';
import 'package:sigas_mobile/ui/screens/home_tab.dart';
import 'package:sigas_mobile/ui/screens/login_screen.dart';
import 'package:sigas_mobile/ui/screens/main_navigation_screen.dart';
import 'package:sigas_mobile/ui/screens/qr_scanner_screen.dart';
import 'package:sigas_mobile/ui/screens/schedule_tab.dart';
import 'package:sigas_mobile/ui/screens/settings_tab.dart';
import 'package:sigas_mobile/ui/screens/verify_email_screen.dart';
import 'package:sigas_mobile/ui/widgets/emergency_contacts_dialog.dart';
import 'package:sigas_mobile/ui/widgets/emergency_sop_dialog.dart';
import 'package:sigas_mobile/ui/widgets/sensor_metrics_row.dart';
import 'package:sigas_mobile/ui/widgets/telemetry_chart_widget.dart';
import 'package:sigas_mobile/ui/widgets/wifi_setup_wizard_dialog.dart';
import 'package:sigas_mobile/utils/csv_exporter.dart';
import 'package:sigas_mobile/utils/pin_security.dart';
import 'package:sigas_mobile/utils/toast_translator.dart';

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

    test('SigasService.parseSafetyState maps telemetry safety levels & unpairUnit cleans state', () async {
      expect(SigasService.parseSafetyState('WARNING'), SystemSafetyState.warning);
      expect(SigasService.parseSafetyState('DANGER'), SystemSafetyState.emergency);
      expect(SigasService.parseSafetyState('EMERGENCY'), SystemSafetyState.emergency);
      expect(SigasService.parseSafetyState('SCHEDULED'), SystemSafetyState.scheduled);
      expect(SigasService.parseSafetyState('SCHEDULE_LOCKED'), SystemSafetyState.scheduled);
      expect(SigasService.parseSafetyState('NORMAL'), SystemSafetyState.normal);
      expect(SigasService.parseSafetyState(null), SystemSafetyState.normal);

      final service = SigasService(enableFirebase: false);
      addTearDown(service.dispose);
      service.attachUser(null, isGuest: true);
      expect(service.allUnits.length, 3);

      await service.unpairUnit(0);
      expect(service.allUnits.length, 2);

      await service.unpairUnit(0);
      await service.unpairUnit(0);
      expect(service.hasDevices, false);
      expect(service.incidentLogs.isEmpty, true);
      expect(service.schedules.isEmpty, true);
      expect(service.gasHistory.isEmpty, true);
    });

    testWidgets('LoginScreen displays Lupa Kata Sandi only in sign-in mode and opens reset dialog', (tester) async {
      SharedPreferences.setMockInitialValues({});
      LanguageService.instance.setEnglish(false);

      final auth = AuthService(enableFirebase: false);
      addTearDown(auth.dispose);

      expect(await auth.sendPasswordResetEmail('invalid'), 'Masukkan alamat email yang valid.');

      await tester.pumpWidget(
        MaterialApp(
          home: LoginScreen(
            authService: auth,
            onLoginSuccess: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Lupa Kata Sandi?'), findsOneWidget);

      // Saat berpindah ke tab Daftar Baru, tombol Lupa Kata Sandi disembunyikan
      await tester.tap(find.text('Daftar Baru'));
      await tester.pumpAndSettle();
      expect(find.text('Lupa Kata Sandi?'), findsNothing);

      // Kembali ke Masuk Akun dan buka dialog Reset Kata Sandi
      await tester.tap(find.text('Masuk Akun'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lupa Kata Sandi?'));
      await tester.pumpAndSettle();

      expect(find.text('Reset Kata Sandi'), findsOneWidget);
      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();
    });

    testWidgets('SettingsTab maintenance guide uses non-technical language', (tester) async {
      LanguageService.instance.setEnglish(false);
      final service = SigasService(enableFirebase: false);
      service.attachUser(null, isGuest: true);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SettingsTab(service: service),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Panduan Perawatan & Garansi Unit'));
      await tester.tap(find.text('Panduan Perawatan & Garansi Unit'));
      await tester.pumpAndSettle();

      expect(find.text('Garansi & Pemeliharaan'), findsOneWidget);
      expect(find.textContaining('MQ-6'), findsNothing);
      expect(find.textContaining('ventilasi sensor gas'), findsOneWidget);

      await tester.tap(find.text('Tutup'));
      await tester.pumpAndSettle();

      await tester.pumpWidget(const SizedBox.shrink());
      service.dispose();
    });

    test('SigasService persists paired devices in local cache across app restart until explicit unpair', () async {
      SharedPreferences.setMockInitialValues({});

      final s1 = SigasService(enableFirebase: false);
      s1.attachUser('uid-umkm-1', isGuest: false);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(s1.hasDevices, false);

      final pairErr = await s1.pairDeviceWithPin('U-07', '127127', customName: 'Kompor Utama');
      expect(pairErr, null);
      expect(s1.allUnits.length, 1);
      expect(s1.currentUnit.name, 'Kompor Utama');
      s1.dispose();

      // Simulasikan buka ulang app tanpa internet (hanya cache lokal)
      final s2 = SigasService(enableFirebase: false);
      s2.attachUser('uid-umkm-1', isGuest: false);
      await Future<void>.delayed(const Duration(milliseconds: 40));
      expect(s2.hasDevices, true);
      expect(s2.allUnits.length, 1);
      expect(s2.currentUnit.id, 'U-07');
      expect(s2.currentUnit.name, 'Kompor Utama');

      // Explicit unpair menghapus cache perangkat
      await s2.unpairUnit(0);
      expect(s2.hasDevices, false);
      s2.dispose();

      final s3 = SigasService(enableFirebase: false);
      s3.attachUser('uid-umkm-1', isGuest: false);
      await Future<void>.delayed(const Duration(milliseconds: 40));
      expect(s3.hasDevices, false);
      s3.dispose();
    });

    test('AuthService resolves distinct unregistered email vs wrong password vs Google account errors', () async {
      LanguageService.instance.setEnglish(false);
      final unregisteredAuth = AuthService(
        enableFirebase: false,
        emailLookupOverride: (_) async => 'not_found',
      );
      addTearDown(unregisteredAuth.dispose);
      final unregisteredMsg = await unregisteredAuth.resolveCredentialErrorMessage('baru@umkm.id');
      expect(unregisteredMsg.contains('belum terdaftar'), true);
      expect(unregisteredMsg.contains('Daftar Baru'), true);

      final googleAuth = AuthService(
        enableFirebase: false,
        emailLookupOverride: (_) async => 'google',
      );
      addTearDown(googleAuth.dispose);
      final googleMsg = await googleAuth.resolveCredentialErrorMessage('akun@gmail.com');
      expect(googleMsg.contains('Akun Google'), true);

      final wrongPassAuth = AuthService(
        enableFirebase: false,
        emailLookupOverride: (_) async => 'password',
      );
      addTearDown(wrongPassAuth.dispose);
      final wrongPassMsg = await wrongPassAuth.resolveCredentialErrorMessage('lama@umkm.id');
      expect(wrongPassMsg.contains('Kata sandi yang Anda masukkan salah'), true);
    });

    testWidgets('UserProfile completeness & CompleteProfileScreen let new/Google users customize owner name and business info', (tester) async {
      SharedPreferences.setMockInitialValues({});
      LanguageService.instance.setEnglish(false);

      // Profil Google lama tanpa nomor HP dianggap belum lengkap
      final incompleteLegacy = UserProfile.fromMap('u-g1', {
        'full_name': 'ProGamer99',
        'phone_number': '',
        'business_name': 'Kios Kuliner ProGamer99',
      });
      expect(incompleteLegacy.isProfileComplete, false);

      final auth = AuthService(enableFirebase: false);
      addTearDown(auth.dispose);
      expect(auth.isProfileComplete, false);

      await tester.pumpWidget(
        MaterialApp(
          home: CompleteProfileScreen(authService: auth),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Lengkapi Profil Usaha'), findsOneWidget);

      // Isi Nama Pemilik kustom, No WA, Nama Usaha, Kategori 'Lainnya', dan Alamat
      await tester.enterText(
        find.byWidgetPredicate(
          (w) => w is TextField && (w.decoration?.hintText?.contains('Budi Santoso') ?? false),
        ),
        'Siti Aminah',
      );
      await tester.enterText(
        find.byWidgetPredicate(
          (w) => w is TextField && (w.decoration?.hintText == '0812-3456-7890'),
        ),
        '0813-9999-1111',
      );
      await tester.enterText(
        find.byWidgetPredicate(
          (w) => w is TextField && (w.decoration?.hintText?.contains('Warung Rames') ?? false),
        ),
        'Dapur Soto Bu Siti',
      );

      // Pilih kategori Lainnya dan ketik manual
      await tester.ensureVisible(find.text('Warung Nasi / Warteg'));
      await tester.tap(find.text('Warung Nasi / Warteg'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lainnya').last);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byWidgetPredicate(
          (w) => w is TextField && (w.decoration?.hintText?.contains('Ketik jenis usaha') ?? false),
        ),
        'Warung Soto & Lontong',
      );
      await tester.enterText(
        find.byWidgetPredicate(
          (w) => w is TextField && (w.decoration?.hintText?.contains('Sentra Kuliner') ?? false),
        ),
        'Pasar Wage Blok C-12',
      );

      await tester.ensureVisible(find.text('Simpan & Masuk ke Beranda'));
      await tester.tap(find.text('Simpan & Masuk ke Beranda'));
      await tester.pumpAndSettle();

      expect(auth.isProfileComplete, true);
      expect(auth.userProfile?.fullName, 'Siti Aminah');
      expect(auth.userProfile?.businessName, 'Dapur Soto Bu Siti');
      expect(auth.userProfile?.businessCategory, 'Warung Soto & Lontong');

      await tester.pumpWidget(const SizedBox.shrink());
    });

    test('ToastTranslator translates cooking timer, pairing, alert, and schedule toasts to English', () {
      SharedPreferences.setMockInitialValues({});
      final lang = LanguageService.instance;
      lang.setEnglish(true);
      addTearDown(() => lang.setEnglish(false));

      expect(
        ToastTranslator.translateTitle('Timer Masak Dilanjutkan', lang),
        'Cooking Timer Resumed',
      );
      expect(
        ToastTranslator.translateMessage('Hitung mundur dilanjutkan dari 00:13.', lang),
        'Countdown resumed from 00:13.',
      );
      expect(
        ToastTranslator.translateTitle('Timer Masak Dijeda', lang),
        'Cooking Timer Paused',
      );
      expect(
        ToastTranslator.translateMessage('Hitung mundur dijeda sementara pada 02:45.', lang),
        'Countdown paused at 02:45.',
      );
      expect(
        ToastTranslator.translateTitle('Timer Masak Dimulai (1 mnt 30 dtk)', lang),
        'Cooking Timer Started (1m 30s)',
      );
      expect(
        ToastTranslator.translateTitle('Perangkat Diperbarui', lang),
        'Device Updated',
      );
      expect(
        ToastTranslator.translateMessage('Nama perangkat berhasil diubah menjadi "Dapur Utama".', lang),
        'Device name changed to "Dapur Utama".',
      );
      expect(
        ToastTranslator.translateTitle('DARURAT — Proteksi Gas Aktif!', lang),
        'EMERGENCY — Gas Protection Active!',
      );
      expect(
        ToastTranslator.translateMessage(
          'Unit U-01 mendeteksi kondisi kritis (520 PPM / 65.0°C). Katup diputus instan!',
          lang,
        ),
        'Unit U-01 detected critical levels (520 PPM / 65.0°C). Valve shut off immediately!',
      );
      expect(
        ToastTranslator.translateTitle('Sistem Siaga & Terkalibrasi', lang),
        'System Armed & Calibrated',
      );
      expect(
        ToastTranslator.translateMessage(
          'MQ-6 terkalibrasi, namun sensor suhu DHT22 belum terdeteksi.',
          lang,
        ),
        'Gas sensor calibrated, but the temperature sensor was not detected.',
      );

      lang.setEnglish(false);
      expect(
        ToastTranslator.translateTitle('Timer Masak Dilanjutkan', lang),
        'Timer Masak Dilanjutkan',
      );
    });

    testWidgets('SettingsTab displays English business category, LPG type, and default location when set to EN', (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      LanguageService.instance.setEnglish(true);
      addTearDown(() => LanguageService.instance.setEnglish(false));

      final auth = AuthService(enableFirebase: false);
      auth.signInAsGuest();
      await auth.updateUserProfile(
        auth.userProfile!.copyWith(
          fullName: 'Budi Santoso',
          businessName: 'Pasta Restaurant',
          businessCategory: 'Street Food / Kios Gerobak',
          locationAddress: 'Sentra Kuliner Purwokerto Selatan, Kios No. 03',
          phoneNumber: '0812-3456-7890',
          lpgType: 'LPG Komersial 50 kg',
          lpgCount: 2,
        ),
      );

      final service = SigasService(enableFirebase: false);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SettingsTab(service: service, authService: auth),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Pasta Restaurant'), findsOneWidget);
      expect(find.textContaining('Street Food / Cart'), findsOneWidget);
      expect(find.textContaining('Street Food / Kios Gerobak'), findsNothing);
      expect(find.textContaining('South Purwokerto SME Culinary Center, Stall No. 03'), findsOneWidget);
      expect(find.textContaining('Commercial LPG 50 kg • 2 Active Tanks'), findsOneWidget);

      // Pastikan kategori custom tetap tampil apa adanya tanpa rusak oleh translasi
      await auth.updateUserProfile(
        auth.userProfile!.copyWith(
          fullName: 'Budi Santoso',
          businessName: 'Pasta Restaurant',
          businessCategory: 'Bakery & Pastry',
          locationAddress: 'Jl. Merdeka No. 12',
          phoneNumber: '0812-3456-7890',
          lpgType: 'LPG 3 kg (Melon)',
          lpgCount: 2,
        ),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SettingsTab(service: service, authService: auth),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Bakery & Pastry • Jl. Merdeka No. 12'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      service.dispose();
      auth.dispose();
    });

    testWidgets('EmergencyContactsDialog launches tel: URIs for 113, 135, 119, and support numbers', (WidgetTester tester) async {
      LanguageService.instance.setEnglish(false);
      expect(EmergencyContactsDialog.buildTelUri('113'), Uri.parse('tel:113'));
      expect(
        EmergencyContactsDialog.buildTelUri('0812-9900-7442'),
        Uri.parse('tel:081299007442'),
      );

      final dialed = <Uri>[];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EmergencyContactsDialog(
              onDialUri: (uri) async {
                dialed.add(uri);
                return true;
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final callButtons = find.text('Panggil');
      expect(callButtons, findsAtLeastNWidgets(4));

      // Ketuk Panggil Damkar (113), Pertamina (135), Ambulans (119), Teknis (081299007442)
      for (int i = 0; i < 4; i++) {
        await tester.ensureVisible(callButtons.at(i));
        await tester.tap(callButtons.at(i));
        await tester.pumpAndSettle();
      }

      expect(dialed, [
        Uri.parse('tel:113'),
        Uri.parse('tel:135'),
        Uri.parse('tel:119'),
        Uri.parse('tel:081299007442'),
      ]);

      await tester.pumpWidget(const SizedBox.shrink());
    });

    test('CsvExporter writes real UTF-8 .csv file on disk', () async {
      final tempDir = await Directory.systemTemp.createTemp('sigas_csv_unit_');
      addTearDown(() {
        if (tempDir.existsSync()) {
          tempDir.deleteSync(recursive: true);
        }
      });

      final file = await CsvExporter.saveCsvFile(
        'ID,Pesan\n1,"Tes 68°C"\n',
        isEnglish: false,
        customDirectoryPath: tempDir.path,
        timestamp: DateTime(2026, 11, 20, 10, 15, 30),
      );
      expect(file.existsSync(), true);
      expect(file.path.endsWith('sigas_laporan_insiden_20261120_101530.csv'), true);
      expect(file.readAsStringSync(), contains('Tes 68°C'));
    });

    testWidgets('HistoryTab export dialog shows saved .csv path and opens share action', (WidgetTester tester) async {
      LanguageService.instance.setEnglish(false);
      final tempDir = Directory.systemTemp.createTempSync('sigas_csv_widget_');
      addTearDown(() {
        if (tempDir.existsSync()) {
          tempDir.deleteSync(recursive: true);
        }
      });

      final service = SigasService(enableFirebase: false);
      service.attachUser(null, isGuest: true);

      File? sharedFile;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HistoryTab(
              service: service,
              onExportCsvFile: (csvData, isEn) async {
                final f = File('${tempDir.path}${Platform.pathSeparator}sigas_export_test.csv');
                f.writeAsStringSync('\uFEFF$csvData');
                return f;
              },
              onShareCsvFile: (file, _) async {
                sharedFile = file;
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Ekspor CSV'));
      await tester.pumpAndSettle();

      expect(find.text('Bagikan (.csv)'), findsOneWidget);
      await tester.tap(find.text('Bagikan (.csv)'));
      await tester.pumpAndSettle();

      expect(sharedFile, isNotNull);
      expect(sharedFile!.existsSync(), true);
      expect(sharedFile!.path.endsWith('.csv'), true);
      expect(sharedFile!.readAsStringSync(), contains('ID Kejadian'));

      await tester.tap(find.text('Tutup'));
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox.shrink());
      service.dispose();
    });

    test('NotificationService & SigasService dispatch emergency and warning system notifications including FCM payloads', () async {
      LanguageService.instance.setEnglish(false);
      final captured = <Map<String, String>>[];
      NotificationService.instance.resetThrottleForTest();
      NotificationService.instance.testNotificationSink = (id, title, body, channelId) async {
        captured.add({
          'id': id.toString(),
          'title': title,
          'body': body,
          'channelId': channelId,
        });
      };
      addTearDown(() {
        NotificationService.instance.testNotificationSink = null;
        NotificationService.instance.resetThrottleForTest();
      });

      final service = SigasService(enableFirebase: false, enableNotifications: true);
      service.attachUser(null, isGuest: true);

      service.applyScenario('warning');
      await Future<void>.delayed(Duration.zero);
      expect(captured.last['channelId'], NotificationService.warningChannelId);
      expect(captured.last['title'], contains('Waspada'));

      service.applyScenario('danger_gas');
      await Future<void>.delayed(Duration.zero);
      expect(captured.last['channelId'], NotificationService.emergencyChannelId);
      expect(captured.last['title'], contains('DARURAT'));
      expect(captured.last['body'], contains('680 PPM'));

      await NotificationService.instance.handleRemoteMessage(
        const RemoteMessage(
          data: {
            'type': 'EMERGENCY',
            'unit_id': 'U-09',
            'unit_name': 'Dapur Utama',
            'gas_ppm': '620',
            'temperature': '45.5',
          },
        ),
        fromBackground: true,
      );
      expect(captured.last['channelId'], NotificationService.emergencyChannelId);
      expect(captured.last['title'], contains('U-09'));

      service.dispose();
    });

    test('IncidentLog parses autonomous ESP32 hardware logs, UTC timestamps, and sub-history linkage', () {
      final nowUtc = DateTime.now().toUtc();
      final hwLog = IncidentLog.fromJson({
        'id': 'hw-1763612000-1',
        'unit_id': 'U-01',
        'unit_name': 'SIGAS Unit U-01',
        'type': 'schedule',
        'title': 'Jadwal Bertindak — Toko Tutup (Katup Ditutup)',
        'description': 'Di luar jam operasional (06:00-21:00). Sistem mengunci aliran gas otomatis.',
        'time_str': '21:00 - Perangkat',
        'timestamp': nowUtc.toIso8601String(),
        'valve_status': 'TERKUNCI TUTUP',
        'schedule_role': 'action_close',
        'parent_log_id': 'log-sched-setting-9',
      });

      expect(hwLog.type, IncidentType.schedule);
      expect(hwLog.isScheduleCloseAction, true);
      expect(hwLog.parentLogId, 'log-sched-setting-9');
      expect(hwLog.timestamp.isUtc, false); // dikonversi ke zona waktu lokal ponsel
      expect(hwLog.timeStr, contains('- Hari ini'));

      // Uji fallback numeric server_ts bila timestamp ISO kosong
      final epochLog = IncidentLog.fromJson({
        'id': 'hw-2',
        'type': 'danger',
        'server_ts': nowUtc.millisecondsSinceEpoch,
        'title': 'DARURAT — Pemutusan Otomatis',
      });
      expect(epochLog.type, IncidentType.danger);
      expect(epochLog.timestamp.year, nowUtc.toLocal().year);
    });

    test('PinSecurity SHA-256 verification, SigasService access roles, and evaluateOwnershipTransfer', () {
      final hash1 = PinSecurity.hashPin('u-01', '123456');
      final hash2 = PinSecurity.hashPin('U-01', '123456');
      expect(hash1.length, 64);
      expect(hash1, hash2);
      expect(
        PinSecurity.verifyPin(
          unitId: 'U-01',
          inputPin: '123456',
          storedPinHash: hash1,
        ),
        true,
      );
      expect(
        PinSecurity.verifyPin(
          unitId: 'U-01',
          inputPin: '654321',
          storedPinHash: hash1,
        ),
        false,
      );
      expect(
        PinSecurity.verifyPin(
          unitId: 'U-01',
          inputPin: '123456',
          storedPinHash: null,
          legacyPlainPin: '123456',
        ),
        true,
      );

      // Uji akses Pemilik vs Karyawan (multi-user access rules)
      final unclaimed = SigasService.evaluateUnitAccess(
        requesterUid: 'user-a',
        existingOwnerUid: '',
        allowStaffPairing: false,
        unitId: 'U-01',
      );
      expect(unclaimed.allowed, true);
      expect(unclaimed.role, 'OWNER');

      final blocked = SigasService.evaluateUnitAccess(
        requesterUid: 'user-b',
        existingOwnerUid: 'user-a',
        allowStaffPairing: false,
        unitId: 'U-01',
      );
      expect(blocked.allowed, false);
      expect(blocked.errorMessage, contains('Izinkan Akses Karyawan'));

      final staffAllowed = SigasService.evaluateUnitAccess(
        requesterUid: 'user-b',
        existingOwnerUid: 'user-a',
        allowStaffPairing: true,
        unitId: 'U-01',
      );
      expect(staffAllowed.allowed, true);
      expect(staffAllowed.role, 'STAFF');

      // Uji aturan pindah kepemilikan (transfer role Owner <-> Staff)
      expect(
        SigasService.evaluateOwnershipTransfer(
          currentUid: 'user-b',
          cloudOwnerUid: 'user-a',
          targetUid: 'user-b',
          targetIsMember: true,
        ).allowed,
        false,
      );
      expect(
        SigasService.evaluateOwnershipTransfer(
          currentUid: 'user-a',
          cloudOwnerUid: 'user-a',
          targetUid: 'user-c',
          targetIsMember: false,
        ).allowed,
        false,
      );
      expect(
        SigasService.evaluateOwnershipTransfer(
          currentUid: 'user-a',
          cloudOwnerUid: 'user-a',
          targetUid: 'user-b',
          targetIsMember: true,
        ).allowed,
        true,
      );
    });

    test('Optimistic manual valve and cooking timer resist stale telemetry bounce/cancel until confirmed', () {
      final service = SigasService(enableFirebase: false);
      service.setUnitsForTest([
        KitchenUnit(
          id: 'U-01',
          name: 'Dapur Uji',
          category: 'LPG',
          gasPpm: 25.0,
          temperature: 27.0,
          humidity: 60.0,
          valveStatus: ValveStatus.open,
          safetyState: SystemSafetyState.normal,
          isConnected: true,
          lastUpdated: DateTime.now(),
        ),
      ]);

      // 1. User menutup katup manual -> paket telemetri lama ('OPEN') tiba 0.5s kemudian tidak boleh memantul balik
      expect(service.toggleValveManual(), true);
      expect(service.currentUnit.valveStatus, ValveStatus.closed);

      service.applyTelemetryPayloadForTest('U-01', {
        'gas_ppm': 26.0,
        'temperature': 27.2,
        'humidity': 60.0,
        'valve_state': 'OPEN',
        'safety_state': 'NORMAL',
        'is_online': true,
        'timer_active': false,
        'timer_remaining_sec': 0,
      });
      expect(service.currentUnit.valveStatus, ValveStatus.closed);

      // Saat ESP32 mengonfirmasi 'CLOSED', status tetap closed dan guard dilepas
      service.applyTelemetryPayloadForTest('U-01', {
        'gas_ppm': 26.0,
        'temperature': 27.2,
        'humidity': 60.0,
        'valve_state': 'CLOSED',
        'safety_state': 'MANUAL_OVERRIDE',
        'is_online': true,
        'timer_active': false,
        'timer_remaining_sec': 0,
      });
      expect(service.currentUnit.valveStatus, ValveStatus.closed);

      // 2. User memulai timer 15 detik dari posisi tertutup -> telemetri lama (timer_active: false) tidak boleh meng-cancel
      service.startCookingTimer(15);
      expect(service.currentUnit.timerActive, true);
      expect(service.currentUnit.timerRemainingSec, 15);
      expect(service.currentUnit.valveStatus, ValveStatus.open);

      service.applyTelemetryPayloadForTest('U-01', {
        'gas_ppm': 26.0,
        'temperature': 27.2,
        'humidity': 60.0,
        'valve_state': 'CLOSED',
        'safety_state': 'MANUAL_OVERRIDE',
        'is_online': true,
        'timer_active': false,
        'timer_paused': false,
        'timer_remaining_sec': 0,
      });
      expect(service.currentUnit.timerActive, true);
      expect(service.currentUnit.timerRemainingSec, 15);
      expect(service.currentUnit.valveStatus, ValveStatus.open);

      // Konfirmasi ESP32 timer aktif -> tersinkron mulus & log tercatat di kategori timer
      service.applyTelemetryPayloadForTest('U-01', {
        'gas_ppm': 26.0,
        'temperature': 27.2,
        'humidity': 60.0,
        'valve_state': 'OPEN',
        'safety_state': 'NORMAL',
        'is_online': true,
        'timer_active': true,
        'timer_paused': false,
        'timer_remaining_sec': 14,
        'timer_target_sec': 15,
      });
      expect(service.currentUnit.timerActive, true);
      expect(service.currentUnit.timerRemainingSec, 14);
      expect(service.incidentLogs.first.type, IncidentType.timer);

      // 3. Darurat gas K3 dari hardware selalu mengalahkan pending optimistik seketika
      service.applyTelemetryPayloadForTest('U-01', {
        'gas_ppm': 480.0,
        'temperature': 30.0,
        'humidity': 60.0,
        'valve_state': 'CLOSED',
        'safety_state': 'DANGER',
        'is_online': true,
        'timer_active': false,
        'timer_remaining_sec': 0,
      });
      expect(service.currentUnit.safetyState, SystemSafetyState.emergency);
      expect(service.currentUnit.valveStatus, ValveStatus.closed);
      expect(service.currentUnit.timerActive, false);

      service.dispose();
    });

    testWidgets('ScheduleTab +1m button fits narrow mobile screen without overflow and HistoryTab filters Timer category', (tester) async {
      LanguageService.instance.setEnglish(false);
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final service = SigasService(enableFirebase: false);
      service.attachUser(null, isGuest: true);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ScheduleTab(service: service),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final plusBtn = find.text('+1m');
      expect(plusBtn, findsOneWidget);
      final plusRect = tester.getRect(plusBtn);
      expect(plusRect.right, lessThanOrEqualTo(360.0));
      expect(plusRect.left, greaterThan(0.0));

      // Uji kategori riwayat baru ('Timer') beserta kompatibilitas log lama bertipe 'schedule' berlabel Timer Masak
      final legacyTimerLog = IncidentLog.fromJson({
        'id': 'hw-legacy-timer-1',
        'type': 'schedule',
        'title': 'Timer Masak Selesai — Auto Cut-Off',
        'description': 'Hitung mundur timer masak mencapai 00:00 pada unit U-01. Aliran gas ditutup otomatis.',
        'valve_status': 'TERKUNCI TUTUP',
      });
      expect(legacyTimerLog.type, IncidentType.timer);
      expect(legacyTimerLog.categoryLabel, 'Timer');

      service.startCookingTimer(300);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HistoryTab(service: service),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.widgetWithText(FilterChip, 'Semua'), findsOneWidget);
      expect(find.widgetWithText(FilterChip, 'Darurat'), findsOneWidget);
      expect(find.widgetWithText(FilterChip, 'Timer'), findsOneWidget);
      expect(find.widgetWithText(FilterChip, 'Jadwal'), findsOneWidget);
      expect(find.widgetWithText(FilterChip, 'Manual'), findsOneWidget);

      await tester.tap(find.widgetWithText(FilterChip, 'Timer'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Timer Masak Dimulai'), findsOneWidget);

      service.dispose();
    });

    testWidgets('English locale formats AM/PM clocks and translates day names across HistoryTab & ScheduleTab while keeping 24h ID', (tester) async {
      final lang = LanguageService.instance;
      addTearDown(() => lang.setEnglish(false));

      // 1. Cek unit logic helper ID (24 jam + hari Indonesia) vs EN (AM/PM + hari Inggris)
      lang.setEnglish(false);
      expect(lang.formatClock('07:10'), '07:10');
      expect(lang.formatClock('20:00'), '20:00');
      expect(lang.formatLogTimestamp('16:25 - Hari ini'), '16:25 - Hari ini');
      expect(lang.translateDaysInText('(Sen, Sel, Rab, Sab, Min)'), '(Sen, Sel, Rab, Sab, Min)');

      lang.setEnglish(true);
      expect(lang.formatClock('00:00'), '12:00 AM');
      expect(lang.formatClock('07:10'), '7:10 AM');
      expect(lang.formatClock('12:00'), '12:00 PM');
      expect(lang.formatClock('20:00'), '8:00 PM');
      expect(lang.formatLogTimestamp('16:25 - Hari ini'), '4:25 PM - Today');
      expect(lang.formatLogTimestamp('06:00 - Kemarin'), '6:00 AM - Yesterday');
      expect(lang.translateDaysInText('(Sen, Sel, Rab, Sab, Min)'), '(Mon, Tue, Wed, Sat, Sun)');
      // Pastikan '15 mins' tidak rusak oleh kata 'Min'
      expect(lang.translateDaysInText('15 mins'), '15 mins');

      // 2. Uji ToastTranslator untuk jadwal pakai AM/PM saat EN (aktif & sinkron cloud)
      expect(
        ToastTranslator.translateMessage('Jadwal jam operasional 07:10–20:00 berhasil disimpan & diaktifkan.', lang),
        'Operating schedule (7:10 AM–8:00 PM) saved & activated.',
      );
      expect(
        ToastTranslator.translateMessage('Jadwal jam operasional 12:10 - 18:30 berhasil disimpan & disinkronkan.', lang),
        'Operating schedule (12:10 PM - 6:30 PM) saved & synced.',
      );
      expect(ToastTranslator.translateTitle('Akses Dibatasi', lang), 'Access Restricted');
      expect(
        ToastTranslator.translateMessage('Hanya Pemilik unit yang dapat mengubah nama dan ikon perangkat.', lang),
        'Only the unit Owner can rename or change the device icon.',
      );
      expect(ToastTranslator.translateTitle('Kepemilikan Dipindahkan', lang), 'Ownership Transferred');
      expect(ToastTranslator.translateTitle('Akses Unit Dicabut', lang), 'Unit Access Revoked');
      expect(
        ToastTranslator.translateTitle('Gagal Sinkronisasi Jadwal ke Cloud', lang),
        'Schedule Sync Failed',
      );
      expect(
        ToastTranslator.translateTitle('Gagal Menonaktifkan Jadwal di Cloud', lang),
        'Failed to Disable Schedule',
      );

      // 3. Uji HistoryTab & ScheduleTab terjemahan hari + jam AM/PM secara langsung pada UI
      final service = SigasService(enableFirebase: false);
      service.attachUser(null, isGuest: true);
      service.saveOperatingHours('07:10', '20:00', const ['Sen', 'Sel', 'Rab', 'Sab', 'Min'], enabled: true);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HistoryTab(service: service),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('(Mon, Tue, Wed, Sat, Sun)'), findsOneWidget);
      expect(find.textContaining('7:10 AM'), findsWidgets);
      expect(find.textContaining('8:00 PM'), findsWidgets);
      expect(find.textContaining('Sen, Sel'), findsNothing);
      expect(find.textContaining('Hari ini'), findsNothing);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ScheduleTab(service: service),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('7:10 AM'), findsWidgets);
      expect(find.text('8:00 PM'), findsWidgets);

      // Saat dikembalikan ke Bahasa Indonesia, kembali 24-jam & hari Indonesia
      lang.setEnglish(false);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HistoryTab(service: service),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('(Sen, Sel, Rab, Sab, Min)'), findsOneWidget);
      expect(find.textContaining('07:10'), findsWidgets);
      expect(find.textContaining('20:00'), findsWidgets);
      expect(find.textContaining('AM'), findsNothing);

      service.dispose();
    });

    testWidgets('SettingsTab displays Change Password & Delete Account for email users and Guest switch CTA for guests + cleanupUserData removes local caches', (tester) async {
      LanguageService.instance.setEnglish(false);
      SharedPreferences.setMockInitialValues({
        'sigas_cached_devices_uid-email-1': '[{"id":"U-01","name":"Dapur A"}]',
        'sigas_gas_history_uid-email-1_U-01': '{"points":[25.0,26.0]}',
        'sigas_selected_unit_uid-email-1': 'U-01',
      });

      // 1. Validasi aturan ganti kata sandi
      expect(
        AuthService.validatePasswordChangeInputs(currentPassword: '', newPassword: 'newpass123'),
        isNotNull,
      );
      expect(
        AuthService.validatePasswordChangeInputs(currentPassword: 'oldpass123', newPassword: '123'),
        isNotNull,
      );
      expect(
        AuthService.validatePasswordChangeInputs(currentPassword: 'same123', newPassword: 'same123'),
        isNotNull,
      );
      expect(
        AuthService.validatePasswordChangeInputs(
          currentPassword: 'oldpass123',
          newPassword: 'newpass123',
          confirmPassword: 'different999',
        ),
        isNotNull,
      );
      expect(
        AuthService.validatePasswordChangeInputs(
          currentPassword: 'oldpass123',
          newPassword: 'newpass123',
          confirmPassword: 'newpass123',
        ),
        isNull,
      );

      // 2. Uji Mode Tamu pada SettingsTab -> muncul badge Simulasi & tombol masuk akun asli, tanpa Ganti Sandi / Hapus Akun
      final guestAuth = AuthService(enableFirebase: false);
      guestAuth.signInAsGuest();
      final sigas = SigasService(enableFirebase: false);
      sigas.attachUser(null, isGuest: true);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SettingsTab(service: sigas, authService: guestAuth),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Simulasi'), findsOneWidget);
      expect(find.text('Masuk / Daftar Akun Asli'), findsOneWidget);
      expect(find.text('Ganti Kata Sandi'), findsNothing);
      expect(find.text('Hapus Akun'), findsNothing);

      // 3. Uji Akun Email Terdaftar pada SettingsTab -> muncul Ganti Kata Sandi & Hapus Akun serta dialog konfirmasinya
      final emailAuth = AuthService(enableFirebase: false)
        ..testHasPasswordProviderOverride = true
        ..testIsGoogleUserOverride = false
        ..testProfileOverride = UserProfile(
          uid: 'uid-email-1',
          fullName: 'Siti Rahma',
          phoneNumber: '08123456789',
          email: 'siti@warung.id',
          businessName: 'Soto Bu Siti',
          businessCategory: 'Warung Nasi / Warteg',
          locationAddress: 'Jl. Merdeka No. 10',
          lpgType: 'LPG 3 kg',
          lpgCount: 2,
          isProfileComplete: true,
          updatedAt: DateTime(2026, 11, 20),
        );

      sigas.attachUser('uid-email-1', isGuest: false);
      sigas.setUnitsForTest([
        KitchenUnit(
          id: 'U-01',
          name: 'Soto Bu Siti',
          category: 'LPG 3 kg',
          gasPpm: 40,
          temperature: 28,
          humidity: 60,
          valveStatus: ValveStatus.open,
          safetyState: SystemSafetyState.normal,
          isConnected: true,
          lastUpdated: DateTime.now(),
        ),
      ]);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SettingsTab(service: sigas, authService: emailAuth),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Ganti Kata Sandi'), findsOneWidget);
      expect(find.text('Hapus Akun'), findsOneWidget);

      await tester.tap(find.text('Ganti Kata Sandi'));
      await tester.pumpAndSettle();
      expect(find.text('Kata Sandi Saat Ini'), findsOneWidget);
      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Hapus Akun'));
      await tester.pumpAndSettle();
      expect(find.text('Hapus Akun Permanen?'), findsOneWidget);
      expect(find.text('Masukkan Kata Sandi untuk Konfirmasi'), findsOneWidget);
      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();

      // 4. Uji Akun Google-linked Email (seperti login Google di email yang pernah terdaftar) ->
      //    harus menampilkan "Atur Ulang Sandi" tanpa "Kata Sandi Saat Ini", & Hapus Akun tanpa kolom password
      final googleLinkedAuth = AuthService(enableFirebase: false)
        ..testHasPasswordProviderOverride = true
        ..testIsGoogleUserOverride = true
        ..testProfileOverride = UserProfile(
          uid: 'uid-google-linked-1',
          fullName: 'Agus',
          phoneNumber: '08123456789',
          email: 'editorvideo.0223@gmail.com',
          businessName: 'Warung Agus',
          businessCategory: 'Warung Nasi / Warteg',
          locationAddress: 'Jl. Melati No. 5',
          lpgType: 'LPG 3 kg',
          lpgCount: 1,
          isProfileComplete: true,
          updatedAt: DateTime(2026, 11, 20),
        );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SettingsTab(service: sigas, authService: googleLinkedAuth),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Ganti Kata Sandi'), findsNothing);
      expect(find.text('Atur Ulang Sandi'), findsOneWidget);
      await tester.tap(find.text('Atur Ulang Sandi'));
      await tester.pumpAndSettle();
      expect(find.text('Kata Sandi Saat Ini'), findsNothing);
      expect(find.text('Verifikasi Google & Simpan'), findsOneWidget);
      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Hapus Akun'));
      await tester.pumpAndSettle();
      expect(find.text('Masukkan Kata Sandi untuk Konfirmasi'), findsNothing);
      expect(find.textContaining('verifikasi ulang dengan Akun Google'), findsOneWidget);
      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();

      // 5. Uji Akun Google Murni (!hasPasswordProvider) -> tidak ada tombol ganti/reset sandi, hanya info Google + Hapus Akun
      final pureGoogleAuth = AuthService(enableFirebase: false)
        ..testHasPasswordProviderOverride = false
        ..testIsGoogleUserOverride = true
        ..testProfileOverride = UserProfile(
          uid: 'uid-google-pure-1',
          fullName: 'Rina',
          phoneNumber: '08123456789',
          email: 'rina@gmail.com',
          businessName: 'Kedai Rina',
          businessCategory: 'Kedai Kopi / Kafe',
          locationAddress: 'Jl. Kenanga No. 2',
          lpgType: 'LPG 3 kg',
          lpgCount: 1,
          isProfileComplete: true,
          updatedAt: DateTime(2026, 11, 20),
        );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SettingsTab(service: sigas, authService: pureGoogleAuth),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Ganti Kata Sandi'), findsNothing);
      expect(find.text('Atur Ulang Sandi'), findsNothing);
      expect(find.textContaining('Keamanan sandi dikelola Akun Google'), findsOneWidget);
      expect(find.text('Hapus Akun'), findsOneWidget);

      // 6. Uji cleanup sebelum penghapusan akun membersihkan seluruh unit & cache SharedPreferences
      await sigas.cleanupUserDataBeforeAccountDelete('uid-email-1');
      final prefs = await SharedPreferences.getInstance();
      expect(sigas.hasDevices, false);
      expect(sigas.gasHistory.isEmpty, true);
      expect(prefs.getString('sigas_cached_devices_uid-email-1'), isNull);
      expect(prefs.getString('sigas_gas_history_uid-email-1_U-01'), isNull);
      expect(prefs.getString('sigas_selected_unit_uid-email-1'), isNull);

      guestAuth.dispose();
      emailAuth.dispose();
      googleLinkedAuth.dispose();
      pureGoogleAuth.dispose();
      sigas.dispose();
    });

    testWidgets('HomeTab shows Mode Simulasi banner in Guest Mode and hides it for real accounts', (tester) async {
      LanguageService.instance.setEnglish(false);
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      bool switchTriggered = false;
      final service = SigasService(enableFirebase: false);
      service.attachUser(null, isGuest: true);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HomeTab(
              service: service,
              onSwitchToRealAccount: () => switchTriggered = true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Mode Simulasi / Tamu Aktif'), findsOneWidget);
      expect(find.textContaining('Warung Rames'), findsWidgets);

      await tester.tap(find.text('Masuk Akun Asli'));
      await tester.pumpAndSettle();
      expect(switchTriggered, true);

      // Akun manusia asli tidak boleh menampilkan banner Mode Simulasi
      service.attachUser('real-user-1', isGuest: false);
      service.setUnitsForTest([
        KitchenUnit(
          id: 'U-01',
          name: 'Dapur Fisik',
          category: 'LPG 3 kg',
          gasPpm: 25,
          temperature: 27,
          humidity: 60,
          valveStatus: ValveStatus.open,
          safetyState: SystemSafetyState.normal,
          isConnected: true,
          lastUpdated: DateTime.now(),
        ),
      ]);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HomeTab(
              service: service,
              onSwitchToRealAccount: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Mode Simulasi / Tamu Aktif'), findsNothing);

      service.dispose();
    });

    testWidgets('gasHistory persists beyond 20 points across sessions and TelemetryChartWidget displays trend label', (tester) async {
      SharedPreferences.setMockInitialValues({});
      LanguageService.instance.setEnglish(false);

      final serviceA = SigasService(enableFirebase: false);
      serviceA.attachUser('trend-user-1', isGuest: false);
      serviceA.setUnitsForTest([
        KitchenUnit(
          id: 'U-01',
          name: 'Dapur Tren',
          category: 'LPG 3 kg',
          gasPpm: 25,
          temperature: 27,
          humidity: 60,
          valveStatus: ValveStatus.open,
          safetyState: SystemSafetyState.normal,
          isConnected: true,
          lastUpdated: DateTime.now(),
        ),
      ]);

      for (int i = 0; i < 35; i++) {
        serviceA.applyTelemetryPayloadForTest('U-01', {
          'gas_ppm': 30.0 + i,
          'temperature': 28.0,
          'humidity': 62.0,
          'valve_state': 'OPEN',
          'safety_state': 'NORMAL',
          'is_online': true,
        });
      }
      expect(serviceA.gasHistory.length, 35);

      for (int i = 35; i < 130; i++) {
        serviceA.applyTelemetryPayloadForTest('U-01', {
          'gas_ppm': 30.0 + (i % 50),
          'temperature': 28.0,
          'humidity': 62.0,
          'valve_state': 'OPEN',
          'safety_state': 'NORMAL',
          'is_online': true,
        });
      }
      expect(serviceA.gasHistory.length, SigasService.maxGasHistoryPoints);
      await serviceA.flushGasHistoryForTest('U-01');
      final expectedSnapshot = List<double>.from(serviceA.gasHistory);
      serviceA.dispose();

      // Simulasi sesi baru membaca ulang tren panjang dari SharedPreferences
      final serviceB = SigasService(enableFirebase: false);
      serviceB.attachUser('trend-user-1', isGuest: false);
      serviceB.setUnitsForTest([
        KitchenUnit(
          id: 'U-01',
          name: 'Dapur Tren',
          category: 'LPG 3 kg',
          gasPpm: 0,
          temperature: 0,
          humidity: 0,
          valveStatus: ValveStatus.open,
          safetyState: SystemSafetyState.normal,
          isConnected: false,
          lastUpdated: DateTime.now(),
        ),
      ]);
      await serviceB.loadGasHistoryForUnitForTest('U-01');
      expect(serviceB.gasHistory.length, SigasService.maxGasHistoryPoints);
      expect(serviceB.gasHistory, expectedSnapshot);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TelemetryChartWidget(
              history: serviceB.gasHistory,
              currentPpm: 45,
              unitName: 'U-01 • Dapur Tren',
              historyStartTime: serviceB.gasHistoryStartTime,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Tren Konsentrasi Gas'), findsOneWidget);
      expect(find.textContaining('120 sampel tersimpan'), findsOneWidget);

      serviceB.dispose();
    });

    testWidgets('WifiSetupWizardDialog walks through 4 clean steps without sigasiot default prompt in ID & EN', (tester) async {
      final lang = LanguageService.instance;
      addTearDown(() => lang.setEnglish(false));
      lang.setEnglish(false);

      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final emptyRealService = SigasService(enableFirebase: false);
      emptyRealService.attachUser('new-buyer-1', isGuest: false);
      await tester.pump(const Duration(milliseconds: 50));

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HomeTab(service: emptyRealService),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Buka wizard langsung dari halaman pairing awal (Zero Devices View)
      await tester.tap(find.textContaining('Setup Wi-Fi Unit (192.168.4.1)'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Setup Wi-Fi Unit SIGAS'), findsOneWidget);
      expect(find.text('Aktifkan Mode Setup di Unit SIGAS'), findsOneWidget);
      expect(find.text('sigasiot'), findsNothing);
      expect(find.text('12345678'), findsNothing);

      await tester.tap(find.text('Lanjut'));
      await tester.pumpAndSettle();
      expect(find.text('SIGAS-Setup'), findsOneWidget);
      expect(find.text('sigas123'), findsOneWidget);

      await tester.tap(find.text('Lanjut'));
      await tester.pumpAndSettle();
      expect(find.text('192.168.4.1'), findsWidgets);
      expect(find.text('Buka http://192.168.4.1 di Browser'), findsOneWidget);

      await tester.tap(find.text('Lanjut'));
      await tester.pumpAndSettle();
      expect(find.text('Tunggu Online & Hubungkan Alat'), findsOneWidget);
      expect(find.text('Lanjut Hubungkan Alat'), findsOneWidget);

      // Lanjut Hubungkan Alat menutup wizard & membuka modal Manual Pairing
      await tester.tap(find.text('Lanjut Hubungkan Alat'));
      await tester.pumpAndSettle();
      expect(find.text('Hubungkan Sekarang'), findsOneWidget);

      // Tutup bottom sheet Manual Pairing sebelum menguji dialog Bahasa Inggris
      Navigator.of(tester.element(find.text('Hubungkan Sekarang'))).pop();
      await tester.pumpAndSettle();

      // Uji lokalisasi bahasa Inggris di dialog standalone tanpa overflow
      lang.setEnglish(true);
      await tester.pumpWidget(
        MaterialApp(
          key: const ValueKey('en_wizard_app'),
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => WifiSetupWizardDialog.show(context),
                  child: const Text('Open Wizard'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open Wizard'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('SIGAS Unit Wi-Fi Setup'), findsOneWidget);
      expect(find.text('Activate Setup Mode on SIGAS Unit'), findsOneWidget);
      expect(find.text('sigasiot'), findsNothing);

      emptyRealService.dispose();
    });

    testWidgets('HomeTab device management sheet shows full unit names without overflow and security modal reflects fixed factory PIN', (tester) async {
      LanguageService.instance.setEnglish(false);
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final service = SigasService(enableFirebase: false);
      service.attachUser(null, isGuest: true);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HomeTab(service: service),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Buka Kelola Perangkat Saya lewat kartu unit
      await tester.tap(find.text('Warung Rames'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Kelola Perangkat Saya'), findsOneWidget);

      // Buka modal Akses & Peran (ikon perisai pertama) -> tidak ada lagi input Ganti PIN
      await tester.tap(find.byIcon(Icons.shield_outlined).first);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('PIN Keamanan Tetap Bawaan Alat'), findsOneWidget);
      expect(find.text('Ganti PIN Keamanan Alat (6 Digit)'), findsNothing);
      expect(find.text('Simpan PIN Keamanan Baru'), findsNothing);

      service.dispose();
    });

    testWidgets('Staff role cannot edit unit name or icon in HomeTab or SigasService', (tester) async {
      LanguageService.instance.setEnglish(false);
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final staffService = SigasService(enableFirebase: false);
      staffService.attachUser('staff-uid-1', isGuest: false);
      await staffService.pairDeviceWithPin('U-07', '127127');
      staffService.setUnitsForTest([
        staffService.currentUnit.copyWith(id: 'U-01', name: 'Kompor Pemilik', userRole: 'STAFF'),
      ]);

      // Service guard blocks updateUnitInfo for STAFF
      await staffService.updateUnitInfo(0, name: 'Kompor Bajakan', iconKey: 'wok');
      expect(staffService.currentUnit.name, 'Kompor Pemilik');
      expect(staffService.activeToast?.title, 'Akses Dibatasi');

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HomeTab(service: staffService),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tombol edit pensil tidak muncul di header maupun di modal Kelola Perangkat Saya
      expect(find.byIcon(Icons.edit_outlined), findsNothing);
      await tester.tap(find.text('Kompor Pemilik'));
      await tester.pumpAndSettle();
      expect(find.text('Kelola Perangkat Saya'), findsOneWidget);
      expect(find.byIcon(Icons.edit_outlined), findsNothing);

      staffService.dispose();
    });

    testWidgets('Add device sheet renders without overflow and custom timer accepts flexible durations without range limits', (tester) async {
      LanguageService.instance.setEnglish(false);
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final service = SigasService(enableFirebase: false);
      service.attachUser(null, isGuest: true);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HomeTab(service: service),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Buka modal Tambah Perangkat Pengaman di layar 360x640 yang sempit -> bebas overflow & tanpa sigasiot
      await tester.tap(find.byIcon(Icons.add_rounded));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Tambah Perangkat Pengaman'), findsOneWidget);
      expect(find.textContaining('sigasiot'), findsNothing);

      Navigator.of(tester.element(find.text('Tambah Perangkat Pengaman'))).pop();
      await tester.pumpAndSettle();

      // Buka ScheduleTab dan cek dialog Atur Durasi Timer tanpa rentang tetap
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ScheduleTab(service: service),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.edit_outlined).first);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Atur Durasi Timer'), findsOneWidget);
      expect(find.textContaining('15 detik s/d 180 menit'), findsNothing);
      expect(find.textContaining('hingga 180 menit'), findsNothing);

      // Isi fleksibel: 0 menit 5 detik
      final textFields = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      );
      await tester.enterText(textFields.at(0), '0');
      await tester.enterText(textFields.at(1), '5');
      await tester.tap(find.text('Terapkan'));
      await tester.pumpAndSettle();

      expect(service.currentUnit.timerRemainingSec, 5);

      service.dispose();
    });

    testWidgets('Cross-app responsive sweep: no overflows at 320px width and 1.25x text scale in ID & EN', (tester) async {
      final lang = LanguageService.instance;
      addTearDown(() => lang.setEnglish(false));

      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final service = SigasService(enableFirebase: false);
      service.attachUser(null, isGuest: true);
      final auth = AuthService(enableFirebase: false);
      auth.signInAsGuest();

      Widget wrapScaled(Widget child) => MediaQuery(
            data: const MediaQueryData(
              size: Size(320, 640),
              textScaler: TextScaler.linear(1.25),
            ),
            child: MaterialApp(home: Scaffold(body: child)),
          );

      for (final isEn in [false, true]) {
        lang.setEnglish(isEn);

        await tester.pumpWidget(wrapScaled(HomeTab(service: service)));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'HomeTab overflow (en=$isEn)');

        await tester.pumpWidget(wrapScaled(ScheduleTab(service: service)));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'ScheduleTab overflow (en=$isEn)');

        await tester.pumpWidget(wrapScaled(HistoryTab(service: service)));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'HistoryTab overflow (en=$isEn)');

        await tester.pumpWidget(wrapScaled(SettingsTab(service: service, authService: auth)));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'SettingsTab overflow (en=$isEn)');

        await tester.pumpWidget(wrapScaled(const EmergencySopDialog()));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'EmergencySopDialog overflow (en=$isEn)');

        await tester.pumpWidget(wrapScaled(EmergencyContactsDialog(authService: auth)));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'EmergencyContactsDialog overflow (en=$isEn)');

        await tester.pumpWidget(wrapScaled(const WifiSetupWizardDialog()));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'WifiSetupWizardDialog overflow (en=$isEn)');

        await tester.pumpWidget(wrapScaled(LoginScreen(authService: auth, onLoginSuccess: () {})));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'LoginScreen overflow (en=$isEn)');

        await tester.pumpWidget(wrapScaled(CompleteProfileScreen(authService: auth)));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'CompleteProfileScreen overflow (en=$isEn)');

        await tester.pumpWidget(wrapScaled(VerifyEmailScreen(authService: auth, onVerified: () {})));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'VerifyEmailScreen overflow (en=$isEn)');

        await tester.pumpWidget(wrapScaled(EditBusinessProfileDialog(authService: auth)));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'EditBusinessProfileDialog overflow (en=$isEn)');

        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(
              size: Size(320, 640),
              textScaler: TextScaler.linear(1.25),
            ),
            child: MaterialApp(home: MainNavigationScreen(service: service, authService: auth)),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'MainNavigationScreen overflow (en=$isEn)');
      }

      // Cek state Timer Aktif + State Darurat pada HomeTab & ScheduleTab di layar 320px + 1.25x
      lang.setEnglish(true);
      service.setUnitsForTest([
        service.currentUnit.copyWith(
          gasPpm: 1120,
          valveStatus: ValveStatus.closed,
          safetyState: SystemSafetyState.emergency,
          timerActive: true,
          timerRemainingSec: 120,
          timerTargetSec: 300,
        ),
      ]);
      await tester.pumpWidget(wrapScaled(HomeTab(service: service)));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'Emergency HomeTab EN overflow');

      await tester.pumpWidget(wrapScaled(ScheduleTab(service: service)));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'Active Timer ScheduleTab EN overflow');

      // Cek juga Zero Devices View pada setiap tab di layar 320px + 1.25x
      final emptyService = SigasService(enableFirebase: false);
      emptyService.attachUser('empty-user', isGuest: false);
      await tester.pump(const Duration(milliseconds: 50));

      for (final isEn in [false, true]) {
        lang.setEnglish(isEn);

        await tester.pumpWidget(wrapScaled(HomeTab(service: emptyService)));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'Empty HomeTab overflow (en=$isEn)');

        await tester.pumpWidget(wrapScaled(ScheduleTab(service: emptyService)));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'Empty ScheduleTab overflow (en=$isEn)');

        await tester.pumpWidget(wrapScaled(HistoryTab(service: emptyService)));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'Empty HistoryTab overflow (en=$isEn)');

        await tester.pumpWidget(wrapScaled(SettingsTab(service: emptyService, authService: auth)));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'Empty SettingsTab overflow (en=$isEn)');
      }

      emptyService.dispose();
      service.dispose();
      auth.dispose();
    });

    testWidgets('MainNavigationScreen renders light-surface EN toast for synced schedule without dark card styling', (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      final lang = LanguageService.instance;
      lang.setEnglish(true);
      addTearDown(() => lang.setEnglish(false));

      final service = SigasService(enableFirebase: false);
      service.attachUser(null, isGuest: true);
      final auth = AuthService(enableFirebase: false);

      await tester.pumpWidget(
        MaterialApp(
          home: MainNavigationScreen(service: service, authService: auth),
        ),
      );
      await tester.pumpAndSettle();

      service.showToast(
        'Jadwal Operasional Aktif',
        'Jadwal jam operasional 12:10 - 18:30 berhasil disimpan & disinkronkan.',
        type: 'success',
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(find.text('Operating Schedule Active'), findsOneWidget);
      expect(find.text('Operating schedule (12:10 PM - 6:30 PM) saved & synced.'), findsOneWidget);
      expect(find.textContaining('disinkronkan'), findsNothing);

      final dismissFinder = find.byType(Dismissible);
      expect(dismissFinder, findsOneWidget);
      final toastCard = tester.widget<Container>(
        find.descendant(of: dismissFinder, matching: find.byType(Container)).first,
      );
      final boxDec = toastCard.decoration as BoxDecoration;
      expect(boxDec.color, Colors.white);
      expect(boxDec.border, Border.all(color: AppColors.accentLight, width: 1));

      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();
      expect(service.activeToast, isNull);

      service.dispose();
      auth.dispose();
    });
  });
}
