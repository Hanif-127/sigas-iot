import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'constants/app_colors.dart';
import 'constants/app_config.dart';
import 'services/sigas_service.dart';
import 'services/auth_service.dart';
import 'ui/screens/login_screen.dart';
import 'ui/screens/verify_email_screen.dart';
import 'ui/screens/main_navigation_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi Firebase
  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint('Firebase init error: $e');
  }

  // Set status bar transparan dan ikon gelap
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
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

  @override
  void initState() {
    super.initState();
    _sigasService = SigasService();
    _authService = AuthService();
    _sigasService.attachUser(_authService.currentUser?.uid, isGuest: _authService.isGuest);
    _authService.addListener(_handleAuthChange);
  }

  void _handleAuthChange() {
    _sigasService.attachUser(_authService.currentUser?.uid, isGuest: _authService.isGuest);
  }

  @override
  void dispose() {
    _authService.removeListener(_handleAuthChange);
    _sigasService.dispose();
    _authService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
          onPrimary: Colors.white,
          secondary: AppColors.primaryDark,
          surface: AppColors.surface,
        ),
        scaffoldBackgroundColor: AppColors.background,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.surface,
          elevation: 0,
          scrolledUnderElevation: 1,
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
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: AppColors.surface,
          elevation: 2,
          indicatorColor: AppColors.primaryLight,
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: AppColors.primaryDark,
              );
            }
            return const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.textMuted,
            );
          }),
        ),
      ),
      home: ListenableBuilder(
        listenable: _authService,
        builder: (context, _) {
          if (!_authService.isAuthenticated) {
            return LoginScreen(
              authService: _authService,
              onLoginSuccess: () {
                setState(() {});
              },
            );
          }

          // Cek apakah akun email sudah diverifikasi secara nyata
          if (!_authService.isEmailVerified) {
            return VerifyEmailScreen(
              authService: _authService,
              onVerified: () {
                setState(() {});
              },
            );
          }

          return MainNavigationScreen(
            service: _sigasService,
            authService: _authService,
          );
        },
      ),
    );
  }
}
