import 'package:flutter_test/flutter_test.dart';
import 'package:sigas_mobile/constants/app_config.dart';
import 'package:sigas_mobile/models/kitchen_unit.dart';
import 'package:sigas_mobile/models/incident_log.dart';

void main() {
  group('SIGAS Unit & Business Logic Tests', () {
    test('AppConfig constants validation', () {
      expect(AppConfig.gasWarningPpm, 200.0);
      expect(AppConfig.gasEmergencyPpm, 400.0);
      expect(AppConfig.targetValveSpeedSec, 0.2);
      expect(AppConfig.persistenceCheckSec, 2);
    });

    test('KitchenUnit model state evaluation', () {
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

    test('Smart Cooking Timer & Thermal Protection state in KitchenUnit', () {
      final baseUnit = KitchenUnit(
        id: 'U-01',
        name: 'Warung Rames',
        category: 'Kompor Wok',
        gasPpm: 82.0,
        temperature: 56.5,
        humidity: 60.0,
        valveStatus: ValveStatus.open,
        safetyState: SystemSafetyState.normal,
        timerActive: true,
        timerRemainingSec: 905,
        timerTargetSec: 905,
        lastUpdated: DateTime.now(),
      );

      expect(baseUnit.isTempEmergency, true);
      expect(baseUnit.formattedTimer, '15:05');

      final pausedUnit = baseUnit.copyWith(
        timerPaused: true,
        timerRemainingSec: 15,
      );
      expect(pausedUnit.timerPaused, true);
      expect(pausedUnit.formattedTimer, '00:15');
    });
  });
}
