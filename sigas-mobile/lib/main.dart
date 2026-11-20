import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'constants/app_colors.dart';
import 'constants/app_config.dart';
import 'services/sigas_service.dart';
import 'services/auth_service.dart';
import 'services/notification_service.dart';
import 'ui/screens/complete_profile_screen.dart';
import 'ui/screens/main_navigation_screen.dart';
import 'ui/screens/login_screen.dart';
import 'ui/screens/verify_email_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  FirebaseMessaging.onBackgroundMessage(sigasFirebaseBackgroundHandler);
  unawaited(NotificationService.instance.initialize());

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  runApp(const SigasApp());
}

class SigasApp extends StatefulWidget {
  const SigasApp({super.key});

  @override
  State<SigasApp> createState() => _SigasAppState();
}

class _SigasAppState extends State<SigasApp> {
  late final SigasService _sigasService;
  late final AuthService _authService;
  bool _isAuthReady = false;
  bool _isAuthenticated = false;
  bool _isEmailVerified = false;
  bool _isProfileLoaded = false;
  bool _isProfileComplete = false;

  @override
  void initState() {
    super.initState();
    _sigasService = SigasService();
    _authService = AuthService();
    _authService.addListener(_onAuthChanged);
    _isAuthReady = _authService.isAuthReady;
    _isAuthenticated = _authService.isAuthenticated;
    _isEmailVerified = _authService.isEmailVerified;
    _isProfileLoaded = _authService.isProfileLoaded;
    _isProfileComplete = _authService.isProfileComplete;
    _syncAuthToService();
    _authService.initialize();
  }

  void _syncAuthToService() {
    if (_authService.isAuthenticated && _authService.isEmailVerified) {
      _sigasService.attachUser(
        _authService.currentUser?.uid,
        isGuest: _authService.isGuest,
      );
    } else {
      _sigasService.attachUser(null, isGuest: false);
    }
  }

  void _onAuthChanged() {
    final newReady = _authService.isAuthReady;
    final newAuth = _authService.isAuthenticated;
    final newVerified = _authService.isEmailVerified;
    final newProfileLoaded = _authService.isProfileLoaded;
    final newProfileComplete = _authService.isProfileComplete;
    _syncAuthToService();
    if (newReady != _isAuthReady ||
        newAuth != _isAuthenticated ||
        newVerified != _isEmailVerified ||
        newProfileLoaded != _isProfileLoaded ||
        newProfileComplete != _isProfileComplete) {
      setState(() {
        _isAuthReady = newReady;
        _isAuthenticated = newAuth;
        _isEmailVerified = newVerified;
        _isProfileLoaded = newProfileLoaded;
        _isProfileComplete = newProfileComplete;
      });
    }
  }

  @override
  void dispose() {
    _authService.removeListener(_onAuthChanged);
    _authService.dispose();
    _sigasService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.light,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        fontFamily: 'Roboto',
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
          onPrimary: Colors.white,
          secondary: AppColors.accent,
          surface: AppColors.surface,
        ),
        scaffoldBackgroundColor: AppColors.background,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          elevation: 0,
          scrolledUnderElevation: 0.5,
          iconTheme: IconThemeData(color: AppColors.textPrimary),
          titleTextStyle: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        cardTheme: CardThemeData(
          color: AppColors.surface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: AppColors.border),
          ),
        ),
        dialogTheme: DialogThemeData(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
      ),
      home: (!_isAuthReady || (_isAuthenticated && _isEmailVerified && !_isProfileLoaded))
          ? Scaffold(
              backgroundColor: AppColors.background,
              body: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppColors.border),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Image.asset(
                        'assets/images/sigas_logo.png',
                        width: 64,
                        height: 64,
                        errorBuilder: (_, _, _) => const Icon(
                          Icons.shield_rounded,
                          size: 56,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : (!_isAuthenticated
              ? LoginScreen(
                  authService: _authService,
                  onLoginSuccess: _onAuthChanged,
                )
              : (!_isEmailVerified
                  ? VerifyEmailScreen(
                      authService: _authService,
                      onVerified: _onAuthChanged,
                    )
                  : (!_isProfileComplete
                      ? CompleteProfileScreen(authService: _authService)
                      : MainNavigationScreen(service: _sigasService, authService: _authService)))),
    );
  }
}
