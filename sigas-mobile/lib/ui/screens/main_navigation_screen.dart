import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../services/sigas_service.dart';
import '../../services/auth_service.dart';
import 'home_tab.dart';
import 'schedule_tab.dart';
import 'history_tab.dart';
import 'settings_tab.dart';
import 'qr_scanner_screen.dart';

/// Screen Utama SIGAS Mobile dengan BottomNavigationBar & Top AppBar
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
              // 4 Tab Views
              IndexedStack(
                index: _activeTabIndex,
                children: [
                  HomeTab(service: service),
                  ScheduleTab(service: service),
                  HistoryTab(service: service),
                  SettingsTab(service: service, authService: widget.authService),
                ],
              ),

              // In-App Toast Notification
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
    final unit = service.currentUnit;

    return AppBar(
      backgroundColor: AppColors.surface,
      elevation: 0,
      scrolledUnderElevation: 1,
      centerTitle: false,
      title: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Container(
              width: 34,
              height: 34,
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: AppColors.primarySubtle,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFA7F3D0)),
              ),
              child: Image.asset(
                'assets/images/sigas_logo.png',
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => const Icon(
                  Icons.shield_rounded,
                  color: AppColors.primary,
                  size: 20,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'SIGAS Mobile',
                style: TextStyle(
                  fontSize: 16,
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
        // Tombol Pindai QR Alat
        IconButton(
          tooltip: 'Pindai QR Alat',
          icon: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.primarySubtle,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.primaryLight),
            ),
            child: const Icon(
              Icons.qr_code_scanner_rounded,
              size: 18,
              color: AppColors.primaryDark,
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

        // Connection status badge
        Builder(
          builder: (context) {
            if (!service.hasDevices) {
              return Container(
                margin: const EdgeInsets.only(right: 16),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.devices_other_rounded,
                      size: 13,
                      color: AppColors.textMuted,
                    ),
                    SizedBox(width: 5),
                    Text(
                      '0 Perangkat',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              );
            }

            return Container(
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: unit.isConnected ? AppColors.primaryLight : AppColors.dangerLight,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: unit.isConnected ? const Color(0xFFA7F3D0) : AppColors.dangerBorder,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    unit.isConnected ? Icons.wifi : Icons.wifi_off,
                    size: 13,
                    color: unit.isConnected ? AppColors.primaryDark : AppColors.danger,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    unit.isConnected ? 'Terhubung' : 'Offline',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: unit.isConnected ? AppColors.primaryDark : AppColors.danger,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildToastNotification(ToastMessage toast, SigasService service) {
    Color bg;
    Color border;
    Color textColor;
    IconData icon;

    switch (toast.type) {
      case 'danger':
        bg = AppColors.dangerLight;
        border = AppColors.dangerBorder;
        textColor = AppColors.dangerDark;
        icon = Icons.warning_rounded;
        break;
      case 'warning':
        bg = AppColors.warningLight;
        border = AppColors.warningBorder;
        textColor = AppColors.warningDark;
        icon = Icons.error_outline_rounded;
        break;
      case 'success':
        bg = AppColors.primaryLight;
        border = const Color(0xFFA7F3D0);
        textColor = AppColors.primaryDark;
        icon = Icons.check_circle_rounded;
        break;
      default:
        bg = AppColors.infoLight;
        border = const Color(0xFFBAE6FD);
        textColor = AppColors.infoDark;
        icon = Icons.info_outline_rounded;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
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
                  style: TextStyle(fontSize: 11, color: textColor.withOpacity(0.9)),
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
    return NavigationBar(
      selectedIndex: _activeTabIndex,
      backgroundColor: AppColors.surface,
      elevation: 3,
      indicatorColor: AppColors.primaryLight,
      onDestinationSelected: (idx) => setState(() => _activeTabIndex = idx),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined, color: AppColors.textSecondary),
          selectedIcon: Icon(Icons.home_rounded, color: AppColors.primaryDark),
          label: 'Beranda',
        ),
        NavigationDestination(
          icon: Icon(Icons.calendar_month_outlined, color: AppColors.textSecondary),
          selectedIcon: Icon(Icons.calendar_month_rounded, color: AppColors.primaryDark),
          label: 'Jadwal',
        ),
        NavigationDestination(
          icon: Icon(Icons.history_rounded, color: AppColors.textSecondary),
          selectedIcon: Icon(Icons.history_rounded, color: AppColors.primaryDark),
          label: 'Riwayat',
        ),
        NavigationDestination(
          icon: Icon(Icons.settings_outlined, color: AppColors.textSecondary),
          selectedIcon: Icon(Icons.settings_rounded, color: AppColors.primaryDark),
          label: 'Pengaturan',
        ),
      ],
    );
  }
}
