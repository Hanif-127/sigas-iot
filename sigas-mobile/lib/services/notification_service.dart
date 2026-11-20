import 'dart:async';
import 'dart:ui';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'language_service.dart';

/// Handler top-level untuk pesan FCM saat aplikasi ditutup / berjalan di background isolate.
@pragma('vm:entry-point')
Future<void> sigasFirebaseBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp();
  } catch (_) {}
  await NotificationService.instance.initialize(
    enableFirebaseMessaging: false,
    requestPermission: false,
  );
  await NotificationService.instance.handleRemoteMessage(
    message,
    fromBackground: true,
  );
}

/// Service Notifikasi Sistem, Lock-Screen Alarm, & Firebase Cloud Messaging (FCM) SIGAS.
class NotificationService {
  static final NotificationService instance = NotificationService._internal();
  NotificationService._internal();

  static const String emergencyChannelId = 'sigas_emergency_alerts';
  static const String emergencyChannelName = 'Alarm Darurat Kebocoran Gas SIGAS';
  static const String emergencyChannelDesc =
      'Notifikasi prioritas maksimal saat kebocoran gas atau bahaya api terdeteksi (tampil di layar terkunci).';

  static const String warningChannelId = 'sigas_safety_warnings';
  static const String warningChannelName = 'Peringatan & Timer Dapur SIGAS';
  static const String warningChannelDesc =
      'Notifikasi waspada rembesan gas, suhu tinggi, dan timer masak selesai.';

  static final Int64List _emergencyVibrationPattern = Int64List.fromList([
    0,
    650,
    220,
    650,
    220,
    900,
  ]);

  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  bool _fcmInitialized = false;
  String? _fcmToken;
  String? get fcmToken => _fcmToken;

  final Set<String> _subscribedTopics = <String>{};
  final Map<String, DateTime> _lastEmergencyNotifyAt = <String, DateTime>{};
  final Map<String, DateTime> _lastWarningNotifyAt = <String, DateTime>{};

  String? _lastSyncUid;
  List<String> _lastSyncUnitIds = const <String>[];
  FirebaseDatabase? _lastSyncDb;

  StreamSubscription<RemoteMessage>? _onMessageSub;
  StreamSubscription<String>? _tokenRefreshSub;

  /// Hook opsional untuk pengujian unit/widget tanpa platform channel asli.
  @visibleForTesting
  Future<void> Function(
    int id,
    String title,
    String body,
    String channelId,
  )? testNotificationSink;

  @visibleForTesting
  void resetThrottleForTest() {
    _lastEmergencyNotifyAt.clear();
    _lastWarningNotifyAt.clear();
  }

  /// Sanitisasi nama topik FCM agar selalu mematuhi pola [a-zA-Z0-9-_.~%].
  static String topicForUnit(String unitId) {
    final cleaned = unitId.trim().replaceAll(RegExp(r'[^a-zA-Z0-9\-_.~%]'), '_');
    return 'sigas_unit_${cleaned.isEmpty ? 'default' : cleaned}';
  }

  Future<void> initialize({
    bool enableFirebaseMessaging = true,
    bool requestPermission = true,
  }) async {
    if (!_initialized) {
      try {
        const androidSettings = AndroidInitializationSettings('@drawable/ic_stat_sigas');
        const initSettings = InitializationSettings(android: androidSettings);
        await _localNotifications.initialize(settings: initSettings);

        final androidPlugin = _localNotifications
            .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
        if (androidPlugin != null) {
          await androidPlugin.createNotificationChannel(
            AndroidNotificationChannel(
              emergencyChannelId,
              emergencyChannelName,
              description: emergencyChannelDesc,
              importance: Importance.max,
              enableVibration: true,
              playSound: true,
              vibrationPattern: _emergencyVibrationPattern,
              enableLights: true,
              ledColor: const Color(0xFFDC2626),
              audioAttributesUsage: AudioAttributesUsage.alarm,
            ),
          );
          await androidPlugin.createNotificationChannel(
            const AndroidNotificationChannel(
              warningChannelId,
              warningChannelName,
              description: warningChannelDesc,
              importance: Importance.high,
              enableVibration: true,
              playSound: true,
            ),
          );
          if (requestPermission) {
            await androidPlugin.requestNotificationsPermission();
          }
        }
        _initialized = true;
      } catch (e) {
        debugPrint('Local notification init note: $e');
      }
    }

    if (enableFirebaseMessaging && !_fcmInitialized) {
      await _initFirebaseMessaging(requestPermission: requestPermission);
    }
  }

  Future<void> _initFirebaseMessaging({required bool requestPermission}) async {
    try {
      final messaging = FirebaseMessaging.instance;
      if (requestPermission) {
        await messaging.requestPermission(
          alert: true,
          badge: true,
          sound: true,
          criticalAlert: true,
        );
      }

      await messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );

      _fcmToken = await messaging.getToken();

      _onMessageSub?.cancel();
      _onMessageSub = FirebaseMessaging.onMessage.listen((msg) {
        unawaited(handleRemoteMessage(msg));
      });

      _tokenRefreshSub?.cancel();
      _tokenRefreshSub = messaging.onTokenRefresh.listen((newToken) {
        _fcmToken = newToken;
        final uid = _lastSyncUid;
        final db = _lastSyncDb;
        if (uid != null && db != null) {
          unawaited(
            syncUserDeviceSubscriptions(
              uid: uid,
              unitIds: _lastSyncUnitIds,
              isGuest: false,
              firebaseDb: db,
            ),
          );
        }
      });

      _fcmInitialized = true;
    } catch (e) {
      debugPrint('Firebase Messaging init note: $e');
    }
  }

  Future<bool> areNotificationsEnabled() async {
    if (testNotificationSink != null) return true;
    try {
      final androidPlugin = _localNotifications
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      final enabled = await androidPlugin?.areNotificationsEnabled();
      return enabled ?? true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> requestNotificationPermission() async {
    await initialize(enableFirebaseMessaging: true, requestPermission: true);
    try {
      final androidPlugin = _localNotifications
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      final granted = await androidPlugin?.requestNotificationsPermission();
      if (granted != null) return granted;
    } catch (_) {}
    return areNotificationsEnabled();
  }

  /// Tampilkan alarm darurat sistem prioritas maksimal (muncul saat HP terkunci / di background).
  Future<void> showEmergencyAlarm({
    required String unitId,
    required String unitName,
    required double gasPpm,
    required double temperature,
    bool force = false,
    String? customTitle,
    String? customBody,
  }) async {
    final now = DateTime.now();
    final lastAt = _lastEmergencyNotifyAt[unitId];
    if (!force && lastAt != null && now.difference(lastAt) < const Duration(seconds: 15)) {
      return;
    }
    _lastEmergencyNotifyAt[unitId] = now;

    final lang = LanguageService.instance;
    final title = customTitle ??
        lang.t(
          'DARURAT GAS/API — $unitName ($unitId)',
          'GAS/FIRE EMERGENCY — $unitName ($unitId)',
        );
    final body = customBody ??
        lang.t(
          'Bahaya kritis (${gasPpm.round()} PPM / ${temperature.toStringAsFixed(1)}°C)! Katup gas ditutup otomatis. Segera periksa dapur & buka ventilasi.',
          'Critical hazard (${gasPpm.round()} PPM / ${temperature.toStringAsFixed(1)}°C)! Gas valve shut off automatically. Inspect kitchen & ventilate now.',
        );

    final notificationId = 1000 + (unitId.hashCode.abs() % 8000);
    if (testNotificationSink != null) {
      await testNotificationSink!(notificationId, title, body, emergencyChannelId);
      return;
    }

    await initialize(enableFirebaseMessaging: false, requestPermission: false);
    try {
      final androidDetails = AndroidNotificationDetails(
        emergencyChannelId,
        emergencyChannelName,
        channelDescription: emergencyChannelDesc,
        importance: Importance.max,
        priority: Priority.max,
        category: AndroidNotificationCategory.alarm,
        visibility: NotificationVisibility.public,
        ticker: 'SIGAS EMERGENCY ALARM',
        color: const Color(0xFFDC2626),
        enableVibration: true,
        playSound: true,
        vibrationPattern: _emergencyVibrationPattern,
        audioAttributesUsage: AudioAttributesUsage.alarm,
        styleInformation: BigTextStyleInformation(body, contentTitle: title),
      );
      await _localNotifications.show(
        id: notificationId,
        title: title,
        body: body,
        notificationDetails: NotificationDetails(android: androidDetails),
        payload: 'emergency:$unitId',
      );
    } catch (e) {
      debugPrint('Show emergency notification note: $e');
    }
  }

  /// Tampilkan notifikasi peringatan rembesan gas / overheat tingkat waspada.
  Future<void> showWarningAlert({
    required String unitId,
    required String unitName,
    required double gasPpm,
    required double temperature,
    bool force = false,
    String? customTitle,
    String? customBody,
  }) async {
    final now = DateTime.now();
    final lastAt = _lastWarningNotifyAt[unitId];
    if (!force && lastAt != null && now.difference(lastAt) < const Duration(seconds: 20)) {
      return;
    }
    _lastWarningNotifyAt[unitId] = now;

    final lang = LanguageService.instance;
    final title = customTitle ??
        lang.t(
          'Waspada Gas / Suhu — $unitName ($unitId)',
          'Gas / Temp Warning — $unitName ($unitId)',
        );
    final body = customBody ??
        lang.t(
          'Terbaca ${gasPpm.round()} PPM / ${temperature.toStringAsFixed(1)}°C. Segera cek selang regulator & area kompor.',
          'Detected ${gasPpm.round()} PPM / ${temperature.toStringAsFixed(1)}°C. Check regulator hose & stove area promptly.',
        );

    final notificationId = 20000 + (unitId.hashCode.abs() % 8000);
    if (testNotificationSink != null) {
      await testNotificationSink!(notificationId, title, body, warningChannelId);
      return;
    }

    await initialize(enableFirebaseMessaging: false, requestPermission: false);
    try {
      final androidDetails = AndroidNotificationDetails(
        warningChannelId,
        warningChannelName,
        channelDescription: warningChannelDesc,
        importance: Importance.high,
        priority: Priority.high,
        visibility: NotificationVisibility.public,
        color: const Color(0xFFD97706),
        enableVibration: true,
        playSound: true,
        styleInformation: BigTextStyleInformation(body, contentTitle: title),
      );
      await _localNotifications.show(
        id: notificationId,
        title: title,
        body: body,
        notificationDetails: NotificationDetails(android: androidDetails),
        payload: 'warning:$unitId',
      );
    } catch (e) {
      debugPrint('Show warning notification note: $e');
    }
  }

  /// Tampilkan notifikasi saat timer masak selesai (00:00) ketika app di background/terkunci.
  Future<void> showTimerFinishedAlert({
    required String unitId,
    required String unitName,
  }) async {
    final lang = LanguageService.instance;
    final title = lang.t(
      'Timer Masak Selesai (00:00) — $unitName',
      'Cooking Timer Finished (00:00) — $unitName',
    );
    final body = lang.t(
      'Aliran gas kompor unit $unitId telah ditutup otomatis untuk keamanan.',
      'Stove gas flow on unit $unitId has been automatically shut off for safety.',
    );
    final notificationId = 30000 + (unitId.hashCode.abs() % 8000);

    if (testNotificationSink != null) {
      await testNotificationSink!(notificationId, title, body, warningChannelId);
      return;
    }

    await initialize(enableFirebaseMessaging: false, requestPermission: false);
    try {
      final androidDetails = AndroidNotificationDetails(
        warningChannelId,
        warningChannelName,
        channelDescription: warningChannelDesc,
        importance: Importance.high,
        priority: Priority.high,
        visibility: NotificationVisibility.public,
        color: const Color(0xFF0284C7),
        enableVibration: true,
        playSound: true,
        styleInformation: BigTextStyleInformation(body, contentTitle: title),
      );
      await _localNotifications.show(
        id: notificationId,
        title: title,
        body: body,
        notificationDetails: NotificationDetails(android: androidDetails),
        payload: 'timer:$unitId',
      );
    } catch (e) {
      debugPrint('Show timer finished notification note: $e');
    }
  }

  /// Proses payload pesan push FCM (baik foreground maupun background isolate).
  Future<void> handleRemoteMessage(
    RemoteMessage message, {
    bool fromBackground = false,
  }) async {
    final data = message.data;
    final rawType = (data['type'] ?? data['safety_state'] ?? '').toString().toUpperCase();
    final unitId = (data['unit_id'] ?? 'SIGAS').toString();
    final unitName = (data['unit_name'] ?? 'SIGAS Unit').toString();
    final gasPpm = double.tryParse((data['gas_ppm'] ?? '0').toString()) ?? 0.0;
    final temperature = double.tryParse((data['temperature'] ?? '0').toString()) ?? 0.0;

    final notifTitle = message.notification?.title ?? data['title']?.toString();
    final notifBody = message.notification?.body ?? data['body']?.toString();

    final isEmergency = rawType == 'EMERGENCY' ||
        rawType == 'DANGER' ||
        (notifTitle?.toUpperCase().contains('DARURAT') ?? false) ||
        (notifTitle?.toUpperCase().contains('EMERGENCY') ?? false);

    // Jika payload FCM memiliki object notification dan berasal dari background, Android
    // biasanya menampilkannya otomatis; jika data-only (atau foreground), tampilkan via plugin lokal.
    if (fromBackground && message.notification != null && !isEmergency) {
      return;
    }

    if (isEmergency) {
      await showEmergencyAlarm(
        unitId: unitId,
        unitName: unitName,
        gasPpm: gasPpm,
        temperature: temperature,
        force: true,
        customTitle: notifTitle,
        customBody: notifBody,
      );
    } else if (notifTitle != null || notifBody != null || rawType.isNotEmpty) {
      await showWarningAlert(
        unitId: unitId,
        unitName: unitName,
        gasPpm: gasPpm,
        temperature: temperature,
        force: true,
        customTitle: notifTitle,
        customBody: notifBody,
      );
    }
  }

  /// Sinkronkan FCM token & langganan topik unit ke Firebase agar siap menerima alarm push.
  Future<void> syncUserDeviceSubscriptions({
    required String? uid,
    required List<String> unitIds,
    required bool isGuest,
    FirebaseDatabase? firebaseDb,
  }) async {
    _lastSyncUid = isGuest ? null : uid;
    _lastSyncUnitIds = List<String>.from(unitIds);
    _lastSyncDb = firebaseDb;

    final desiredTopics = (uid != null && !isGuest)
        ? unitIds.map(topicForUnit).toSet()
        : <String>{};

    // Kelola topik FCM
    try {
      final messaging = FirebaseMessaging.instance;
      for (final oldTopic in _subscribedTopics.difference(desiredTopics).toList()) {
        await messaging.unsubscribeFromTopic(oldTopic);
        _subscribedTopics.remove(oldTopic);
      }
      for (final topic in desiredTopics.difference(_subscribedTopics).toList()) {
        await messaging.subscribeToTopic(topic);
        _subscribedTopics.add(topic);
      }
      _fcmToken ??= await messaging.getToken();
    } catch (e) {
      debugPrint('FCM topic sync note: $e');
    }

    // Daftarkan FCM token akun & perangkat pada Realtime Database
    if (uid == null || isGuest || firebaseDb == null || _fcmToken == null || _fcmToken!.isEmpty) {
      return;
    }
    final token = _fcmToken!;
    final safeTokenKey = token.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    final trimmedKey = safeTokenKey.length > 64 ? safeTokenKey.substring(0, 64) : safeTokenKey;

    try {
      await firebaseDb.ref('users/$uid/fcm_tokens/$trimmedKey').set({
        'token': token,
        'platform': 'android',
        'updated_at': ServerValue.timestamp,
      });

      for (final unitId in unitIds) {
        await firebaseDb.ref('devices/$unitId/alert_subscribers/$uid').set({
          'fcm_token': token,
          'topic': topicForUnit(unitId),
          'updated_at': ServerValue.timestamp,
        });
      }
    } catch (e) {
      debugPrint('FCM RTDB token registration note: $e');
    }
  }

  /// Hapus langganan notifikasi perangkat saat unit di-unpair.
  Future<void> unregisterDeviceSubscription({
    required String? uid,
    required String unitId,
    FirebaseDatabase? firebaseDb,
  }) async {
    final topic = topicForUnit(unitId);
    try {
      await FirebaseMessaging.instance.unsubscribeFromTopic(topic);
      _subscribedTopics.remove(topic);
    } catch (_) {}

    if (uid != null && firebaseDb != null) {
      try {
        await firebaseDb.ref('devices/$unitId/alert_subscribers/$uid').remove();
      } catch (_) {}
    }
  }
}
