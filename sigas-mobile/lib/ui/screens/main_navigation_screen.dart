import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../services/sigas_service.dart';
import '../../services/auth_service.dart';
import 'home_tab.dart';
import 'schedule_tab.dart';
import 'history_tab.dart';
import 'settings_tab.dart';
import 'qr_scanner_screen.dart';

/// Screen Utama SIGAS Mobile — Light Mode + Blue Accents
class MainNavigationScreen extends StatefulWidget {
  final SigasService service;
  final AuthService? authService;

  const MainNavigationScreen({
    super.key,
    required this.service,
    this.authService,
  });

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _activeTabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.service,
      builder: (context, _) {
        final service = widget.service;
        final toast = service.activeToast;

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: _buildTopAppBar(service),
          body: Stack(
            children: [
              IndexedStack(
                index: _activeTabIndex,
                children: [
                  HomeTab(service: service),
                  ScheduleTab(service: service),
                  HistoryTab(service: service),
                  SettingsTab(service: service, authService: widget.authService),
                ],
              ),
              if (toast != null)
                Positioned(
                  top: 12,
                  left: 16,
                  right: 16,
                  child: _buildToastNotification(toast, service),
                ),
            ],
          ),
          bottomNavigationBar: _buildBottomNav(),
        );
      },
    );
  }

  PreferredSizeWidget _buildTopAppBar(SigasService service) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0.5,
      centerTitle: false,
      title: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(9),
              child: Image.asset(
                'assets/images/sigas_logo.png',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  color: AppColors.primarySubtle,
                  child: const Icon(Icons.shield_rounded, color: AppColors.primary, size: 20),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'SIGAS Mobile',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.3,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                'Sistem Proteksi Gas UMKM',
                style: TextStyle(fontSize: 10, color: AppColors.textMuted, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ],
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: IconButton(
            tooltip: 'Pindai QR Alat',
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.accentSubtle,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.accentLight),
              ),
              child: const Icon(
                Icons.qr_code_scanner_rounded,
                size: 18,
                color: AppColors.accent,
              ),
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (ctx) => QrScannerScreen(sigasService: service),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildToastNotification(ToastMessage toast, SigasService service) {
    Color bg;
    Color borderColor;
    Color textColor;
    IconData icon;

    switch (toast.type) {
      case 'danger':
        bg = AppColors.dangerLight;
        borderColor = AppColors.dangerBorder;
        textColor = AppColors.dangerDark;
        icon = Icons.warning_rounded;
        break;
      case 'warning':
        bg = AppColors.warningLight;
        borderColor = AppColors.warningBorder;
        textColor = AppColors.warningDark;
        icon = Icons.error_outline_rounded;
        break;
      case 'success':
        bg = AppColors.primaryLight;
        borderColor = const Color(0xFFA7F3D0);
        textColor = AppColors.primaryDark;
        icon = Icons.check_circle_rounded;
        break;
      default:
        bg = AppColors.accentLight;
        borderColor = AppColors.accentMuted;
        textColor = AppColors.accent;
        icon = Icons.info_outline_rounded;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: textColor, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  toast.title,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: textColor),
                ),
                Text(
                  toast.message,
                  style: TextStyle(fontSize: 11, color: textColor.withValues(alpha: 0.85)),
                ),
              ],
            ),
          ),
          IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            icon: Icon(Icons.close, size: 16, color: textColor),
            onPressed: () => service.dismissToast(),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.border, width: 0.5)),
      ),
      child: NavigationBar(
        selectedIndex: _activeTabIndex,
        backgroundColor: Colors.transparent,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppColors.accentLight,
        onDestinationSelected: (idx) => setState(() => _activeTabIndex = idx),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined, color: AppColors.textMuted),
            selectedIcon: Icon(Icons.home_rounded, color: AppColors.accent),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined, color: AppColors.textMuted),
            selectedIcon: Icon(Icons.calendar_month_rounded, color: AppColors.accent),
            label: 'Jadwal',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_rounded, color: AppColors.textMuted),
            selectedIcon: Icon(Icons.history_rounded, color: AppColors.accent),
            label: 'Riwayat',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined, color: AppColors.textMuted),
            selectedIcon: Icon(Icons.settings_rounded, color: AppColors.accent),
            label: 'Pengaturan',
          ),
        ],
      ),
    );
  }
}
