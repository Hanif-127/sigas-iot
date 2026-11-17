import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sigas_mobile/constants/app_config.dart';
import 'package:sigas_mobile/models/incident_log.dart';
import 'package:sigas_mobile/models/kitchen_unit.dart';
import 'package:sigas_mobile/services/sigas_service.dart';
import 'package:sigas_mobile/ui/screens/home_tab.dart';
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
  });
}
