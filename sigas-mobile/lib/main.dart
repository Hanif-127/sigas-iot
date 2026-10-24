import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'constants/app_colors.dart';
import 'constants/app_config.dart';
import 'services/sigas_service.dart';
import 'services/auth_service.dart';
import 'ui/screens/main_navigation_screen.dart';
import 'ui/screens/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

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
  bool _isAuthenticated = false;

  @override
  void initState() {
    super.initState();
    _sigasService = SigasService();
    _authService = AuthService();
    _authService.addListener(_onAuthChanged);
    _isAuthenticated = _authService.isAuthenticated;
    _sigasService.attachUser(
      _authService.currentUser?.uid,
      isGuest: _authService.isGuest,
    );
  }

  void _onAuthChanged() {
    _sigasService.attachUser(
      _authService.currentUser?.uid,
      isGuest: _authService.isGuest,
    );
    setState(() {
      _isAuthenticated = _authService.isAuthenticated;
    });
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
      home: _isAuthenticated
          ? MainNavigationScreen(service: _sigasService, authService: _authService)
          : LoginScreen(
              authService: _authService,
              onLoginSuccess: () => setState(() => _isAuthenticated = true),
            ),
    );
  }
}
